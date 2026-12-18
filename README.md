# SBBK Digital — PWA starter

Starter projek Next.js untuk portal komuniti Surau Bandar Baru Klang.

## Keperluan
- Node.js 20.9 atau lebih baharu
- Akaun Supabase
- Git (pilihan) dan akaun hosting seperti Vercel

## Jalankan secara tempatan
1. Ekstrak ZIP ini.
2. Buka folder projek di terminal.
3. Jalankan `npm install`.
4. Salin `.env.example` kepada `.env.local`.
5. Masukkan `NEXT_PUBLIC_SUPABASE_URL` dan `NEXT_PUBLIC_SUPABASE_ANON_KEY` daripada Supabase.
6. Jalankan `npm run dev`.
7. Buka `http://localhost:3000`.

Tanpa tetapan Supabase, laman masih memaparkan reka bentuk tetapi data akan kosong dan login tidak berfungsi.

## Sediakan Supabase
1. Cipta projek baharu di Supabase.
2. Buka SQL Editor.
3. Jalankan kandungan `database/schema.sql`.
4. Di Authentication > Providers, aktifkan Email.
5. Tetapkan URL laman dan redirect URL untuk domain pembangunan dan produksi.
6. Cipta akaun pengguna pertama melalui Auth.
7. Salin UUID pengguna itu dan jalankan arahan `insert into public.admin_roles ...` di hujung SQL untuk memberikan role `admin`.
8. Tambah pengguna petugas melalui Auth dan berikan role yang sesuai (`editor` atau `finance`) melalui SQL oleh admin yang dipercayai.

## PWA
- Manifest berada di `public/manifest.webmanifest`.
- Service worker berada di `public/sw.js`.
- PWA perlu disajikan melalui HTTPS untuk pemasangan dan service worker (localhost dibenarkan untuk pembangunan).
- Butang pemasangan bergantung pada sokongan browser. Jika prompt tidak muncul, gunakan menu browser > Install app / Add to Home screen.
- Cache offline starter ini terhad kepada app shell dan halaman yang pernah dilawati. Data dinamik dan transaksi tidak dijamin tersedia offline.
- Push notification memerlukan VAPID keys, penyimpanan subscription, endpoint server dan penghantaran Web Push. Handler penerimaan push telah disediakan dalam service worker; penghantaran belum diaktifkan.

## Penting sebelum pelancaran
- Halaman admin dalam starter ini ialah rangka UI sahaja, belum diberi perlindungan autentikasi server. Jangan terbitkan sebagai dashboard operasi sehingga middleware/server authorization dan semakan role dilaksanakan.
- Jangan gunakan atau paparkan Supabase service-role key di frontend.
- Payment online belum disambungkan. Gunakan akaun merchant rasmi surau dan callback/webhook server yang mengesahkan tandatangan/status dengan penyedia pembayaran. Jangan tandakan sumbangan sebagai berjaya berdasarkan redirect browser.
- Tambah polisi RLS yang diuji, backup database, log audit, had kadar, pengesahan input dan ujian keselamatan.
- Semak keperluan privasi/PDPA dan dapatkan persetujuan pengguna sebelum mengumpul data ahli atau push notification.
- Kandungan waktu solat perlu datang daripada sumber yang sah dan disemak.

## Modul dalam starter
- Homepage awam
- Paparan pengumuman dan jadual kuliah daripada Supabase
- Login e-mel/kata laluan
- Rangka aktiviti, sumbangan dan admin dashboard
- PWA manifest dan service worker
- SQL schema dengan RLS asas dan role admin/editor/finance
