# Ruang Ajar — E-Modul Literasi Digital Guru

Ruang Ajar adalah e-modul pelatihan Canva untuk guru. Pengguna dapat mempelajari empat proyek praktik, membuka referensi Materi dan Bank Soal, serta mengirim tautan hasil karya. Panel Pengelola digunakan untuk mengatur katalog, bahan pembelajaran, dan moderasi hasil karya.

## Isi e-modul

1. **Proyek 1 — Pengenalan Canva:** mengenal ruang kerja dan fitur dasar Canva.
2. **Proyek 2 — LK Digital:** menyusun lembar kerja digital, mulai dari identitas, tujuan, materi, aktivitas, hingga pembagian hasil.
3. **Proyek 3 — Presentasi:** membuat presentasi pembelajaran.
4. **Proyek 4 — Video Pembelajaran:** membuat video pembelajaran singkat.
5. **Referensi:** membaca Materi dan contoh Bank Soal berdasarkan kelas, program/konsentrasi, mata pelajaran, dan materi.
6. **Hasil Karya:** melihat tautan karya yang telah disetujui pengelola.

## Hak akses

### Guru / pengunjung

- Membaca materi e-modul dan mengikuti Proyek 1–4 tanpa masuk ke Panel Pengelola.
- Membuka Materi dan contoh Bank Soal pada halaman Referensi.
- Mengirim tautan LK, presentasi, atau video tanpa login.
- Melihat karya yang telah disetujui pengelola.

### Pengelola

- Mengelola program/konsentrasi dan mata pelajaran.
- Menambah, mengubah, menghapus, dan mengatur publikasi Materi.
- Menambah, mengubah, menghapus, dan mengatur publikasi contoh Bank Soal serta mengaitkan soal dengan Materi.
- Menyetujui, menolak, atau menghapus kiriman Hasil Karya.
- Mengubah username, email, dan password melalui Pengaturan Akun.
- Memulihkan password melalui alamat email yang telah diverifikasi.

## Persyaratan sistem

- PHP 8.0 atau lebih baru.
- MySQL atau MariaDB.
- Ekstensi PHP PDO MySQL dan JSON.
- HTTPS/SSL untuk penggunaan pada hosting publik.

Website memerlukan PHP dan database. Hosting statis saja tidak dapat menjalankan API, Panel Pengelola, dan penyimpanan data.

## Instalasi lokal dengan XAMPP

1. Ekstrak folder `ruang_ajar` ke dalam direktori `htdocs` XAMPP.
2. Jalankan Apache dan MySQL dari XAMPP.
3. Buat database kosong bernama `ruang_ajar` melalui phpMyAdmin.
4. Buka `config.php`, lalu sesuaikan nama database, username, password, dan `site_url` dengan konfigurasi lokal.
5. Buka `http://localhost/ruang_ajar/setup.php`.
6. Buat username, email pemulihan, dan password pengelola. Password harus terdiri dari minimal 12 karakter.
7. Setelah instalasi berhasil, buka `http://localhost/ruang_ajar/`.
8. Masuk ke **Panel Pengelola** untuk menambahkan Materi dan contoh Bank Soal.

Setelah instalasi selesai, hapus `setup.php` dari folder website yang dipublikasikan. Jangan menjalankan ulang installer pada database yang sudah digunakan.

## Instalasi pada hosting

1. Buat database MySQL/MariaDB dan user database melalui panel hosting, lalu berikan hak akses ke database tersebut.
2. Unggah isi folder `ruang_ajar` ke direktori website. Pastikan `index.html`, `api.php`, `setup.php`, dan `config.php` berada pada folder utama website.
3. Edit `config.php` dengan host, nama database, username, password, alamat website (`site_url`), dan email pengirim (`mail_from`).
4. Buka alamat `https://domain-anda/setup.php` dan buat akun pengelola.
5. Setelah instalasi berhasil, hapus `setup.php` dari hosting.
6. Pastikan HTTPS aktif sebelum menggunakan Panel Pengelola.

Jangan membagikan `config.php` karena file tersebut berisi kredensial database. Atur `site_url` sesuai alamat website, termasuk subfolder apabila website dipasang di dalam subfolder.

## Penggunaan Panel Pengelola

- **Program/konsentrasi:** pilih atau ubah kelas dan nama program.
- **Mata pelajaran:** pilih program, lalu tambahkan atau ubah nama mata pelajaran. Menghapus mata pelajaran juga menghapus Materi dan soal yang terhubung dengannya.
- **Materi:** pilih mata pelajaran, isi judul, deskripsi, tautan tambahan (opsional), dan status publikasi.
- **Bank Soal:** pilih mata pelajaran dan Materi terkait, lalu isi pertanyaan, opsi jawaban, kunci, serta pembahasan. Bank Soal ditampilkan sebagai contoh untuk dibaca, bukan sebagai kuis.
- **Hasil Karya:** kiriman baru berstatus menunggu. Setujui kiriman agar tautannya tampil pada halaman publik. Daftar dipisahkan berdasarkan Proyek 2, Proyek 3, dan Proyek 4.
- **Pengaturan Akun:** perubahan identitas memerlukan password saat ini. Email baru aktif setelah verifikasi.

## Penyimpanan hasil karya

Hasil karya yang dikirim hanya menyimpan judul, proyek, kelas, mata pelajaran, dan tautan. File tetap berada pada layanan tempat guru membuat atau menyimpannya, misalnya Canva atau Google Drive. Tautan hanya dapat dilihat publik setelah disetujui pengelola.

## Struktur file utama

- `index.html` — halaman e-modul dan Panel Pengelola.
- `assets/css/style.css` — tampilan dan responsivitas.
- `assets/js/app.js` — navigasi, formulir, data, dan interaksi.
- `assets/images/steps/` — ilustrasi panduan langkah Canva.
- `api.php` dan `bootstrap.php` — API, koneksi database, dan sesi pengelola.
- `config.php` — pengaturan koneksi database dan alamat website.
- `schema.sql` — struktur tabel yang digunakan installer.
- `catalog_seed.sql` — katalog awal kelas, program, dan mata pelajaran.
- `migration-bank-soal-materi.sql` — bantuan manual untuk database lama apabila penambahan relasi Materi pada Bank Soal tidak berhasil otomatis.
- `setup.php` — installer awal.
- `reset-password.php` dan `verify-email.php` — halaman pemulihan serta verifikasi email pengelola.
- `ruang_ajar.sql` — salinan struktur database beserta data katalog dan bahan contoh.

## Catatan penggunaan

- Ilustrasi langkah Canva merupakan mockup edukatif, bukan tangkapan layar langsung dari Canva. Nama atau letak menu Canva dapat berubah.
- Materi dan contoh Bank Soal pada katalog dapat disesuaikan melalui Panel Pengelola.
- Gunakan tautan publik yang dapat dibuka oleh penerima. Jangan memasukkan data pribadi sensitif pada judul atau tautan karya.
