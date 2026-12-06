<?php
/**
 * Salin file ini menjadi config.php, kemudian isi kredensial database dari hosting.
 * Jangan bagikan config.php karena berisi kredensial database.
 */
return [
    'db' => [
        'host' => 'localhost',
        'name' => 'ruang_ajar',
        'user' => 'root',
        'pass' => '',
        'charset' => 'utf8mb4',
    ],
    'session_name' => 'ruangajar_admin_session',
 // Isi URL website tanpa garis miring di akhir, termasuk subfolder jika ada.
    'site_url' => 'http://localhost/ruang_ajar',
    // Gunakan alamat email yang sudah dibuat pada hosting agar email akun dapat dikirim.
    'mail_from' => 'no-reply@domain-anda.com',
];
