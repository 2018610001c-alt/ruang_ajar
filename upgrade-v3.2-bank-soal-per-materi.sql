-- Jalankan hanya jika instalasi lama v3.1 tidak berhasil memperbarui struktur
-- secara otomatis saat api.php pertama kali dibuka.
-- Jangan jalankan jika kolom material_id sudah tersedia.

ALTER TABLE bank_questions
  ADD COLUMN material_id INT UNSIGNED NULL AFTER subject_id,
  ADD KEY idx_question_material (material_id),
  ADD CONSTRAINT fk_question_material
    FOREIGN KEY (material_id) REFERENCES materials(id) ON DELETE SET NULL;

-- Soal lama tetap tersimpan, tetapi material_id masih NULL.
-- Edit setiap soal lama di Panel Pengelola, lalu pilih Materi terkait.
