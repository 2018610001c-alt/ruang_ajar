<?php
declare(strict_types=1);
require __DIR__ . '/bootstrap.php';
ensure_admin_account_schema($pdo);
$token = (string)($_GET['token'] ?? '');
$message = 'Tautan verifikasi tidak valid atau telah kedaluwarsa.';
$success = false;
if (preg_match('/^[a-f0-9]{64}$/', $token) === 1) {
    $stmt = $pdo->prepare('SELECT id, pending_email FROM admins WHERE email_verify_token_hash = ? AND email_verify_expires_at > NOW() AND pending_email IS NOT NULL LIMIT 1');
    $stmt->execute([hash('sha256', $token)]);
    $admin = $stmt->fetch();
    if ($admin) {
        try {
            $update = $pdo->prepare('UPDATE admins SET email = pending_email, email_verified_at = NOW(), pending_email = NULL, email_verify_token_hash = NULL, email_verify_expires_at = NULL WHERE id = ?');
            $update->execute([(int)$admin['id']]);
            $message = 'Alamat email berhasil diverifikasi dan sekarang menjadi email akun pengelola. Email ini dapat digunakan untuk pemulihan password.';
            $success = true;
        } catch (Throwable $error) {
            $message = 'Email tidak dapat diperbarui. Pastikan alamat tersebut belum digunakan akun lain, lalu ulangi dari Pengaturan Akun.';
        }
    }
}
?><!doctype html><html lang="id"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Verifikasi Email — Ruang Ajar</title><style>
*{box-sizing:border-box}body{margin:0;min-height:100vh;display:grid;place-items:center;padding:22px;background:#f1f4f0;color:#203e42;font:15px/1.6 Arial,sans-serif}.card{width:min(100%,520px);background:#fff;border:1px solid #dce5dd;border-radius:18px;padding:28px;box-shadow:0 16px 50px #1d45441a}h1{font-size:25px;margin:0 0 8px}.muted{color:#687b74;font-size:14px}.message{background:#fff4e5;border:1px solid #ead6b8;padding:14px;border-radius:10px;margin:18px 0}.message.success{background:#edf7ef;border-color:#c9e5ce}a{display:inline-block;background:#1c4a50;color:#fff;border-radius:9px;padding:12px 17px;font-weight:bold;text-decoration:none;margin-top:12px}
</style></head><body><main class="card"><h1>Verifikasi Email</h1><p class="muted">Ruang Ajar · Panel Pengelola</p><div class="message <?= $success ? 'success' : '' ?>"><?= htmlspecialchars($message, ENT_QUOTES, 'UTF-8') ?></div><a href="index.html">Kembali ke Ruang Ajar</a></main></body></html>
