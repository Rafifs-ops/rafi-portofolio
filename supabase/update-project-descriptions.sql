-- Mengganti deskripsi semua proyek dari HTML (Quill) ke Markdown.
--
-- Cara pakai: deploy kode terbaru dulu, lalu tempel seluruh isi file ini di
-- Supabase Dashboard > SQL Editor dan klik Run.
--
-- Data lama disalin ke tabel projects_description_backup. Untuk mengembalikannya:
--   update public.projects p
--   set description = b.description, tech_stack = b.tech_stack
--   from public.projects_description_backup b where b.id = p.id;

begin;

create table if not exists public.projects_description_backup as
  select id, title, description, tech_stack, now() as backed_up_at from public.projects;

-- RLS tanpa policy: backup tidak bisa dibaca lewat API publik.
alter table public.projects_description_backup enable row level security;

-- HRIS Rekrutmen dan Seleksi - UD. Sahabat Jaya
update public.projects set description = $md$## Tentang Proyek

Sistem rekrutmen berbasis web untuk **UD. Sahabat Jaya**. Pelamar mencari lowongan, mengirim CV, dan memantau status lamarannya sendiri. Di sisi lain, admin HR mengelola lowongan, menyeleksi pelamar, menjadwalkan wawancara, dan mengirim email keputusan dari satu dashboard.

Pelamar tidak perlu membuat akun. Setiap lamaran mendapat **kode unik** yang dipakai untuk mengecek status kapan saja.

## Daftar Fitur

### Untuk Admin

- **Dashboard:** Ringkasan total lowongan, total pelamar, pelamar dalam antrian, dan daftar pelamar terbaru.
- **Manajemen lowongan:** Tambah, edit, dan hapus lowongan dengan editor teks untuk deskripsi dan persyaratan.
- **Manajemen pelamar:** Cari pelamar berdasarkan nama dan status, lihat detail, dan unduh CV.
- **Proses seleksi:** Perbarui status lamaran di setiap tahap rekrutmen.
- **Jadwal wawancara:** Tentukan tanggal, jam, dan link wawancara virtual, lalu kirim ke email pelamar.
- **Email otomatis:** Kirim email jadwal wawancara, penerimaan, dan penolakan lewat PHPMailer.
- **Draf email dengan AI:** AI menyusun draf email penolakan yang sopan sesuai nama dan posisi pelamar.

### Untuk Pelamar

- **Cari lowongan:** Lihat semua posisi yang dibuka beserta tugas dan persyaratannya.
- **Lamar online:** Isi data diri dan unggah CV tanpa perlu registrasi.
- **Lacak status:** Masukkan kode lamaran untuk melihat tahap seleksi dan keterangannya.
- **Unduh CV:** Ambil kembali CV yang sudah dikirim.

## Tech Stack

| Bagian | Teknologi |
| --- | --- |
| Backend | PHP native (MySQLi, prepared statement) |
| Database | MySQL |
| Tampilan | Tailwind CSS, Alpine.js, Bootstrap Icons |
| Editor lowongan | CKEditor 5 |
| Email | PHPMailer + SMTP Gmail |
| AI | OpenRouter API |

## Alur Kerja

1. Pelamar memilih lowongan, mengisi formulir, dan mengunggah CV.
2. Sistem menyimpan lamaran dan membuat kode unik, misalnya `UDSHLK-123456`.
3. Admin meninjau data pelamar dan CV, lalu memperbarui statusnya.
4. Kandidat yang lolos menerima email berisi jadwal dan link wawancara.
5. Admin mengirim email hasil akhir, dan pelamar bisa melihat statusnya lewat kode lamaran.

### Status Lamaran

| Status | Arti |
| --- | --- |
| Dalam Antrian | Lamaran masuk dan menunggu ditinjau |
| Review | Tim HR sedang meninjau lamaran |
| Wawancara | Jadwal wawancara dikirim lewat email |
| Diterima | Pelamar diterima |
| Ditolak | Lamaran tidak dilanjutkan |

## Struktur Proyek

