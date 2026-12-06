<?php
declare(strict_types=1);
require __DIR__ . '/bootstrap.php';
try { ensure_admin_account_schema($pdo); }
catch (Throwable $accountMigrationError) {
    error_log('Ruang Ajar admin-account migration error: ' . $accountMigrationError->getMessage());
    json_response(['ok' => false, 'message' => 'Struktur akun belum dapat disiapkan. Pastikan user database memiliki izin ALTER dan CREATE.'], 500);
}

// Pastikan struktur Bank Soal memiliki kolom relasi ke Materi.
// Soal lama tetap disimpan dengan material_id NULL sampai admin mengaitkannya.
try {
    $tableExists = $pdo->query("SHOW TABLES LIKE 'bank_questions'")->fetchColumn();
    if ($tableExists) {
        $materialColumn = $pdo->query("SHOW COLUMNS FROM bank_questions LIKE 'material_id'")->fetch();
        if (!$materialColumn) {
            try {
                $pdo->exec("ALTER TABLE bank_questions
                    ADD COLUMN material_id INT UNSIGNED NULL AFTER subject_id,
                    ADD KEY idx_question_material (material_id),
                    ADD CONSTRAINT fk_question_material FOREIGN KEY (material_id) REFERENCES materials(id) ON DELETE SET NULL");
            } catch (Throwable $alterError) {
                // If two first requests run together, accept the migration if the other request completed it.
                $columnAfterAlter = $pdo->query("SHOW COLUMNS FROM bank_questions LIKE 'material_id'")->fetch();
                if (!$columnAfterAlter) throw $alterError;
            }
        }
    }
} catch (Throwable $migrationError) {
    error_log('Ruang Ajar Bank Soal migration error: ' . $migrationError->getMessage());
    json_response(['ok' => false, 'message' => 'Relasi Materi pada Bank Soal belum dapat disiapkan. Pastikan user database memiliki izin ALTER, atau jalankan file migration-bank-soal-materi.sql melalui phpMyAdmin.'], 500);
}

if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $action = (string)($_GET['action'] ?? 'publicData');
    try {
        if ($action === 'publicData') json_response(['ok' => true, 'data' => get_public_payload($pdo)]);
        if ($action === 'adminData') {
            require_admin();
            if (empty($_SESSION['csrf'])) $_SESSION['csrf'] = bin2hex(random_bytes(32));
            json_response(['ok' => true, 'csrf' => $_SESSION['csrf'], 'data' => get_admin_payload($pdo)]);
        }
        json_response(['ok' => false, 'message' => 'Aksi tidak dikenal.'], 404);
    } catch (Throwable $error) {
        json_response(['ok' => false, 'message' => 'Tidak dapat mengambil data. Periksa database atau hubungi pengelola.'], 500);
    }
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') json_response(['ok' => false, 'message' => 'Metode tidak didukung.'], 405);
$data = request_data();
$action = (string)($data['action'] ?? '');

try {
    if ($action === 'login') {
        $lockedUntil = (int)($_SESSION['login_locked_until'] ?? 0);
        if ($lockedUntil > time()) json_response(['ok' => false, 'message' => 'Terlalu banyak percobaan login. Coba kembali beberapa menit lagi.'], 429);
        $username = clean_text($data['username'] ?? '', 80);
        $password = (string)($data['password'] ?? '');
        if ($username === '' || $password === '') json_response(['ok' => false, 'message' => 'Masukkan username dan kata sandi.'], 422);
        $stmt = $pdo->prepare('SELECT id, username, email, password_hash, session_version FROM admins WHERE username = ? OR (email = ? AND email_verified_at IS NOT NULL) LIMIT 1');
        $stmt->execute([$username, strtolower($username)]);
        $admin = $stmt->fetch();
        if (!$admin || !password_verify($password, (string)$admin['password_hash'])) {
            $_SESSION['login_attempts'] = (int)($_SESSION['login_attempts'] ?? 0) + 1;
            if ($_SESSION['login_attempts'] >= 5) {
                $_SESSION['login_locked_until'] = time() + 300;
                $_SESSION['login_attempts'] = 0;
            }
            usleep(350000);
            json_response(['ok' => false, 'message' => 'Username atau kata sandi tidak sesuai.'], 401);
        }
        unset($_SESSION['login_attempts'], $_SESSION['login_locked_until']);
        session_regenerate_id(true);
        $_SESSION['admin_id'] = (int)$admin['id'];
        $_SESSION['admin_username'] = (string)$admin['username'];
        $_SESSION['admin_session_version'] = (int)$admin['session_version'];
        $_SESSION['csrf'] = bin2hex(random_bytes(32));
        json_response(['ok' => true, 'message' => 'Berhasil masuk.', 'csrf' => $_SESSION['csrf'], 'username' => $admin['username']]);
    }

    if ($action === 'requestPasswordReset') {
        $email = strtolower(clean_text($data['email'] ?? '', 190));
        // Pesan selalu sama agar keberadaan alamat email tidak dapat ditebak.
        if (filter_var($email, FILTER_VALIDATE_EMAIL)) {
            $stmt = $pdo->prepare('SELECT id, email FROM admins WHERE email = ? AND email_verified_at IS NOT NULL LIMIT 1');
            $stmt->execute([$email]);
            $admin = $stmt->fetch();
            if ($admin) {
                $recent = $pdo->prepare('SELECT created_at FROM admin_password_resets WHERE admin_id = ? AND created_at >= (NOW() - INTERVAL 60 SECOND) ORDER BY id DESC LIMIT 1');
                $recent->execute([(int)$admin['id']]);
                if (!$recent->fetch()) {
                    $token = bin2hex(random_bytes(32));
                    $tokenHash = hash('sha256', $token);
                    $pdo->prepare('DELETE FROM admin_password_resets WHERE admin_id = ?')->execute([(int)$admin['id']]);
                    $insert = $pdo->prepare('INSERT INTO admin_password_resets (admin_id, token_hash, expires_at) VALUES (?, ?, DATE_ADD(NOW(), INTERVAL 30 MINUTE))');
                    $insert->execute([(int)$admin['id'], $tokenHash]);
                    try {
                        $link = account_site_url() . '/reset-password.php?token=' . rawurlencode($token);
                        $body = '<p>Anda meminta pengaturan ulang password akun pengelola Ruang Ajar.</p><p><a href="' . htmlspecialchars($link, ENT_QUOTES, 'UTF-8') . '">Atur ulang password</a></p><p>Tautan berlaku selama 30 menit dan hanya dapat digunakan satu kali. Jika Anda tidak meminta pengaturan ulang, abaikan email ini.</p>';
                        if (!send_account_email($email, 'Pemulihan akun Ruang Ajar', $body)) {
                            error_log('Ruang Ajar password reset email could not be sent. Check PHP mail configuration.');
                        }
                    } catch (Throwable $mailError) {
                        error_log('Ruang Ajar password reset email error: ' . $mailError->getMessage());
                    }
                }
            }
        }
        json_response(['ok' => true, 'message' => 'Jika email terdaftar dan sudah diverifikasi, tautan pemulihan akan dikirim. Periksa kotak masuk dan folder spam.']);
    }

    // Pengunjung umum boleh mengirim tautan karya tanpa login admin.
    // Pemeriksaan admin + CSRF di bawah ini hanya berlaku untuk aksi pengelolaan.
    if ($action === 'submitPortfolio') {
        $lastSubmit = (int)($_SESSION['last_portfolio_submit'] ?? 0);
        if ($lastSubmit > 0 && time() - $lastSubmit < 12) json_response(['ok' => false, 'message' => 'Tunggu sebentar sebelum mengirim karya berikutnya.'], 429);
        $projectType = clean_text($data['project_type'] ?? '', 80);
        $title = clean_text($data['title'] ?? '', 220);
        $grade = strtoupper(clean_text($data['grade'] ?? '', 2));
        $subject = clean_text($data['subject_name'] ?? '', 180);
        $url = clean_text($data['url'] ?? '', 2048);
        $allowedProjects = ['Proyek 2 - LK Digital', 'Proyek 3 - Presentasi', 'Proyek 4 - Video Pembelajaran'];
        if (!in_array($projectType, $allowedProjects, true) || $title === '' || !in_array($grade, ['X', 'XI', 'XII'], true) || $subject === '' || !valid_url($url)) {
            json_response(['ok' => false, 'message' => 'Periksa kembali semua isian dan pastikan tautan menggunakan HTTP/HTTPS.'], 422);
        }
        $stmt = $pdo->prepare('INSERT INTO portfolios (project_type, title, grade, subject_name, url, status) VALUES (?, ?, ?, ?, ?, "pending")');
        $stmt->execute([$projectType, $title, $grade, $subject, $url]);
        $_SESSION['last_portfolio_submit'] = time();
        json_response(['ok' => true, 'message' => 'Karya terkirim dan menunggu verifikasi pengelola.']);
    }

    require_admin();
    require_csrf($data);

    if ($action === 'logout') {
        $_SESSION = [];
        if (ini_get('session.use_cookies')) {
            $params = session_get_cookie_params();
            setcookie(session_name(), '', time() - 42000, $params['path'], '', (bool)$params['secure'], (bool)$params['httponly']);
        }
        session_destroy();
        json_response(['ok' => true, 'message' => 'Anda telah keluar.']);
    }

    if ($action === 'changeAdminIdentity') {
        $username = clean_text($data['username'] ?? '', 80);
        $email = strtolower(clean_text($data['email'] ?? '', 190));
        $currentPassword = (string)($data['current_password'] ?? '');
        if (strlen($username) < 4 || strlen($username) > 80) json_response(['ok' => false, 'message' => 'Username harus terdiri dari 4–80 karakter.'], 422);
        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) json_response(['ok' => false, 'message' => 'Masukkan alamat email yang valid.'], 422);
        $stmt = $pdo->prepare('SELECT id, username, email, password_hash FROM admins WHERE id = ? LIMIT 1');
        $stmt->execute([(int)$_SESSION['admin_id']]);
        $admin = $stmt->fetch();
        if (!$admin || !password_verify($currentPassword, (string)$admin['password_hash'])) json_response(['ok' => false, 'message' => 'Password saat ini tidak sesuai.'], 403);
        $dupe = $pdo->prepare('SELECT COUNT(*) FROM admins WHERE id <> ? AND username = ?');
        $dupe->execute([(int)$admin['id'], $username]);
        if ((int)$dupe->fetchColumn() > 0) json_response(['ok' => false, 'message' => 'Username sudah digunakan.'], 409);
        $emailChanged = strtolower((string)($admin['email'] ?? '')) !== $email;
        $needsVerification = $emailChanged || empty($admin['email_verified_at']);
        if ($needsVerification) {
            $dupeEmail = $pdo->prepare('SELECT COUNT(*) FROM admins WHERE id <> ? AND (email = ? OR pending_email = ?)');
            $dupeEmail->execute([(int)$admin['id'], $email, $email]);
            if ((int)$dupeEmail->fetchColumn() > 0) json_response(['ok' => false, 'message' => 'Email tersebut sudah digunakan akun pengelola lain.'], 409);
        }
        $pdo->prepare('UPDATE admins SET username = ? WHERE id = ?')->execute([$username, (int)$admin['id']]);
        $_SESSION['admin_username'] = $username;
        if ($needsVerification) {
            $token = bin2hex(random_bytes(32));
            $tokenHash = hash('sha256', $token);
            $pdo->prepare('UPDATE admins SET pending_email = ?, email_verify_token_hash = ?, email_verify_expires_at = DATE_ADD(NOW(), INTERVAL 24 HOUR) WHERE id = ?')->execute([$email, $tokenHash, (int)$admin['id']]);
            try {
                $link = account_site_url() . '/verify-email.php?token=' . rawurlencode($token);
                $body = '<p>Anda meminta menggunakan alamat email ini untuk akun pengelola Ruang Ajar.</p><p><a href="' . htmlspecialchars($link, ENT_QUOTES, 'UTF-8') . '">Verifikasi alamat email</a></p><p>Tautan berlaku selama 24 jam. Email akun lama tetap digunakan sampai alamat baru berhasil diverifikasi.</p>';
                if (!send_account_email($email, 'Verifikasi email Ruang Ajar', $body)) {
                    $pdo->prepare('UPDATE admins SET pending_email = NULL, email_verify_token_hash = NULL, email_verify_expires_at = NULL WHERE id = ?')->execute([(int)$admin['id']]);
                    json_response(['ok' => true, 'message' => 'Username berhasil diperbarui, tetapi email verifikasi gagal dikirim. Periksa konfigurasi email hosting lalu coba lagi.']);
                }
            } catch (Throwable $mailError) {
                $pdo->prepare('UPDATE admins SET pending_email = NULL, email_verify_token_hash = NULL, email_verify_expires_at = NULL WHERE id = ?')->execute([(int)$admin['id']]);
                error_log('Ruang Ajar email verification error: ' . $mailError->getMessage());
                json_response(['ok' => true, 'message' => 'Username berhasil diperbarui, tetapi email verifikasi gagal dibuat. Periksa site_url dan mail_from di config.php.']);
            }
            json_response(['ok' => true, 'message' => 'Username diperbarui. Tautan verifikasi telah dikirim ke email baru; email akan berubah setelah dikonfirmasi.']);
        }
        json_response(['ok' => true, 'message' => 'Username berhasil diperbarui.']);
    }

    if ($action === 'changeAdminPassword') {
        $currentPassword = (string)($data['current_password'] ?? '');
        $newPassword = (string)($data['new_password'] ?? '');
        $confirmPassword = (string)($data['confirm_password'] ?? '');
        if (strlen($newPassword) < 12) json_response(['ok' => false, 'message' => 'Password baru minimal 12 karakter.'], 422);
        if (!hash_equals($newPassword, $confirmPassword)) json_response(['ok' => false, 'message' => 'Konfirmasi password baru tidak sama.'], 422);
        $stmt = $pdo->prepare('SELECT password_hash FROM admins WHERE id = ? LIMIT 1');
        $stmt->execute([(int)$_SESSION['admin_id']]);
        $hash = $stmt->fetchColumn();
        if (!$hash || !password_verify($currentPassword, (string)$hash)) json_response(['ok' => false, 'message' => 'Password saat ini tidak sesuai.'], 403);
        $pdo->prepare('UPDATE admins SET password_hash = ?, session_version = session_version + 1 WHERE id = ?')->execute([password_hash($newPassword, PASSWORD_DEFAULT), (int)$_SESSION['admin_id']]);
        $versionStmt = $pdo->prepare('SELECT session_version FROM admins WHERE id = ?');
        $versionStmt->execute([(int)$_SESSION['admin_id']]);
        session_regenerate_id(true);
        $_SESSION['admin_session_version'] = (int)$versionStmt->fetchColumn();
        $_SESSION['csrf'] = bin2hex(random_bytes(32));
        json_response(['ok' => true, 'message' => 'Password berhasil diperbarui. Sesi login di perangkat lain telah diakhiri.', 'csrf' => $_SESSION['csrf']]);
    }

    if ($action === 'saveProgram') {
        $id = (int)($data['id'] ?? 0);
        $grade = strtoupper(clean_text($data['grade'] ?? '', 2));
        $name = clean_text($data['name'] ?? '', 180);
        if (!in_array($grade, ['X', 'XI', 'XII'], true) || $name === '') json_response(['ok' => false, 'message' => 'Kelas dan nama program wajib diisi.'], 422);
        if ($id > 0) {
            $stmt = $pdo->prepare('UPDATE programs SET grade=?, name=? WHERE id=?');
            $stmt->execute([$grade, $name, $id]);
        } else {
            $stmt = $pdo->prepare('INSERT INTO programs (grade, name) VALUES (?, ?)');
            $stmt->execute([$grade, $name]);
        }
        json_response(['ok' => true, 'message' => 'Program/konsentrasi disimpan.']);
    }

    if ($action === 'saveSubject') {
        $id = (int)($data['id'] ?? 0);
        $programId = (int)($data['program_id'] ?? 0);
        $name = clean_text($data['name'] ?? '', 180);
        if ($programId < 1 || $name === '') json_response(['ok' => false, 'message' => 'Program dan nama mata pelajaran wajib diisi.'], 422);
        if ($id > 0) {
            $stmt = $pdo->prepare('UPDATE subjects SET program_id=?, name=? WHERE id=?');
            $stmt->execute([$programId, $name, $id]);
        } else {
            $stmt = $pdo->prepare('INSERT INTO subjects (program_id, name) VALUES (?, ?)');
            $stmt->execute([$programId, $name]);
        }
        json_response(['ok' => true, 'message' => 'Mata pelajaran disimpan.']);
    }

    if ($action === 'deleteSubject') {
        $stmt = $pdo->prepare('DELETE FROM subjects WHERE id=?');
        $stmt->execute([(int)($data['id'] ?? 0)]);
        json_response(['ok' => true, 'message' => 'Mata pelajaran dan bahan terkait dihapus.']);
    }

    if ($action === 'saveMaterial') {
        $id = (int)($data['id'] ?? 0);
        $subjectId = (int)($data['subject_id'] ?? 0);
        $title = clean_text($data['title'] ?? '', 220);
        $description = clean_text($data['description'] ?? '', 12000);
        $url = clean_text($data['url'] ?? '', 2048);
        $published = !empty($data['is_published']) ? 1 : 0;
        if ($subjectId < 1 || $title === '' || ($url !== '' && !valid_url($url))) json_response(['ok' => false, 'message' => 'Mata pelajaran dan judul wajib diisi. Tautan harus berupa alamat HTTP/HTTPS.'], 422);
        if ($id > 0) {
            $stmt = $pdo->prepare('UPDATE materials SET subject_id=?, title=?, description=?, url=?, is_published=? WHERE id=?');
            $stmt->execute([$subjectId, $title, $description, $url ?: null, $published, $id]);
        } else {
            $stmt = $pdo->prepare('INSERT INTO materials (subject_id, title, description, url, is_published) VALUES (?, ?, ?, ?, ?)');
            $stmt->execute([$subjectId, $title, $description, $url ?: null, $published]);
        }
        json_response(['ok' => true, 'message' => 'Materi berhasil disimpan.']);
    }

    if ($action === 'deleteMaterial') {
        $stmt = $pdo->prepare('DELETE FROM materials WHERE id=?');
        $stmt->execute([(int)($data['id'] ?? 0)]);
        json_response(['ok' => true, 'message' => 'Materi dihapus.']);
    }

    if ($action === 'saveQuestion') {
        $id = (int)($data['id'] ?? 0);
        $subjectId = (int)($data['subject_id'] ?? 0);
        $materialId = (int)($data['material_id'] ?? 0);
        $question = clean_text($data['question'] ?? '', 5000);
        $options = $data['options'] ?? [];
        $answerIndex = (int)($data['answer_index'] ?? 0);
        $explanation = clean_text($data['explanation'] ?? '', 5000);
        $published = !empty($data['is_published']) ? 1 : 0;
        if (!is_array($options)) $options = [];
        $options = array_values(array_filter(array_map(fn($v) => clean_text($v, 700), $options), fn($v) => $v !== ''));
        if ($subjectId < 1 || $materialId < 1 || $question === '' || count($options) < 2 || count($options) > 6 || $answerIndex < 0 || $answerIndex >= count($options)) {
            json_response(['ok' => false, 'message' => 'Pilih materi terkait, isi pertanyaan, dan lengkapi 2–6 pilihan jawaban serta kunci yang valid.'], 422);
        }
        $materialCheck = $pdo->prepare('SELECT COUNT(*) FROM materials WHERE id=? AND subject_id=?');
        $materialCheck->execute([$materialId, $subjectId]);
        if ((int)$materialCheck->fetchColumn() !== 1) {
            json_response(['ok' => false, 'message' => 'Materi yang dipilih tidak terhubung dengan mata pelajaran aktif.'], 422);
        }
        $encoded = json_encode($options, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
        if ($id > 0) {
            $stmt = $pdo->prepare('UPDATE bank_questions SET subject_id=?, material_id=?, question=?, options_json=?, answer_index=?, explanation=?, is_published=? WHERE id=?');
            $stmt->execute([$subjectId, $materialId, $question, $encoded, $answerIndex, $explanation, $published, $id]);
        } else {
            $stmt = $pdo->prepare('INSERT INTO bank_questions (subject_id, material_id, question, options_json, answer_index, explanation, is_published) VALUES (?, ?, ?, ?, ?, ?, ?)');
            $stmt->execute([$subjectId, $materialId, $question, $encoded, $answerIndex, $explanation, $published]);
        }
        json_response(['ok' => true, 'message' => 'Contoh Bank Soal berhasil disimpan.']);
    }

    if ($action === 'deleteQuestion') {
        $stmt = $pdo->prepare('DELETE FROM bank_questions WHERE id=?');
        $stmt->execute([(int)($data['id'] ?? 0)]);
        json_response(['ok' => true, 'message' => 'Contoh soal dihapus.']);
    }

    if ($action === 'portfolioStatus') {
        $id = (int)($data['id'] ?? 0);
        $status = (string)($data['status'] ?? '');
        if (!in_array($status, ['pending', 'approved', 'rejected'], true)) json_response(['ok' => false, 'message' => 'Status tidak valid.'], 422);
        $stmt = $pdo->prepare('UPDATE portfolios SET status=? WHERE id=?');
        $stmt->execute([$status, $id]);
        json_response(['ok' => true, 'message' => 'Status karya diperbarui.']);
    }

    if ($action === 'deletePortfolio') {
        $stmt = $pdo->prepare('DELETE FROM portfolios WHERE id=?');
        $stmt->execute([(int)($data['id'] ?? 0)]);
        json_response(['ok' => true, 'message' => 'Kiriman karya dihapus.']);
    }

    json_response(['ok' => false, 'message' => 'Aksi tidak dikenal.'], 404);
} catch (PDOException $error) {
    $message = $error->getCode() === '23000' ? 'Data sudah ada atau masih terhubung dengan data lain.' : 'Terjadi masalah saat menyimpan data. Periksa isian dan database.';
    json_response(['ok' => false, 'message' => $message], 400);
} catch (Throwable $error) {
    json_response(['ok' => false, 'message' => 'Terjadi kesalahan pada server.'], 500);
}
