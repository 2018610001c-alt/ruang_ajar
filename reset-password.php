<?php
declare(strict_types=1);
require __DIR__ . '/bootstrap.php';
ensure_admin_account_schema($pdo);
$message = '';
$success = false;
$token = (string)($_GET['token'] ?? $_POST['token'] ?? '');
$validToken = preg_match('/^[a-f0-9]{64}$/', $token) === 1;
$reset = null;
if ($validToken) {
    $stmt = $pdo->prepare('SELECT id, admin_id FROM admin_password_resets WHERE token_hash = ? AND used_at IS NULL AND expires_at > NOW() LIMIT 1');
    $stmt->execute([hash('sha256', $token)]);
    $reset = $stmt->fetch() ?: null;
}
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $password = (string)($_POST['password'] ?? '');
    $confirm = (string)($_POST['confirm'] ?? '');
    if (!$reset) {
        $message = 'Tautan pemulihan tidak valid, sudah digunakan, atau telah kedaluwarsa. Ajukan tautan baru dari halaman login.';
    } elseif (strlen($password) < 12) {
        $message = 'Password baru harus terdiri dari minimal 12 karakter.';
    } elseif (!hash_equals($password, $confirm)) {
        $message = 'Konfirmasi password tidak sama.';
    } else {
        $pdo->beginTransaction();
        try {
            $update = $pdo->prepare('UPDATE admins SET password_hash = ?, session_version = session_version + 1 WHERE id = ?');
            $update->execute([password_hash($password, PASSWORD_DEFAULT), (int)$reset['admin_id']]);
            $used = $pdo->prepare('UPDATE admin_password_resets SET used_at = NOW() WHERE id = ? AND used_at IS NULL');
            $used->execute([(int)$reset['id']]);
            $pdo->prepare('DELETE FROM admin_password_resets WHERE admin_id = ? AND id <> ?')->execute([(int)$reset['admin_id'], (int)$reset['id']]);
            $pdo->commit();
            $success = true;
            $message = 'Password berhasil diperbarui. Silakan kembali ke website dan masuk menggunakan username atau email serta password baru.';
            $reset = null;
        } catch (Throwable $error) {
            if ($pdo->inTransaction()) $pdo->rollBack();
            $message = 'Password belum berhasil diperbarui. Silakan coba kembali.';
        }
    }
} elseif (!$reset) {
    $message = 'Tautan pemulihan tidak valid, sudah digunakan, atau telah kedaluwarsa. Ajukan tautan baru dari halaman login.';
}
?><!doctype html><html lang="id"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Atur Ulang Password — Ruang Ajar</title><style>
*{box-sizing:border-box}body{margin:0;min-height:100vh;display:grid;place-items:center;padding:22px;background:#f1f4f0;color:#203e42;font:15px/1.6 Arial,sans-serif}.card{width:min(100%,520px);background:#fff;border:1px solid #dce5dd;border-radius:18px;padding:28px;box-shadow:0 16px 50px #1d45441a}h1{font-size:25px;margin:0 0 8px}.muted{color:#687b74;font-size:14px}.message{background:#fff4e5;border:1px solid #ead6b8;padding:12px;border-radius:10px;margin:18px 0;font-size:14px}.message.success{background:#edf7ef;border-color:#c9e5ce}label{display:block;margin:14px 0;font-weight:bold;font-size:13px}input{display:block;width:100%;padding:12px;margin-top:6px;border:1px solid #d7e1d9;border-radius:9px;font:inherit}button,.link{display:inline-block;border:0;background:#1c4a50;color:#fff;border-radius:9px;padding:12px 17px;font-weight:bold;text-decoration:none;cursor:pointer}button{width:100%;margin-top:8px}.link{background:#f1f4f0;color:#315458;margin-top:14px}.hint{font-size:12px;color:#718079}
</style></head><body><main class="card"><h1>Atur Ulang Password</h1><p class="muted">Ruang Ajar · Panel Pengelola</p><?php if ($message): ?><div class="message <?= $success ? 'success' : '' ?>"><?= htmlspecialchars($message, ENT_QUOTES, 'UTF-8') ?></div><?php endif; ?><?php if ($reset && !$success): ?><form method="post"><input type="hidden" name="token" value="<?= htmlspecialchars($token, ENT_QUOTES, 'UTF-8') ?>"><label>Password baru<input type="password" name="password" minlength="12" autocomplete="new-password" required></label><label>Ulangi password baru<input type="password" name="confirm" minlength="12" autocomplete="new-password" required></label><p class="hint">Gunakan minimal 12 karakter dan jangan gunakan password yang sama dengan akun lain.</p><button type="submit">Simpan Password Baru</button></form><?php endif; ?><a class="link" href="index.html">Kembali ke Ruang Ajar</a></main></body></html>