```text
hris-recruitment-selection/
├── admin/
│   ├── components/   # navigasi dan tabel pelamar
│   ├── controller/   # proses loker, status, email, dan AI
│   └── pages/        # dashboard, loker, pelamar, wawancara
├── guest/
│   ├── controller/   # proses lamaran dan unduh CV
│   └── pages/        # lowongan, form lamaran, cek status
├── service/          # koneksi database
├── uploads/          # berkas CV
└── database.sql      # tabel admin, loker, pelamar
```$md$ where id = 3;

-- Finjoy
update public.projects set description = $md$## Tentang Proyek

**Finjoy** adalah aplikasi web untuk mencatat dan memahami keuangan pribadi. Pemasukan, pengeluaran, anggaran, tabungan, hutang, serta aset kripto dan saham tercatat di satu tempat dan saling terhubung.

Pencatatan dibuat secepat mungkin dengan bantuan AI: foto struk berubah menjadi transaksi, dan chatbot menjawab pertanyaan berdasarkan kondisi keuangan pengguna.

## Daftar Fitur

### Keuangan

- **Transaksi:** Catat pemasukan dan pengeluaran lengkap dengan kategori, prioritas, dan grafik.
- **Anggaran:** Tetapkan batas bulanan per kategori. Transaksi yang melewati batas akan ditolak.
- **Tabungan:** Buat target tabungan. Progres dihitung otomatis dari transaksi pengisian.
- **Hutang:** Catat hutang dan jatuh temponya. Setiap pembayaran mengurangi sisa hutang dan masuk ke pengeluaran.
- **Portofolio aset:** Masukkan jumlah koin atau lot saham, dan nilainya mengikuti harga pasar.
- **Ekspor laporan:** Unduh laporan transaksi dalam format CSV yang bisa dibuka di Excel.

### Kecerdasan Buatan

- **Scan struk:** Foto struk dibaca AI menjadi nominal, tanggal, kategori, dan deskripsi transaksi.
- **Chatbot keuangan:** Jawaban AI mempertimbangkan saldo, aset, hutang, dan anggaran pengguna.
- **Insight harian:** Saran singkat yang disusun dari transaksi terbaru.

### Akun dan Langganan

- **Verifikasi OTP:** Registrasi dan reset password memakai kode OTP lewat email.
- **Paket Premium:** Membuka scan struk dan menghapus batas penggunaan fitur lain, dibayar lewat Midtrans.

## Tech Stack

| Bagian | Teknologi |
| --- | --- |
| Framework | Nuxt 4 (Vue 3 + Nitro server) |
| Database | SQLite + Prisma ORM |
| Tampilan | Tailwind CSS 4, Chart.js |
| AI | Google Gemini 2.5 Flash |
| Data pasar | CoinGecko API dan API harga saham |
| Pembayaran | Midtrans Snap (mode sandbox) |
| Autentikasi | JWT di cookie, bcrypt, OTP lewat Nodemailer |
| Keamanan | nuxt-security (CSRF dan rate limiting) |

## Cara Kerja

### Scan Struk

1. Pengguna mengunggah foto struk.
2. Server mengirim gambar ke Gemini dan meminta hasil dalam format JSON.
3. Hasilnya tampil di form untuk diperiksa pengguna.
4. Setelah disetujui, data disimpan sebagai transaksi.

### Chatbot AI

Sebelum menjawab, server merangkum saldo, aset, hutang, dan anggaran pengguna sebagai konteks untuk AI. Jawaban dikirim secara *streaming* sehingga teks muncul sedikit demi sedikit.

> [!NOTE]
> Nama dan email pengguna tidak ikut dikirim dalam konteks tersebut, sehingga AI hanya menerima data keuangannya.

### Harga Aset

Harga kripto dan saham diambil dari API pasar lalu disimpan di cache selama 10 menit. Tampilan tetap cepat dan kuota API tidak cepat habis.

## Struktur Proyek

```text
finjoy/
├── app/
│   ├── components/    # form, daftar, dan grafik
│   ├── composables/   # logika transaksi, AI, OCR, pembayaran
│   └── pages/         # transaksi, budget, tabungan, hutang, aset
├── server/
│   ├── api/           # endpoint per fitur
│   └── utils/auth.ts  # validasi sesi
└── prisma/
    └── schema.prisma  # user, transaction, budget, debt, saving, portfolio
```$md$ where id = 7;

-- V-Shop
update public.projects set description = $md$## Tentang Proyek

