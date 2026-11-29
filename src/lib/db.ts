import Dexie, { type Table } from 'dexie';
export type Status='Hadir'|'Setengah Hari'|'Izin'|'Sakit'|'Cuti'|'Libur'|'Tidak Hadir';
export interface Attendance {id?:number;date:string;clockIn:string;clockOut:string;breakMinutes:number;workHours:number;overtimeHours:number;status:Status;note:string;updatedAt:string}
export interface Settings {id:number;name:string;job:string;company:string;dailyRate:number;overtimeRate:number;meal:number;transport:number;allowance:number;bonus:number;deduction:number;advance:number;workDays:number[];standardHours:number;statusPay:Record<Status,number>}
export interface Period {id?:number;name:string;start:string;end:string;payDate:string;status:'OPEN'|'CLOSED';snapshot?:any;closedAt?:string}
export interface Audit {id?:number;at:string;action:string;detail:string}
class AppDB extends Dexie {attendance!:Table<Attendance,number>;settings!:Table<Settings,number>;periods!:Table<Period,number>;audit!:Table<Audit,number>;constructor(){super('absen-kerja-db');this.version(1).stores({attendance:'++id,&date,status',settings:'id',periods:'++id,&name,status,start,end',audit:'++id,at,action'});}}
export const db=new AppDB();
export const defaultSettings:Settings={id:1,name:'',job:'',company:'',dailyRate:150000,overtimeRate:25000,meal:0,transport:0,allowance:0,bonus:0,deduction:0,advance:0,workDays:[1,2,3,4,5,6],standardHours:8,statusPay:{'Hadir':1,'Setengah Hari':0.5,'Izin':0,'Sakit':0,'Cuti':0,'Libur':0,'Tidak Hadir':0}};
export function calcHours(a:Pick<Attendance,'clockIn'|'clockOut'|'breakMinutes'>){if(!a.clockIn||!a.clockOut)return 0;const [ih,im]=a.clockIn.split(':').map(Number),[oh,om]=a.clockOut.split(':').map(Number);let mins=oh*60+om-(ih*60+im);if(mins<0)mins+=1440;return Math.max(0,Math.round((mins-a.breakMinutes)/6)/10);}
export async function settings(){return (await db.settings.get(1))??defaultSettings;}
export const money=(n:number)=>new Intl.NumberFormat('id-ID',{style:'currency',currency:'IDR',maximumFractionDigits:0}).format(n||0);
export async function audit(action:string,detail:string){await db.audit.add({at:new Date().toISOString(),action,detail});}
export async function payroll(start:string,end:string){const [s,rows]=await Promise.all([settings(),db.attendance.where('date').between(start,end,true,true).toArray()]);const paidDays=rows.reduce((v,r)=>v+(s.statusPay[r.status]??0),0);const ot=rows.reduce((v,r)=>v+r.overtimeHours,0);const regular=paidDays*s.dailyRate, overtime=ot*s.overtimeRate;const allowances=s.meal+s.transport+s.allowance+s.bonus;const gross=regular+overtime+allowances;const deductions=s.deduction+s.advance;return {rows,paidDays,ot,regular,overtime,allowances,deductions,gross,net:gross-deductions,settings:s,workHours:rows.reduce((v,r)=>v+r.workHours,0)};}
