-- Production PostgreSQL target schema. Run only in a new Supabase project.
create extension if not exists pgcrypto;
create type attendance_status as enum ('Hadir','Setengah Hari','Izin','Sakit','Cuti','Libur','Tidak Hadir');
create type payroll_period_status as enum ('OPEN','CLOSED');
create table profiles (
 user_id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null default '', job_title text not null default '', company_name text,
 timezone text not null default 'Asia/Jakarta', currency text not null default 'IDR', created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table salary_settings (
 id uuid primary key default gen_random_uuid(), user_id uuid not null unique references auth.users(id) on delete cascade,
 daily_rate numeric(14,2) not null default 150000 check(daily_rate>=0), overtime_rate numeric(14,2) not null default 25000 check(overtime_rate>=0), standard_hours numeric(5,2) not null default 8 check(standard_hours>0), work_days smallint[] not null default array[1,2,3,4,5,6], status_pay jsonb not null default '{"Hadir":1,"Setengah Hari":0.5,"Izin":0,"Sakit":0,"Cuti":0,"Libur":0,"Tidak Hadir":0}'::jsonb, updated_at timestamptz not null default now()
);
create table attendance (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 work_date date not null, clock_in time, clock_out time, break_minutes integer not null default 0 check(break_minutes>=0), work_hours numeric(6,2) not null default 0 check(work_hours>=0), overtime_hours numeric(6,2) not null default 0 check(overtime_hours>=0), status attendance_status not null, note text not null default '', updated_at timestamptz not null default now(), unique(user_id,work_date)
);
create index attendance_user_date_idx on attendance(user_id,work_date desc);
create table work_schedules (id uuid primary key default gen_random_uuid(),user_id uuid not null references auth.users(id) on delete cascade,weekday smallint check(weekday between 0 and 6),start_time time,end_time time,break_minutes integer not null default 60,active boolean not null default true,unique(user_id,weekday));
create table holidays (id uuid primary key default gen_random_uuid(),user_id uuid not null references auth.users(id) on delete cascade,holiday_date date not null,name text not null,kind text not null default 'NATIONAL',is_workday boolean not null default false,unique(user_id,holiday_date));
create table allowances (id uuid primary key default gen_random_uuid(),user_id uuid not null references auth.users(id) on delete cascade,name text not null,amount numeric(14,2) not null default 0 check(amount>=0),enabled boolean not null default true,recurrence text not null default 'PER_PERIOD');
create table deductions (id uuid primary key default gen_random_uuid(),user_id uuid not null references auth.users(id) on delete cascade,name text not null,amount numeric(14,2) not null default 0 check(amount>=0),enabled boolean not null default true,recurrence text not null default 'PER_PERIOD');
create table payroll_periods (id uuid primary key default gen_random_uuid(),user_id uuid not null references auth.users(id) on delete cascade,name text not null,start_date date not null,end_date date not null,pay_date date not null,status payroll_period_status not null default 'OPEN',closed_at timestamptz,reopened_at timestamptz,check(end_date>=start_date),unique(user_id,name));
create index payroll_period_user_dates_idx on payroll_periods(user_id,start_date,end_date);
create table payroll_snapshots (id uuid primary key default gen_random_uuid(),period_id uuid not null unique references payroll_periods(id) on delete restrict,user_id uuid not null references auth.users(id) on delete cascade,version integer not null default 1,payload jsonb not null,created_at timestamptz not null default now());
create table payslips (id uuid primary key default gen_random_uuid(),period_id uuid not null unique references payroll_periods(id) on delete restrict,user_id uuid not null references auth.users(id) on delete cascade,slip_number text not null,pdf_storage_path text,issued_at timestamptz not null default now(),unique(user_id,slip_number));
create table audit_logs (id bigint generated always as identity primary key,user_id uuid not null references auth.users(id) on delete cascade,entity text not null,entity_id text,action text not null,before_data jsonb,after_data jsonb,created_at timestamptz not null default now());
-- Enable owner-only row access on every user-owned table.
do $$ declare t text; begin foreach t in array array['profiles','salary_settings','attendance','work_schedules','holidays','allowances','deductions','payroll_periods','payroll_snapshots','payslips','audit_logs'] loop execute format('alter table %I enable row level security',t); execute format('create policy %I on %I for all using (user_id = auth.uid()) with check (user_id = auth.uid())',t||'_owner_all',t); end loop; end $$;