**V-Shop** adalah toko online sederhana yang mencakup alur belanja dari awal sampai akhir: login, melihat produk, mengisi keranjang, membayar, dan melihat riwayat pembelian.

Proyek ini dibangun dengan **MEVN stack**. Frontend dan backend dipisah, dan keduanya berkomunikasi lewat REST API.

## Daftar Fitur

- **Autentikasi:** Registrasi dan login dengan password yang di-hash dan token JWT.
- **Katalog produk:** Daftar dan halaman detail produk yang datanya diambil dari API.
- **Filter harga:** Geser atau ketik batas harga maksimal untuk menyaring produk.
- **Keranjang:** Tambah dan kurangi produk dengan total harga dan jumlah yang terhitung otomatis.
- **Pembayaran:** Checkout lewat popup Midtrans Snap.
- **Riwayat pembelian:** Produk yang sudah dibayar tercatat otomatis dan bisa dihapus dari riwayat.

## Tech Stack

| Bagian | Teknologi |
| --- | --- |
| Frontend | Vue 3, Vue Router, Pinia, Vite |
| Backend | Node.js, Express 5 |
| Database | MongoDB + Mongoose |
| Autentikasi | JSON Web Token, bcrypt |
| Pembayaran | Midtrans Snap (mode sandbox) |
| Deployment frontend | Netlify |

## Alur Checkout

1. Pengguna menambahkan produk ke keranjang. Produk yang sama hanya menambah jumlahnya.
2. Saat checkout, backend membuat transaksi Midtrans dan mengembalikan token.
3. Popup Midtrans terbuka untuk memilih metode pembayaran.
4. Setelah pembayaran berhasil, isi keranjang dipindahkan ke riwayat dan keranjang dikosongkan.

## Endpoint API

| Method | Endpoint | Fungsi |
| --- | --- | --- |
| `POST` | `/api/auth/register` | Membuat akun |
| `POST` | `/api/auth/login` | Login dan mendapatkan token |
| `GET` | `/api/products` | Daftar produk |
| `GET` | `/api/products/:id` | Detail produk |
| `GET` | `/api/orders/user/:id` | Isi keranjang |
| `POST` | `/api/orders/update/user/:id` | Menambah produk ke keranjang |
| `DELETE` | `/api/orders/delete/user/:id/product` | Mengurangi produk di keranjang |
| `POST` | `/api/payment/getPay` | Membuat token pembayaran |
| `GET` | `/api/history/getHistories/:id` | Riwayat pembelian |

## Struktur Proyek

```text
v-shop/
├── client/
│   └── src/
│       ├── components/   # navigasi, jumbotron, kartu produk
│       ├── stores/       # auth, keranjang, riwayat (Pinia)
│       └── views/        # home, produk, checkout, riwayat
└── server/
    └── app/
        ├── controllers/  # logika tiap endpoint
        ├── models/       # User, Product, Order, HistoryOrder
        └── routes/       # definisi rute API
```$md$ where id = 5;

-- PT Citra Pasirmandiri
update public.projects set description = $md$## Tentang Proyek

Website company profile untuk **PT Citra Pasirmandiri** yang dilengkapi admin panel. Perusahaan dapat memperbarui isi halaman depan, mulai dari banner, layanan, sampai profil dan lokasi, tanpa menyentuh kode.

Konten disimpan di database dan disajikan lewat API, sehingga perubahan di admin panel langsung tampil di halaman depan.

## Daftar Fitur

### Halaman Depan

- **Hero:** Judul, deskripsi, dan gambar utama yang bisa diganti dari admin panel.
- **Layanan:** Daftar layanan lengkap dengan detail, keunggulan, dan spesifikasi.
- **Profil dan lokasi:** Informasi perusahaan, alamat, dan peta.
- **Animasi:** Transisi saat halaman dimuat dan digulir menggunakan GSAP.
- **Skeleton loading:** Kerangka tampilan muncul selama konten dimuat.
- **Sitemap:** Dibuat otomatis untuk membantu mesin pencari.

### Admin Panel

