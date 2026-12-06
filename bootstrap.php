<?php
declare(strict_types=1);
$configFile = __DIR__ . '/config.php';
if (!is_file($configFile)) {
    http_response_code(503);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode(['ok' => false, 'message' => 'Konfigurasi belum tersedia. Buat file config.php dan isi kredensial database.']);
    exit;
}
$config = require $configFile;
$db = $config['db'] ?? [];
$dsn = sprintf('mysql:host=%s;dbname=%s;charset=%s', $db['host'] ?? 'localhost', $db['name'] ?? '', $db['charset'] ?? 'utf8mb4');
try {
    $pdo = new PDO($dsn, $db['user'] ?? '', $db['pass'] ?? '', [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
} catch (Throwable $error) {
    http_response_code(503);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode(['ok' => false, 'message' => 'Koneksi database gagal. Periksa config.php dan database hosting.']);
    exit;
}

$sessionName = preg_replace('/[^a-zA-Z0-9_]/', '', (string)($config['session_name'] ?? 'ruangajar_admin_session'));
session_name($sessionName ?: 'ruangajar_admin_session');
$secureCookie = !empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off';
session_set_cookie_params([
    'lifetime' => 0,
    'path' => '/',
    'secure' => $secureCookie,
    'httponly' => true,
    'samesite' => 'Lax',
]);
if (session_status() !== PHP_SESSION_ACTIVE) session_start();

function json_response(array $payload, int $status = 200): void {
    http_response_code($status);
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
    echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}
function request_data(): array {
    $raw = file_get_contents('php://input');
    $data = json_decode($raw ?: '{}', true);
    return is_array($data) ? $data : [];
}
function require_admin(): void {
    global $pdo;
    if (empty($_SESSION['admin_id'])) json_response(['ok' => false, 'message' => 'Silakan masuk sebagai pengelola.'], 401);
    try {
        $stmt = $pdo->prepare('SELECT session_version FROM admins WHERE id = ? LIMIT 1');
        $stmt->execute([(int)$_SESSION['admin_id']]);
        $version = $stmt->fetchColumn();
        if ($version === false || (int)$version !== (int)($_SESSION['admin_session_version'] ?? 0)) {
            $_SESSION = [];
            if (session_status() === PHP_SESSION_ACTIVE) session_destroy();
            json_response(['ok' => false, 'message' => 'Sesi berakhir. Silakan masuk kembali.'], 401);
        }
    } catch (Throwable $error) {
        json_response(['ok' => false, 'message' => 'Sesi pengelola tidak dapat diverifikasi.'], 503);
    }
}

/** Menjaga kompatibilitas struktur akun pada database yang sudah digunakan. */
function ensure_admin_account_schema(PDO $pdo): void {
    $exists = $pdo->query("SHOW TABLES LIKE 'admins'")->fetchColumn();
    if (!$exists) return;
    $columns = [
        'email' => "ALTER TABLE admins ADD COLUMN email VARCHAR(190) NULL AFTER username",
        'email_verified_at' => "ALTER TABLE admins ADD COLUMN email_verified_at DATETIME NULL AFTER email",
        'pending_email' => "ALTER TABLE admins ADD COLUMN pending_email VARCHAR(190) NULL AFTER email_verified_at",
        'email_verify_token_hash' => "ALTER TABLE admins ADD COLUMN email_verify_token_hash CHAR(64) NULL AFTER pending_email",
        'email_verify_expires_at' => "ALTER TABLE admins ADD COLUMN email_verify_expires_at DATETIME NULL AFTER email_verify_token_hash",
        'session_version' => "ALTER TABLE admins ADD COLUMN session_version INT UNSIGNED NOT NULL DEFAULT 1 AFTER password_hash",
    ];
    foreach ($columns as $name => $sql) {
        $stmt = $pdo->query("SHOW COLUMNS FROM admins LIKE " . $pdo->quote($name));
        if (!$stmt->fetch()) {
            try { $pdo->exec($sql); }
            catch (Throwable $alterError) {
                $check = $pdo->query("SHOW COLUMNS FROM admins LIKE " . $pdo->quote($name));
                if (!$check->fetch()) throw $alterError;
            }
        }
    }
    $index = $pdo->query("SHOW INDEX FROM admins WHERE Key_name = 'uq_admin_email'")->fetch();
    if (!$index) {
        try { $pdo->exec('ALTER TABLE admins ADD UNIQUE KEY uq_admin_email (email)'); }
        catch (Throwable $indexError) {
            $check = $pdo->query("SHOW INDEX FROM admins WHERE Key_name = 'uq_admin_email'");
            if (!$check->fetch()) throw $indexError;
        }
    }
    $pdo->exec("CREATE TABLE IF NOT EXISTS admin_password_resets (
        id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
        admin_id INT UNSIGNED NOT NULL,
        token_hash CHAR(64) NOT NULL UNIQUE,
        expires_at DATETIME NOT NULL,
        used_at DATETIME NULL,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        KEY idx_admin_reset_admin_created (admin_id, created_at),
        CONSTRAINT fk_admin_reset_admin FOREIGN KEY (admin_id) REFERENCES admins(id) ON DELETE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci");
}

function account_site_url(): string {
    global $config;
    $configured = trim((string)($config['site_url'] ?? ''));
    if ($configured !== '') return rtrim($configured, '/');
    $host = (string)($_SERVER['HTTP_HOST'] ?? '');
    if (!preg_match('/^[a-zA-Z0-9.-]+(?::[0-9]{1,5})?$/', $host)) {
        throw new RuntimeException('Atur site_url pada config.php untuk mengaktifkan email akun.');
    }
    $scheme = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
    $folder = rtrim(str_replace('\\', '/', dirname((string)($_SERVER['SCRIPT_NAME'] ?? '/'))), '/');
    return $scheme . '://' . $host . ($folder && $folder !== '.' ? $folder : '');
}

function send_account_email(string $to, string $subject, string $html): bool {
    global $config;
    $from = trim((string)($config['mail_from'] ?? ''));
    if (!filter_var($to, FILTER_VALIDATE_EMAIL) || !filter_var($from, FILTER_VALIDATE_EMAIL)) return false;
    $headers = [
        'MIME-Version: 1.0',
        'Content-type: text/html; charset=UTF-8',
        'From: Ruang Ajar <' . $from . '>',
        'X-Mailer: PHP/' . PHP_VERSION,
    ];
    return @mail($to, $subject, $html, implode("\r\n", $headers));
}
function require_csrf(array $data): void {
    $sent = (string)($data['csrf'] ?? '');
    $saved = (string)($_SESSION['csrf'] ?? '');
    if ($sent === '' || $saved === '' || !hash_equals($saved, $sent)) {
        json_response(['ok' => false, 'message' => 'Sesi keamanan tidak valid. Muat ulang halaman admin lalu coba lagi.'], 403);
    }
}
function clean_text(mixed $value, int $max = 5000): string {
    $text = trim((string)$value);
    $length = function_exists('mb_strlen') ? mb_strlen($text, 'UTF-8') : strlen($text);
    if ($length > $max) $text = function_exists('mb_substr') ? mb_substr($text, 0, $max, 'UTF-8') : substr($text, 0, $max);
    return $text;
}
function valid_url(string $url): bool {
    if ($url === '') return false;
    $parts = parse_url($url);
    return is_array($parts) && isset($parts['scheme'], $parts['host']) && in_array(strtolower($parts['scheme']), ['http', 'https'], true);
}
function get_public_payload(PDO $pdo): array {
    $catalog = $pdo->query('SELECT p.id AS program_id, p.grade, p.name AS program, s.id AS subject_id, s.name AS subject FROM programs p LEFT JOIN subjects s ON s.program_id = p.id ORDER BY FIELD(p.grade, "X", "XI", "XII"), p.name, s.name')->fetchAll();
    $materials = $pdo->query('SELECT m.id, m.subject_id, m.title, m.description, m.url FROM materials m WHERE m.is_published = 1 ORDER BY m.created_at ASC, m.id ASC')->fetchAll();
    $questions = $pdo->query('SELECT q.id, q.subject_id, q.material_id, q.question, q.options_json, q.answer_index, q.explanation FROM bank_questions q JOIN materials m ON m.id=q.material_id AND m.is_published=1 WHERE q.is_published = 1 ORDER BY q.created_at ASC, q.id ASC')->fetchAll();
    foreach ($questions as &$question) {
        $question['options'] = json_decode((string)$question['options_json'], true) ?: [];
        unset($question['options_json']);
        $question['answer_index'] = (int)$question['answer_index'];
    }
    unset($question);
    $portfolio = $pdo->query('SELECT id, project_type, title, grade, subject_name, url, created_at FROM portfolios WHERE status = "approved" ORDER BY created_at DESC')->fetchAll();
    return ['catalog' => $catalog, 'materials' => $materials, 'questions' => $questions, 'portfolio' => $portfolio];
}
function get_admin_payload(PDO $pdo): array {
    $public = get_public_payload($pdo);
    $programs = $pdo->query('SELECT id, grade, name FROM programs ORDER BY FIELD(grade, "X", "XI", "XII"), name')->fetchAll();
    $subjects = $pdo->query('SELECT s.id, s.program_id, s.name, p.grade, p.name AS program FROM subjects s JOIN programs p ON p.id=s.program_id ORDER BY FIELD(p.grade, "X", "XI", "XII"), p.name, s.name')->fetchAll();
    $materials = $pdo->query('SELECT * FROM materials ORDER BY created_at DESC')->fetchAll();
    $questions = $pdo->query('SELECT q.*, m.title AS material_title FROM bank_questions q LEFT JOIN materials m ON m.id=q.material_id ORDER BY q.created_at DESC')->fetchAll();
    foreach ($questions as &$question) {
        $question['options'] = json_decode((string)$question['options_json'], true) ?: [];
        unset($question['options_json']);
    }
    unset($question);
    $portfolio = $pdo->query('SELECT * FROM portfolios ORDER BY FIELD(status, "pending", "approved", "rejected"), created_at DESC')->fetchAll();
    $accountStmt = $pdo->prepare('SELECT id, username, email, email_verified_at, pending_email FROM admins WHERE id = ? LIMIT 1');
    $accountStmt->execute([(int)($_SESSION['admin_id'] ?? 0)]);
    $account = $accountStmt->fetch() ?: [];
    return ['catalog' => $public['catalog'], 'programs' => $programs, 'subjects' => $subjects, 'materials' => $materials, 'questions' => $questions, 'portfolio' => $portfolio, 'account' => $account];
}
