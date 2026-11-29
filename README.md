# ABSEN KERJA — fondasi aplikasi PWA

Aplikasi pencatatan absensi dan payroll pribadi, berbahasa Indonesia, mobile-first, tema dark industrial merah-hitam.

## Jalankan lokal

1. Pasang Node.js 20+.
2. Ekstrak folder proyek.
3. Jalankan `npm install`.
4. Jalankan `npm run dev` lalu buka alamat yang ditampilkan Vite.
5. Untuk build produksi: `npm run build`.

Aplikasi dirancang sebagai PWA responsif. Data saat ini disimpan di IndexedDB browser melalui Dexie, bukan server cloud. Gunakan menu **Pengaturan → Backup seluruh data** secara berkala. Restore mengganti data lokal yang ada.

## Fitur yang sudah diimplementasikan

- Dashboard dengan ringkasan pendapatan, kehadiran, lembur, aktivitas, dan kalender.
- CRUD absensi manual, validasi tanggal ganda, hitung jam kerja lintas tengah malam, filter bulan/status.
- Kalender bulanan interaktif dan penanda tanggal.
- Tarif harian/lembur, tunjangan, bonus, potongan, kasbon, bobot pembayaran per status.
- Tutup buku dengan pemeriksaan overlap periode, konfirmasi, snapshot tarif/absensi, dan buka kembali dengan audit log.
- Slip gaji PDF untuk periode yang ditutup.
- Laporan ringkas dan ekspor CSV.
- Profil, jadwal kerja, backup/restore JSON.

## Catatan akurasi & batas implementasi

- Pendapatan dashboard merupakan estimasi dari catatan absensi dan tarif aktif. Angka final adalah snapshot pada periode yang ditutup.
- Bobot pembayaran status bisa diubah di Pengaturan. Secara default hanya Hadir (1) dan Setengah Hari (0,5) yang dibayar.
- Komponen tunjangan/potongan yang diset di Pengaturan saat ini diterapkan sebagai nominal tetap per periode yang dihitung, bukan per hari.
- Pencatatan libur nasional, jadwal mingguan yang otomatis membuat tanggal kalender, unggah foto profil, ekspor Excel/PNG, dan laporan tahunan belum masuk build awal.
- Data hanya berada pada browser/perangkat ini. Belum ada autentikasi cloud, sinkronisasi multi-perangkat, atau PostgreSQL/Supabase aktif. Jangan menganggap IndexedDB sebagai backup server.

## Struktur

- `src/lib/db.ts` — skema IndexedDB, model, kalkulasi payroll.
- `src/pages/App.tsx` — halaman dan alur utama.
- `src/style.css` — design system responsif.
- `public/logo.png` — logo yang diberikan pengguna.

## Rencana produksi

Sebelum dipakai sebagai sistem payroll jangka panjang, fase berikutnya adalah migrasi ke PostgreSQL/Supabase dengan Auth + Row Level Security, transaksi tutup buku di server, audit immutable, pengujian otomatis aturan payroll, dan backup terenkripsi. Perlu konfigurasi proyek Supabase milik pengguna.