- **Login admin:** Halaman admin dan API pengelolaan konten hanya bisa diakses setelah login.
- **Dashboard:** Ringkasan jumlah layanan dan pintasan ke setiap bagian.
- **Kelola layanan:** Tambah, edit, dan hapus layanan.
- **Edit halaman:** Ubah konten hero dan profil perusahaan.
- **Upload gambar:** Unggah gambar baru dan ganti gambar lama.

## Tech Stack

| Bagian | Teknologi |
| --- | --- |
| Framework | Nuxt 4 (Vue 3 + Nitro server) |
| Database | SQLite di Turso (libSQL) |
| ORM | Prisma |
| Tampilan | Tailwind CSS, Lucide Icons |
| Animasi | GSAP + ScrollTrigger |
| State management | Pinia |
| Autentikasi | JWT di cookie `httpOnly`, bcrypt |
| Deployment | Vercel |

## Cara Kerja

1. Admin login, lalu server menyimpan token JWT di cookie `httpOnly`.
2. Admin mengubah konten lewat form di admin panel.
3. API memeriksa token sebelum menyimpan perubahan ke database.
4. Halaman depan mengambil seluruh konten dari satu endpoint, `/api/content`.

## Endpoint API

| Method | Endpoint | Fungsi |
| --- | --- | --- |
| `GET` | `/api/content` | Seluruh konten halaman depan |
| `POST` | `/api/auth/login` | Login admin |
| `PUT` | `/api/admin/hero` | Mengubah hero |
| `PUT` | `/api/admin/about` | Mengubah profil perusahaan |
| `POST` | `/api/admin/services` | Menambah layanan |
| `PUT` | `/api/admin/services/:id` | Mengubah layanan |
| `DELETE` | `/api/admin/services/:id` | Menghapus layanan |

## Struktur Proyek

```text
citra-pasirmandiri/
├── app/
│   ├── components/    # header, footer, section, skeleton
│   ├── middleware/    # proteksi halaman admin
│   └── pages/         # halaman depan, login, admin
├── server/
│   ├── api/           # auth, content, admin
│   └── utils/         # JWT, auth, koneksi Prisma
└── prisma/
    └── schema.prisma  # User, Hero, Service, About
```$md$ where id = 10;

-- SatSetFit
update public.projects set description = $md$## Tentang Proyek

**SatSetFit** membantu pengguna mengetahui kebutuhan kalori hariannya. Dari data usia, berat, tinggi, dan aktivitas fisik, aplikasi menghitung BMI, BMR, dan TDEE.

Selain kalkulator, tersedia panduan gizi, video latihan di rumah, dan asisten AI yang menjawab berdasarkan hasil perhitungan pengguna.

## Daftar Fitur

### Fitur Utama

- **Kalkulator kalori:** Hitung BMI, BMR, dan TDEE dari data tubuh dan tingkat aktivitas.
- **Panduan gizi:** Informasi Isi Piringku, pesan gizi seimbang, serta batas gula, garam, dan lemak.
- **Latihan di rumah:** 10 gerakan dengan video YouTube. Klik nama gerakan untuk lompat ke menit yang sesuai.
- **Artikel dan produk:** Daftar artikel dan produk kesehatan yang diambil dari database.

### Fitur Premium

- **Chatbot AI:** Asisten kesehatan yang memahami hasil perhitungan dan riwayat percakapan.
- **Riwayat perhitungan:** Simpan hasil BMI, BMR, dan TDEE untuk memantau perkembangan.

### Akun

- **Verifikasi email:** Registrasi diselesaikan dengan kode OTP yang berlaku 5 menit.
- **Lupa password:** Reset password dengan kode OTP lewat email.
- **Langganan Premium:** Aktif selama 30 hari dan dibayar lewat Midtrans.

## Tech Stack

| Bagian | Teknologi |
| --- | --- |
| Frontend | Vue 3, Vue Router, Pinia, Bootstrap 5, Vite |
| Backend | Node.js, Express 5 |
| Database | MongoDB + Mongoose |
| AI | OpenRouter |
| Autentikasi | JWT di cookie `httpOnly`, bcrypt, OTP |
| Pembayaran | Midtrans Snap (mode sandbox) |
| Deployment frontend | Netlify |

## Rumus Perhitungan

BMR dihitung dengan rumus **Mifflin-St Jeor**, lalu dikalikan faktor aktivitas untuk mendapatkan TDEE.

