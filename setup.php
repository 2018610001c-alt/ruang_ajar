<?php
declare(strict_types=1);
$lockFile = __DIR__ . '/.ruangajar-installed';
if (is_file($lockFile)) {
    http_response_code(403);
    exit('Instalasi sudah dilakukan. Hapus setup.php dari hosting.');
}
$configFile = __DIR__ . '/config.php';
$message = '';
$done = false;
$hasAdmin = false;
if (!is_file($configFile)) {
    $message = 'Konfigurasi database belum ditemukan. Salin config.sample.php menjadi config.php dan isi kredensial database hosting terlebih dahulu.';
} else {
    require __DIR__ . '/bootstrap.php';
    if (empty($_SESSION['setup_csrf'])) $_SESSION['setup_csrf'] = bin2hex(random_bytes(32));
    try {
        $exists = $pdo->query("SHOW TABLES LIKE 'admins'")->fetchColumn();
        if ($exists) $hasAdmin = (int)$pdo->query('SELECT COUNT(*) FROM admins')->fetchColumn() > 0;
    } catch (Throwable $error) { $hasAdmin = false; }
    if ($hasAdmin) {
        $message = 'Akun pengelola sudah tersedia. Installer tidak dapat dijalankan ulang. Hapus setup.php dari hosting.';
    }
    if ($_SERVER['REQUEST_METHOD'] === 'POST' && !$hasAdmin) {
        $sentToken = (string)($_POST['setup_csrf'] ?? '');
        if ($sentToken === '' || !hash_equals((string)($_SESSION['setup_csrf'] ?? ''), $sentToken)) {
            $message = 'Token keamanan tidak valid. Muat ulang halaman lalu coba kembali.';
        } else {
        $username = trim((string)($_POST['username'] ?? ''));
        $email = strtolower(trim((string)($_POST['email'] ?? '')));
        $password = (string)($_POST['password'] ?? '');
        $confirm = (string)($_POST['confirm'] ?? '');
        if (strlen($username) < 4 || strlen($username) > 80) {
            $message = 'Nama pengguna harus terdiri dari 4–80 karakter.';
        } elseif (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            $message = 'Masukkan alamat email pemulihan yang valid.';
        } elseif (strlen($password) < 12) {
            $message = 'Kata sandi minimal 12 karakter.';
        } elseif ($password !== $confirm) {
            $message = 'Konfirmasi kata sandi tidak sama.';
        } else {
            try {
                $schema = file_get_contents(__DIR__ . '/schema.sql');
                foreach (preg_split('/;\s*(?:\r?\n|$)/', (string)$schema) as $statement) {
                    if (trim($statement) !== '') $pdo->exec($statement);
                }
                $seed = file_get_contents(__DIR__ . '/catalog_seed.sql');
                foreach (preg_split('/;\s*(?:\r?\n|$)/', (string)$seed) as $statement) {
                    if (trim($statement) !== '') $pdo->exec($statement);
                }
                $stmt = $pdo->prepare('INSERT INTO admins (username, email, password_hash) VALUES (?, ?, ?)');
                $stmt->execute([$username, $email, password_hash($password, PASSWORD_DEFAULT)]);
                file_put_contents($lockFile, date('c'));
                $done = true;
                $message = 'Instalasi berhasil. Masuk melalui tautan Panel Pengelola pada website, lalu hapus file setup.php dari hosting.';
            } catch (Throwable $error) {
                $message = 'Instalasi gagal. Periksa hak akses database dan pastikan database dapat membuat tabel. Detail: ' . htmlspecialchars($error->getMessage(), ENT_QUOTES, 'UTF-8');
            }
        }
        }
    }
}
?><!doctype html><html lang="id"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Instalasi Ruang Ajar</title><style>
*{box-sizing:border-box}body{margin:0;background:#f1f4f0;color:#203e42;font:16px/1.6 Arial,sans-serif;display:grid;min-height:100vh;place-items:center;padding:20px}.card{background:#fff;width:min(100%,560px);padding:30px;border:1px solid #dce5dd;border-radius:18px;box-shadow:0 16px 50px #1d45441a}h1{margin:0 0 8px;font-size:28px}.muted{color:#697d75;font-size:14px}.message{background:#f8f2e6;border:1px solid #eaddc3;padding:12px;border-radius:10px;margin:18px 0;font-size:14px}.success{background:#edf7ef;border-color:#c9e5ce}.field{display:block;margin:15px 0}.field span{display:block;font-size:13px;font-weight:bold;margin-bottom:6px}input{width:100%;padding:12px;border:1px solid #d7e1d9;border-radius:9px;font:inherit}button{border:0;background:#1c4a50;color:#fff;border-radius:9px;padding:13px 18px;font-weight:bold;cursor:pointer;width:100%;margin-top:10px}code{background:#f1f4f0;padding:2px 5px;border-radius:4px}
</style></head><body><main class="card"><h1>Instalasi Ruang Ajar</h1><p class="muted">Buat akun pengelola pertama dan daftarkan email aktif untuk pemulihan akun. Verifikasi email dapat dikirim setelah website terpasang.</p><?php if ($message): ?><div class="message <?= $done ? 'success' : '' ?>"><?= htmlspecialchars($message, ENT_QUOTES, 'UTF-8') ?></div><?php endif; ?><?php if (!$done && !$hasAdmin && is_file($configFile)): ?><form method="post"><input type="hidden" name="setup_csrf" value="<?= htmlspecialchars((string)($_SESSION['setup_csrf'] ?? ''), ENT_QUOTES, 'UTF-8') ?>"><label class="field"><span>Username pengelola</span><input name="username" required minlength="4" maxlength="80" autocomplete="username"></label><label class="field"><span>Email pemulihan akun</span><input type="email" name="email" required maxlength="190" autocomplete="email"></label><label class="field"><span>Kata sandi (minimal 12 karakter)</span><input type="password" name="password" required minlength="12" autocomplete="new-password"></label><label class="field"><span>Ulangi kata sandi</span><input type="password" name="confirm" required minlength="12" autocomplete="new-password"></label><button type="submit">Buat akun dan instal database</button></form><?php endif; ?></main></body></html>
