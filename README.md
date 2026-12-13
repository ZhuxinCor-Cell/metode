# MORXGAN FLOW — Metode and Celah

Website statis yang bisa di-deploy melalui GitHub Pages. Pengunjung dapat mengirim metode teks/video, link aplikasi, dan video tutorial. Data dan file disimpan di Supabase, bukan di GitHub.

## 1. Buat backend Supabase
1. Buat project di https://supabase.com/
2. Buka **SQL Editor**, jalankan seluruh isi `supabase-schema.sql`.
3. Buka **Project Settings → API**, salin Project URL dan `anon/public` key.
4. Isi `config.js`:
   - `SUPABASE_URL`
   - `SUPABASE_ANON_KEY`
   Jangan pernah menaruh `service_role` key di website.

## 2. Ubah teks Warning
Edit `DEFAULT_WARNING` di `config.js`. Teks tersebut tampil pada layar awal sebelum pengunjung masuk.
Untuk saat ini teks warning diedit lewat file konfigurasi dan push ulang ke GitHub.

## 3. Deploy lewat GitHub Pages
1. Buat repository baru, misalnya `morxgan-flow`.
2. Upload semua file project ini ke root repository.
3. Buka **Settings → Pages**.
4. Pada **Build and deployment**, pilih **Deploy from a branch**.
5. Pilih branch `main`, folder `/ (root)`, lalu Save.
6. Tunggu GitHub Pages menerbitkan URL website.

Setiap perubahan yang di-push ke branch tersebut akan dipublikasikan otomatis.

## 4. Batasan dan keamanan
- Upload publik berarti siapa pun dapat mengirim konten. Jangan gunakan untuk file privat.
- File video dibatasi maksimal 100 MB oleh bucket policy.
- Jangan pernah menambahkan Supabase `service_role` key ke `config.js`.
- Kebijakan SQL saat ini mengizinkan pengunjung membaca dan mengirim konten, tetapi tidak mengizinkan pengunjung mengubah/menghapus konten.
- Sebelum dibuka luas, sebaiknya tambahkan moderasi, CAPTCHA/rate limit, laporan konten, dan proses penghapusan admin. Public upload tanpa moderasi berisiko spam dan penyalahgunaan storage.
- Uptime yang ditampilkan saat ini adalah uptime sesi halaman sejak dibuka, bukan monitoring uptime server 24/7.
- Edit teks Warning dilakukan lewat `config.js` lalu push ulang ke GitHub.

## File
- `index.html` — struktur halaman
- `style.css` — tema Neobrutalism modern
- `app.js` — navigasi, upload, pencarian, statistik
- `config.js` — konfigurasi Supabase dan teks Warning
- `supabase-schema.sql` — tabel, bucket, dan kebijakan akses