```text
BMI          = berat (kg) / tinggi (m)²
BMR pria     = 10 × berat + 6,25 × tinggi (cm) − 5 × usia + 5
BMR wanita   = 10 × berat + 6,25 × tinggi (cm) − 5 × usia − 161
TDEE         = BMR × tingkat aktivitas
```

## Cara Kerja Chatbot

1. Pengguna mengisi data tubuh di kalkulator.
2. Pertanyaan dikirim ke server bersama hasil perhitungan dan riwayat chat.
3. Server menyusun konteks tersebut menjadi prompt untuk model AI di OpenRouter.
4. Jawaban dikembalikan dalam format Markdown dan ditampilkan di jendela chat.

> [!NOTE]
> Jawaban AI bersifat informasi umum dan bukan pengganti konsultasi dengan tenaga medis.

## Struktur Proyek

```text
satsetfit/
├── client/
│   └── src/
│       ├── components/    # kalkulator, gizi, chatbot
│       ├── composables/   # rumus dan data latihan
│       ├── pages/         # kalkulator, gizi, latihan, akun
│       └── stores/        # auth dan notifikasi
└── server/
    ├── controllers/       # auth, AI, pembayaran, premium
    ├── models/            # User, Otp, Article, Product
    ├── routes/            # rute API
    └── utils/             # email dan OpenRouter
```$md$ where id = 2;

-- Website Portofolio Pribadi
update public.projects set description = $md$## Tentang Proyek

Website yang sedang Anda buka ini. Isinya profil, proyek, keahlian, dan sertifikat saya, lengkap dengan admin panel untuk mengelola semuanya.

Seluruh konten tersimpan di Supabase, jadi menambah proyek atau sertifikat baru tidak memerlukan perubahan kode maupun deploy ulang.

## Daftar Fitur

### Untuk Pengunjung

- **Profil dan keahlian:** Ringkasan tentang saya beserta teknologi yang saya gunakan.
- **Daftar proyek:** Setiap proyek punya halaman detail dengan video demo dan dokumentasi.
- **Sertifikat:** Daftar sertifikat yang diurutkan dari yang terbaru.
- **Form kontak:** Kirim pesan langsung dari website.
- **Responsif:** Tampilan menyesuaikan layar ponsel, tablet, dan desktop.

### Admin Panel

- **Login aman:** Halaman admin dilindungi Supabase Auth.
- **Kelola konten:** Tambah, edit, dan hapus proyek, keahlian, dan sertifikat.
- **Editor Markdown:** Tulis dokumentasi proyek dengan preview yang sama seperti halaman publik.
- **Upload gambar:** Gambar disimpan di Supabase Storage.
- **Kotak masuk:** Baca dan hapus pesan dari pengunjung.

## Tech Stack

| Bagian | Teknologi |
| --- | --- |
| Frontend | Vue 3, Vue Router, Vite |
| Tampilan | Bootstrap 5, Bootstrap Icons, CSS kustom |
| Animasi | AOS |
| Backend | Supabase (PostgreSQL, Auth, Storage) |
| Markdown | Marked + DOMPurify |
| Analitik | Vercel Analytics |
| Deployment | Vercel |

## Cara Kerja

1. Admin login dan menulis konten lewat admin panel.
2. Data disimpan di Supabase, sedangkan gambar masuk ke Supabase Storage.
3. Halaman publik mengambil data langsung dari Supabase saat dibuka.
4. Dokumentasi Markdown diubah menjadi HTML, dibersihkan dari kode berbahaya, lalu dilengkapi daftar isi otomatis.

## Struktur Proyek

```text
rafi-portfolio/
└── src/
    ├── assets/        # tema global
    ├── components/    # section halaman utama dan editor Markdown
    ├── pages/
    │   ├── Admin/     # login, dashboard, dan form konten
    │   ├── Main.vue
    │   └── ProjectDetail.vue
    ├── router/        # rute dan proteksi halaman admin
    ├── utils/         # pengolah Markdown
    └── supabase.js    # koneksi Supabase
```$md$ where id = 8;

-- Yappr
update public.projects set description = $md$## Tentang Proyek

**Yappr** adalah aplikasi media sosial yang terinspirasi dari X/Twitter. Pengguna bisa membuat twit, berinteraksi dengan pengguna lain, dan mengobrol secara *realtime*.

Proyek ini dibangun untuk mempelajari cara kerja fitur media sosial, seperti timeline, relasi pengikut, notifikasi, akun privat, dan WebSocket.

> [!NOTE]
> Website ini memakai hosting gratis. Saat pertama kali dibuka, server mungkin perlu waktu sekitar 3–5 menit untuk aktif.

## Daftar Fitur

### Twit dan Interaksi

- **Buat twit:** Tulis hingga 280 karakter, lengkap dengan gambar atau video.
- **Mention dan hashtag:** Sebut hingga 5 pengguna dalam satu twit dan kelompokkan topik dengan hashtag.
- **Balasan:** Komentari twit orang lain atau twit sendiri.
- **Like dan repost:** Sukai atau bagikan ulang twit, dan batalkan kapan saja.
- **Hapus twit:** Hapus twit yang sudah dibuat.

### Jejaring Sosial

- **Timeline:** Menampilkan twit dari akun yang diikuti, termasuk yang mereka sukai dan bagikan ulang.
- **Follow dan unfollow:** Ikuti akun publik atau kirim permintaan ke akun privat.
- **Akun privat:** Batasi siapa yang bisa melihat twit, serta terima atau tolak permintaan mengikuti.
- **Profil:** Lihat twit, like, dan repost pengguna, serta ubah nama, bio, dan foto.
- **Pencarian:** Temukan pengguna lain dengan kata kunci.

### Komunikasi

- **Chat realtime:** Pesan langsung antar pengguna lewat WebSocket.
- **Notifikasi:** Pemberitahuan untuk like, repost, komentar, mention, dan permintaan mengikuti.
- **Trending hashtag:** 10 hashtag yang paling sering dipakai dalam 7 hari terakhir.

### Akun dan Keamanan

- **Verifikasi OTP:** Registrasi dan reset password dikonfirmasi lewat kode 6 digit di email.
- **Proteksi sistem:** Dilengkapi perlindungan CSRF dan pembatasan jumlah request.

## Tech Stack

| Bagian | Teknologi |
| --- | --- |
| Framework | Nuxt 4 (Vue 3 + Nitro server) |
| Database | SQLite di Turso (libSQL) |
| ORM | Prisma |
| Realtime | WebSocket (Nitro) |
| Media | Cloudinary |
| Editor twit | Tiptap |
| Tampilan | Tailwind CSS, Bootstrap Icons |
| State management | Pinia |
| Autentikasi | JWT (access dan refresh token), bcrypt, OTP lewat Nodemailer |
| Keamanan | nuxt-security |

## Cara Kerja

### Chat Realtime

1. Saat halaman chat dibuka, browser membuat koneksi WebSocket dan bergabung ke ruang chat.
2. Pesan yang dikirim disimpan ke database.
3. Server meneruskan pesan itu ke semua peserta yang sedang terhubung.

### Publikasi Twit

1. Server memeriksa panjang teks dan jumlah mention.
2. Gambar atau video diunggah ke Cloudinary.
3. Twit, hashtag, mention, dan notifikasi disimpan dalam satu transaksi database, sehingga data tidak tersimpan setengah jalan.

### Sesi Login

Access token berlaku 15 menit. Setelah kedaluwarsa, server membuat token baru memakai refresh token yang berlaku 7 hari, sehingga pengguna tidak perlu sering login ulang.

## Struktur Proyek

```text
yappr/
├── app/
│   ├── components/    # kartu twit, editor, navigasi
│   ├── composables/   # aksi twit, mention, toast
│   ├── pages/         # timeline, chat, profil, pencarian
│   └── stores/        # data login
├── server/
│   ├── api/           # twit, follow, like, repost, chat, notifikasi
│   ├── routes/        # WebSocket chat
│   └── utils/         # sesi dan koneksi Prisma
└── prisma/
    └── schema.prisma  # User, Twit, Follow, Like, Chat, dan lainnya
```$md$ where id = 6;

-- Kode Finjoy memakai SQLite (lihat prisma/schema.prisma), bukan MySQL.
update public.projects set tech_stack = array_replace(tech_stack, 'MySQL', 'SQLite') where id = 7;

commit;
