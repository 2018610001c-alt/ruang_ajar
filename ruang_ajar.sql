-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 06, 2026 at 06:35 AM
-- Server version: 10.11.19-MariaDB
-- PHP Version: 8.3.37

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `ruang_ajar`
--

-- --------------------------------------------------------

--
-- Table structure for table `admins`
--

CREATE TABLE `admins` (
  `id` int(10) UNSIGNED NOT NULL,
  `username` varchar(80) NOT NULL,
  `email` varchar(190) DEFAULT NULL,
  `email_verified_at` datetime DEFAULT NULL,
  `pending_email` varchar(190) DEFAULT NULL,
  `email_verify_token_hash` char(64) DEFAULT NULL,
  `email_verify_expires_at` datetime DEFAULT NULL,
  `password_hash` varchar(255) NOT NULL,
  `session_version` int(10) UNSIGNED NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `admins`
--

INSERT INTO `admins` (`id`, `username`, `email`, `email_verified_at`, `pending_email`, `email_verify_token_hash`, `email_verify_expires_at`, `password_hash`, `session_version`, `created_at`) VALUES
(1, 'admin', NULL, NULL, NULL, NULL, NULL, '$2y$10$S/DH8raIqfk.0BE0E5snyebC9abs1PaVgVoCx24WqdzvzHQhk5pH.', 1, '2026-12-01 21:00:36');

-- --------------------------------------------------------

--
-- Table structure for table `admin_password_resets`
--

CREATE TABLE `admin_password_resets` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `admin_id` int(10) UNSIGNED NOT NULL,
  `token_hash` char(64) NOT NULL,
  `expires_at` datetime NOT NULL,
  `used_at` datetime DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `bank_questions`
--

CREATE TABLE `bank_questions` (
  `id` int(10) UNSIGNED NOT NULL,
  `subject_id` int(10) UNSIGNED NOT NULL,
  `material_id` int(10) UNSIGNED DEFAULT NULL,
  `question` text NOT NULL,
  `options_json` text NOT NULL,
  `answer_index` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `explanation` text DEFAULT NULL,
  `is_published` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `bank_questions`
--

INSERT INTO `bank_questions` (`id`, `subject_id`, `material_id`, `question`, `options_json`, `answer_index`, `explanation`, `is_published`, `created_at`, `updated_at`) VALUES
(2, 1, 3, 'Tujuan utama teks laporan hasil observasi adalah ....', '[\"Menghibur pembaca melalui cerita.\",\"B. Menyampaikan informasi berdasarkan fakta pengamatan.\",\"Mempengaruhi pembaca untuk membeli produk.\",\"D. Menceritakan pengalaman pribadi penulis.\"]', 1, 'LHO menyajikan hasil pengamatan faktual.', 1, '2026-12-01 23:09:20', '2026-12-01 23:11:48'),
(3, 1, 3, '2. Bagian teks LHO yang berisi pengenalan objek disebut ....', '[\"Pernyataan umum.\",\"Deskripsi bagian.\",\"Deskripsi manfaat.\",\"Penegasan ulang.\"]', 0, 'Pernyataan umum memperkenalkan objek.', 1, '2026-12-01 23:13:19', '2026-12-01 23:13:19');

-- --------------------------------------------------------

--
-- Table structure for table `materials`
--

CREATE TABLE `materials` (
  `id` int(10) UNSIGNED NOT NULL,
  `subject_id` int(10) UNSIGNED NOT NULL,
  `title` varchar(220) NOT NULL,
  `description` text NOT NULL,
  `url` varchar(2048) DEFAULT NULL,
  `is_published` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `materials`
--

INSERT INTO `materials` (`id`, `subject_id`, `title`, `description`, `url`, `is_published`, `created_at`, `updated_at`) VALUES
(3, 1, 'Teks Laporan Hasil Observasi', '1. Pengertian\n\nTeks Laporan Hasil Observasi (LHO) adalah teks yang menyampaikan informasi berdasarkan hasil pengamatan terhadap suatu objek, keadaan, atau fenomena secara sistematis dan objektif.\n\nTeks ini bertujuan memberikan informasi berdasarkan fakta, bukan pendapat pribadi penulis.\n\n2. Tujuan teks LHO\n- Menyampaikan informasi berdasarkan pengamatan.\n- Menjelaskan karakteristik suatu objek.\n- Mendokumentasikan hasil pengamatan.\n- Menyajikan informasi yang dapat digunakan sebagai bahan pertimbangan.\n3. Struktur teks LHO\nStruktur	Penjelasan\nPernyataan umum	Mengenalkan objek yang diamati.\nDeskripsi bagian	Menguraikan ciri atau bagian objek.\nDeskripsi manfaat	Menjelaskan fungsi atau manfaat objek.\n\n4. Kaidah kebahasaan\n- Menggunakan kata benda umum dan istilah teknis.\n- Menggunakan kalimat definisi.\n- Menggunakan kalimat deskriptif.\n- Mengutamakan fakta dan bahasa objektif.\n- Menggunakan kata kerja yang menjelaskan fungsi atau proses.\n5. Contoh teks\n\nPengelolaan Arsip Bukti Transaksi\n\nArsip bukti transaksi merupakan kumpulan dokumen yang digunakan untuk mencatat dan membuktikan terjadinya kegiatan keuangan. Dokumen tersebut menjadi bagian penting dalam proses administrasi dan pencatatan akuntansi.\n\nBukti transaksi dapat berupa nota pembelian, kuitansi, faktur, dan bukti penerimaan atau pengeluaran kas. Setiap dokumen memiliki informasi yang berbeda, seperti tanggal transaksi, pihak yang terlibat, jenis transaksi, dan nominal pembayaran.\n\nPengarsipan dokumen dapat dilakukan secara manual maupun digital. Pengarsipan manual menggunakan map atau lemari penyimpanan, sedangkan pengarsipan digital memanfaatkan komputer dan sistem penyimpanan elektronik.\n\nArsip yang disusun secara sistematis memudahkan petugas menemukan dokumen, memeriksa transaksi, dan menyusun laporan keuangan. Oleh karena itu, pengelolaan arsip harus dilakukan secara teliti dan teratur.\n\n6. Kesimpulan materi\n\nTeks LHO menyampaikan informasi objektif berdasarkan pengamatan. Dalam bidang AKL, kemampuan menulis laporan observasi berguna untuk mendokumentasikan proses administrasi, pengarsipan, dan pengelolaan dokumen transaksi.', NULL, 1, '2026-12-01 23:05:33', '2026-12-01 23:05:33'),
(4, 1, 'Teks Eksposisi Kompleks', '1. Pengertian\n\nTeks eksposisi kompleks merupakan teks yang menyampaikan gagasan atau pendapat mengenai suatu persoalan dengan disertai alasan, penjelasan, dan bukti pendukung.\n\nTujuan utamanya adalah memberikan pemahaman kepada pembaca mengenai suatu permasalahan melalui penyajian argumen yang logis.\n\n2. Tujuan teks eksposisi\n- Menjelaskan suatu permasalahan.\n- Menyampaikan pendapat berdasarkan alasan.\n- Memberikan informasi dan pengetahuan.\n- Mengajak pembaca mempertimbangkan suatu gagasan.\n3. Struktur teks eksposisi\nStruktur	Penjelasan\nTesis	Pernyataan pendapat atau gagasan utama.\nArgumentasi	Alasan, fakta, dan penjelasan pendukung.\nPenegasan ulang	Penegasan kembali pendapat penulis.\n\n4. Kaidah kebahasaan\n- Menggunakan kata-kata argumentatif.\n- Menggunakan konjungsi sebab-akibat.\n- Menggunakan istilah sesuai topik.\n- Memuat fakta dan pendapat.\n- Menggunakan kalimat yang logis dan sistematis.\n5. Contoh teks\n\nPentingnya Digitalisasi dalam Pengelolaan Keuangan\n\nDigitalisasi dalam pengelolaan keuangan merupakan langkah penting untuk meningkatkan efektivitas pekerjaan administrasi. Penggunaan teknologi dapat membantu proses pencatatan, penyimpanan, dan pencarian data transaksi.\n\nMelalui sistem pencatatan digital, petugas dapat mengelompokkan transaksi berdasarkan tanggal, jenis transaksi, dan kategori akun. Proses tersebut dapat membantu mengurangi kesalahan penyalinan serta mempercepat pencarian informasi ketika diperlukan.\n\nMeskipun demikian, penggunaan sistem digital tetap membutuhkan ketelitian. Petugas harus memastikan bahwa data yang dimasukkan sesuai dengan bukti transaksi. Selain itu, pencadangan data perlu dilakukan untuk mengurangi risiko kehilangan informasi.\n\nDengan demikian, digitalisasi dapat mendukung pengelolaan keuangan yang lebih efektif apabila disertai keterampilan pengguna, pemeriksaan data, dan pengelolaan dokumen yang baik.\n\n6. Kesimpulan materi\n\nTeks eksposisi menyampaikan pendapat melalui argumen yang logis. Kemampuan ini berguna bagi peserta didik AKL ketika menjelaskan pentingnya ketelitian, teknologi, dan sistem administrasi keuangan.', NULL, 1, '2026-12-01 23:06:31', '2026-12-01 23:06:31'),
(5, 1, 'Teks Negosiasi', '1. Pengertian\n\nTeks negosiasi adalah teks yang menggambarkan proses komunikasi antara dua pihak atau lebih untuk mencapai kesepakatan yang dapat diterima bersama.\n\nNegosiasi dilakukan ketika pihak-pihak yang terlibat memiliki kepentingan atau kebutuhan yang perlu diselaraskan.\n\n2. Tujuan negosiasi\n- Mencapai kesepakatan.\n- Menyelesaikan perbedaan kepentingan.\n- Menemukan solusi yang saling menguntungkan.\n- Membangun hubungan komunikasi yang baik.\n3. Struktur teks negosiasi\nStruktur	Penjelasan\nOrientasi	Pembukaan dan pengenalan situasi.\nPengajuan	Penyampaian kebutuhan atau permintaan.\nPenawaran	Proses memberikan alternatif atau tawaran.\nPersetujuan	Kesepakatan dari pihak yang terlibat.\nPenutup	Mengakhiri proses negosiasi.\n\n4. Kaidah kebahasaan\n- Menggunakan bahasa yang santun.\n- Menggunakan kalimat persuasif.\n- Menggunakan kalimat tanya.\n- Menggunakan ungkapan penawaran.\n- Menggunakan kata persetujuan atau penolakan secara sopan.\n5. Contoh teks dialog\n\nNegosiasi Pembelian Perlengkapan Administrasi\n\nNadia: Selamat pagi, Bu. Kami ingin membeli 20 map arsip untuk kebutuhan praktik administrasi. Apakah ada harga khusus?\n\nPenjual: Selamat pagi. Harga satu map adalah Rp8.000. Jadi, untuk 20 map totalnya Rp160.000.\n\nNadia: Anggaran yang kami miliki sebesar Rp140.000. Apakah ada pilihan produk dengan harga yang lebih ekonomis?\n\nPenjual: Ada map dengan bahan standar. Harganya bisa menjadi Rp145.000 untuk 20 buah.\n\nNadia: Bagaimana jika pembayarannya dilakukan hari ini, apakah bisa menjadi Rp140.000?\n\nPenjual: Baik, saya setuju dengan harga tersebut untuk map berbahan standar.\n\nNadia: Terima kasih, Bu. Kami akan memastikan jumlah barang dan kesesuaiannya ketika diterima.\n\n6. Kesimpulan materi\n\nNegosiasi mengutamakan komunikasi yang santun, penyampaian kepentingan, serta pencarian kesepakatan. Keterampilan ini dapat diterapkan dalam kegiatan pembelian, pelayanan pelanggan, dan komunikasi bisnis.', NULL, 1, '2026-12-01 23:07:00', '2026-12-01 23:07:00'),
(6, 1, 'Teks Anekdot', '1. Pengertian\n\nTeks anekdot adalah cerita singkat yang mengandung humor dan biasanya menyampaikan kritik atau pesan terhadap suatu keadaan sosial.\n\nHumor dalam teks anekdot tidak hanya bertujuan menghibur, tetapi juga mengajak pembaca memahami suatu permasalahan melalui sudut pandang yang menarik.\n\n2. Tujuan teks anekdot\n- Menghibur pembaca.\n- Menyampaikan kritik sosial.\n- Menumbuhkan kesadaran terhadap suatu persoalan.\n- Menyampaikan pesan moral melalui cerita singkat.\n3. Struktur teks anekdot\nStruktur	Penjelasan\nAbstraksi	Gambaran awal cerita.\nOrientasi	Pengenalan tokoh dan situasi.\nKrisis	Munculnya peristiwa yang tidak biasa.\nReaksi	Tanggapan terhadap permasalahan.\nKoda	Penutup atau pesan cerita.\n\n4. Kaidah kebahasaan\n- Menggunakan kalimat yang mengandung humor.\n- Menggunakan dialog.\n- Menggunakan konjungsi waktu.\n- Menggunakan kalimat langsung.\n- Mengandung sindiran atau kritik.\n5. Contoh teks\n\nLaporan yang Belum Selesai\n\nSuatu pagi, Rani mengumpulkan laporan keuangan latihan kepada gurunya.\n\nGuru memeriksa laporan tersebut dan menemukan kolom total yang masih kosong.\n\n\"Rani, mengapa bagian totalnya belum kamu isi?\" tanya guru.\n\nRani menjawab, \"Saya masih menunggu angka-angkanya berdiskusi, Bu.\"\n\nGuru tersenyum dan berkata, \"Angka tidak bisa berdiskusi sendiri. Kamu yang harus menghitungnya.\"\n\nRani pun segera membuka kalkulator dan menyelesaikan pekerjaannya.\n\nCerita tersebut menyindir kebiasaan menunda pekerjaan dan kurangnya tanggung jawab dalam menyelesaikan tugas.\n\n6. Kesimpulan materi\n\nTeks anekdot menyampaikan kritik atau pesan melalui cerita yang menghibur. Dalam lingkungan AKL, cerita dapat mengambil tema ketelitian, kedisiplinan, tanggung jawab, dan kejujuran.', NULL, 1, '2026-12-01 23:07:13', '2026-12-01 23:07:13'),
(7, 1, 'Cerita Pendek (Cerpen)', '1. Pengertian\n\nCerita pendek atau cerpen merupakan karya sastra berbentuk prosa yang menceritakan suatu peristiwa dengan jumlah tokoh dan konflik yang relatif terbatas.\n\nCerpen biasanya berfokus pada satu permasalahan utama dan menyampaikan pesan melalui pengalaman tokoh.\n\n2. Unsur intrinsik cerpen\nUnsur	Penjelasan\nTema	Gagasan utama cerita.\nTokoh	Pelaku dalam cerita.\nPenokohan	Karakter atau sifat tokoh.\nAlur	Rangkaian peristiwa.\nLatar	Tempat, waktu, dan suasana.\nSudut pandang	Posisi pencerita dalam cerita.\nAmanat	Pesan yang ingin disampaikan.\n\n3. Struktur cerpen\n- Orientasi: pengenalan tokoh dan situasi.\n- Komplikasi: munculnya konflik.\n- Resolusi: penyelesaian konflik.\n4. Kaidah kebahasaan\n- Menggunakan kata kerja tindakan.\n- Menggunakan dialog antartokoh.\n- Menggunakan kata-kata yang menggambarkan suasana.\n- Menggunakan konjungsi temporal.\n- Menggunakan bahasa yang bersifat naratif dan deskriptif.\n5. Contoh cerpen\n\nNota Kecil di Atas Meja\n\nPagi itu, Dimas memasuki ruang praktik akuntansi dengan membawa buku catatannya. Ia sedang menyelesaikan tugas pengelompokan bukti transaksi bersama teman-temannya.\n\nKetika merapikan meja, Dimas menemukan dua lembar nota yang bukan miliknya. Ia memperhatikan tanggal dan nama toko yang tercantum pada dokumen tersebut.\n\n\"Sepertinya nota ini milik kelompok lain,\" katanya kepada teman sebangkunya.\n\nTemannya menjawab, \"Mungkin kita simpan saja. Nanti kalau ada yang mencari, baru kita berikan.\"\n\nNamun, Dimas memilih menyerahkan nota tersebut kepada guru. Tidak lama kemudian, kelompok lain datang mencari dokumen yang hilang.\n\n\"Terima kasih, Dimas. Kami hampir kesulitan menyelesaikan laporan tanpa nota itu,\" ujar salah satu temannya.\n\nDimas merasa senang karena dapat membantu. Ia menyadari bahwa ketelitian dan kejujuran merupakan bagian penting dalam pekerjaan administrasi.\n\n6. Kesimpulan materi\n\nCerpen mengandung unsur cerita dan pesan yang dapat dipahami melalui tindakan tokoh. Dalam konteks AKL, nilai kejujuran, tanggung jawab, dan ketelitian dapat menjadi tema cerita.', NULL, 1, '2026-12-01 23:07:27', '2026-12-01 23:07:27'),
(8, 1, 'Teks Hikayat', '1. Pengertian\n\nHikayat adalah karya sastra lama berbentuk prosa yang umumnya menceritakan kehidupan kerajaan, kepahlawanan, kesaktian, dan berbagai peristiwa luar biasa.\n\nHikayat berkembang dalam tradisi sastra Melayu dan sering mengandung nilai moral serta nasihat kehidupan.\n\n2. Ciri-ciri hikayat\n- Menggunakan bahasa Melayu klasik.\n- Sering berlatar kerajaan atau kehidupan bangsawan.\n- Mengandung peristiwa ajaib atau kesaktian.\n- Tokoh sering digambarkan memiliki sifat luar biasa.\n- Mengandung nilai moral dan budaya.\n- Pengarangnya sering tidak diketahui.\n3. Struktur hikayat\n- Pembukaan: pengenalan kerajaan, tokoh, atau keadaan.\n- Rangkaian peristiwa: masalah dan kejadian yang dialami tokoh.\n- Penyelesaian: akhir permasalahan dan pesan cerita.\n4. Kaidah kebahasaan\n\nBeberapa kata yang sering ditemukan dalam hikayat:\nKata	Makna\nAlkisah	Konon atau diceritakan.\nSyahdan	Selanjutnya atau kemudian.\nHatta	Maka atau lalu.\nBaginda	Raja.\nPatik	Sebutan hormat seorang hamba kepada raja.\n\n5. Contoh hikayat\n\nHikayat Juru Tulis yang Jujur\n\nAlkisah, pada zaman dahulu, berdirilah sebuah kerajaan bernama Negeri Purnama. Rajanya dikenal bijaksana dan sangat memperhatikan kesejahteraan rakyatnya.\n\nPada suatu hari, Baginda memerintahkan seorang juru tulis bernama Jaya untuk mencatat hasil panen seluruh rakyat. Ketika menyelesaikan tugasnya, Jaya menemukan perbedaan jumlah hasil panen antara catatan awal dan laporan yang diberikan kepadanya.\n\nSeorang pejabat kerajaan meminta Jaya mengubah catatan agar jumlahnya tampak lebih banyak. Namun, Jaya menolak karena tidak ingin menyampaikan informasi yang tidak sesuai kenyataan.\n\nHatta, Baginda memeriksa catatan tersebut dan mengetahui kejujuran Jaya. Konon, tinta pada pena emas kerajaan bercahaya ketika digunakan untuk menulis catatan yang benar.\n\nBaginda pun memuji Jaya dan mengangkatnya menjadi penanggung jawab pencatatan kerajaan.\n\nSejak saat itu, seluruh petugas kerajaan diperintahkan untuk mencatat setiap kejadian dengan jujur.\n\n6. Kesimpulan materi\n\nHikayat merupakan karya sastra lama yang mengandung nilai budaya dan pesan moral. Nilai kejujuran dalam hikayat dapat dikaitkan dengan etika dan tanggung jawab dalam pekerjaan akuntansi.', NULL, 1, '2026-12-01 23:07:42', '2026-12-01 23:10:34');

-- --------------------------------------------------------

--
-- Table structure for table `portfolios`
--

CREATE TABLE `portfolios` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `project_type` varchar(80) NOT NULL,
  `title` varchar(220) NOT NULL,
  `grade` enum('X','XI','XII') NOT NULL,
  `subject_name` varchar(180) NOT NULL,
  `url` varchar(2048) NOT NULL,
  `status` enum('pending','approved','rejected') NOT NULL DEFAULT 'pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `portfolios`
--

INSERT INTO `portfolios` (`id`, `project_type`, `title`, `grade`, `subject_name`, `url`, `status`, `created_at`) VALUES
(1, 'Proyek 2 - LK Digital', 'qweqe', 'XI', 'tretre', 'https://www.canva.com/', 'approved', '2026-12-01 21:26:30'),
(2, 'Proyek 3 - Presentasi', 'asd', 'XI', 'qewqe', 'https://www.canva.com/', 'approved', '2026-12-01 21:26:56'),
(3, 'Proyek 3 - Presentasi', 'asd', 'X', 'ggfds', 'http://localhost/ruang_ajar/', 'approved', '2026-12-01 22:40:08'),
(4, 'Proyek 4 - Video Pembelajaran', 'asdsad', 'XI', 'asdsad', 'http://localhost/ruang_ajar/', 'approved', '2026-12-01 22:41:05'),
(5, 'Proyek 4 - Video Pembelajaran', 'adsad', 'XI', 'asdsad', 'https://www.canva.com/', 'pending', '2026-12-02 01:25:36'),
(6, 'Proyek 2 - LK Digital', 'aaaa', 'X', 'aaaa', 'https://www.canva.com/', 'approved', '2026-12-02 04:23:03'),
(7, 'Proyek 4 - Video Pembelajaran', 'bbb', 'X', 'bbbb', 'https://2018610001c-alt.github.io/ruang_ajar/', 'approved', '2026-12-02 04:23:48'),
(8, 'Proyek 2 - LK Digital', 'abab', 'XI', 'abab', 'https://canva.link/yek4fi1n6szxhdc', 'pending', '2026-12-02 06:11:59');

-- --------------------------------------------------------

--
-- Table structure for table `programs`
--

CREATE TABLE `programs` (
  `id` int(10) UNSIGNED NOT NULL,
  `grade` enum('X','XI','XII') NOT NULL,
  `name` varchar(180) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `programs`
--

INSERT INTO `programs` (`id`, `grade`, `name`, `created_at`) VALUES
(1, 'X', 'Akuntansi dan Keuangan Lembaga', '2026-12-01 21:00:35'),
(2, 'X', 'Kuliner', '2026-12-01 21:00:35'),
(3, 'X', 'Manajemen Perkantoran dan Layanan Bisnis', '2026-12-01 21:00:35'),
(4, 'X', 'Pemasaran', '2026-12-01 21:00:35'),
(5, 'X', 'Perhotelan', '2026-12-01 21:00:35'),
(6, 'X', 'Teknik Jaringan Komputer dan Telekomunikasi', '2026-12-01 21:00:35'),
(7, 'XI', 'Akuntansi', '2026-12-01 21:00:35'),
(8, 'XI', 'Bisnis Ritel dan Bisnis Digital', '2026-12-01 21:00:35'),
(9, 'XI', 'Kuliner', '2026-12-01 21:00:35'),
(10, 'XI', 'Manajemen Perkantoran', '2026-12-01 21:00:35'),
(11, 'XI', 'Perhotelan', '2026-12-01 21:00:35'),
(12, 'XI', 'Teknik Komputer dan Jaringan', '2026-12-01 21:00:35'),
(13, 'XII', 'Akuntansi', '2026-12-01 21:00:35'),
(14, 'XII', 'Bisnis Ritel dan Bisnis Digital', '2026-12-01 21:00:35'),
(15, 'XII', 'Kuliner', '2026-12-01 21:00:35'),
(16, 'XII', 'Manajemen Perkantoran', '2026-12-01 21:00:35'),
(17, 'XII', 'Perhotelan', '2026-12-01 21:00:35'),
(18, 'XII', 'Teknik Komputer dan Jaringan', '2026-12-01 21:00:35');

-- --------------------------------------------------------

--
-- Table structure for table `subjects`
--

CREATE TABLE `subjects` (
  `id` int(10) UNSIGNED NOT NULL,
  `program_id` int(10) UNSIGNED NOT NULL,
  `name` varchar(180) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `subjects`
--

INSERT INTO `subjects` (`id`, `program_id`, `name`, `created_at`) VALUES
(1, 1, 'Bahasa Indonesia', '2026-12-01 21:00:35'),
(2, 1, 'Bahasa Inggris', '2026-12-01 21:00:35'),
(3, 1, 'Dasar-Dasar Akuntansi dan Keuangan Lembaga', '2026-12-01 21:00:35'),
(4, 1, 'Informatika', '2026-12-01 21:00:35'),
(5, 1, 'Koding dan Kecerdasan Artifisial', '2026-12-01 21:00:35'),
(6, 1, 'Matematika', '2026-12-01 21:00:35'),
(7, 1, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:35'),
(8, 1, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:35'),
(9, 1, 'Pendidikan Jasmani, Olahraga dan Kesehatan', '2026-12-01 21:00:35'),
(10, 1, 'Pendidikan Pancasila', '2026-12-01 21:00:35'),
(11, 1, 'Projek Ilmu Pengetahuan Alam dan Sosial', '2026-12-01 21:00:35'),
(12, 1, 'Sejarah', '2026-12-01 21:00:35'),
(13, 1, 'Seni Tari', '2026-12-01 21:00:35'),
(14, 2, 'Bahasa Indonesia', '2026-12-01 21:00:36'),
(15, 2, 'Bahasa Inggris', '2026-12-01 21:00:36'),
(16, 2, 'Dasar-Dasar Kuliner', '2026-12-01 21:00:36'),
(17, 2, 'Informatika', '2026-12-01 21:00:36'),
(18, 2, 'Koding dan Kecerdasan Artifisial', '2026-12-01 21:00:36'),
(19, 2, 'Matematika', '2026-12-01 21:00:36'),
(20, 2, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:36'),
(21, 2, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:36'),
(22, 2, 'Pendidikan Jasmani, Olahraga dan Kesehatan', '2026-12-01 21:00:36'),
(23, 2, 'Pendidikan Pancasila', '2026-12-01 21:00:36'),
(24, 2, 'Projek Ilmu Pengetahuan Alam dan Sosial', '2026-12-01 21:00:36'),
(25, 2, 'Sejarah', '2026-12-01 21:00:36'),
(26, 2, 'Seni Tari', '2026-12-01 21:00:36'),
(27, 3, 'Bahasa Indonesia', '2026-12-01 21:00:36'),
(28, 3, 'Bahasa Inggris', '2026-12-01 21:00:36'),
(29, 3, 'Dasar-Dasar Manajemen Perkantoran dan Layanan Bisnis', '2026-12-01 21:00:36'),
(30, 3, 'Informatika', '2026-12-01 21:00:36'),
(31, 3, 'Koding dan Kecerdasan Artifisial', '2026-12-01 21:00:36'),
(32, 3, 'Matematika', '2026-12-01 21:00:36'),
(33, 3, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:36'),
(34, 3, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:36'),
(35, 3, 'Pendidikan Jasmani, Olahraga dan Kesehatan', '2026-12-01 21:00:36'),
(36, 3, 'Pendidikan Pancasila', '2026-12-01 21:00:36'),
(37, 3, 'Projek Ilmu Pengetahuan Alam dan Sosial', '2026-12-01 21:00:36'),
(38, 3, 'Sejarah', '2026-12-01 21:00:36'),
(39, 3, 'Seni Tari', '2026-12-01 21:00:36'),
(40, 4, 'Bahasa Indonesia', '2026-12-01 21:00:36'),
(41, 4, 'Bahasa Inggris', '2026-12-01 21:00:36'),
(42, 4, 'Dasar-Dasar Pemasaran', '2026-12-01 21:00:36'),
(43, 4, 'Informatika', '2026-12-01 21:00:36'),
(44, 4, 'Koding dan Kecerdasan Artifisial', '2026-12-01 21:00:36'),
(45, 4, 'Matematika', '2026-12-01 21:00:36'),
(46, 4, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:36'),
(47, 4, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:36'),
(48, 4, 'Pendidikan Jasmani, Olahraga dan Kesehatan', '2026-12-01 21:00:36'),
(49, 4, 'Pendidikan Pancasila', '2026-12-01 21:00:36'),
(50, 4, 'Projek Ilmu Pengetahuan Alam dan Sosial', '2026-12-01 21:00:36'),
(51, 4, 'Sejarah', '2026-12-01 21:00:36'),
(52, 4, 'Seni Tari', '2026-12-01 21:00:36'),
(53, 5, 'Bahasa Indonesia', '2026-12-01 21:00:36'),
(54, 5, 'Bahasa Inggris', '2026-12-01 21:00:36'),
(55, 5, 'Dasar-Dasar Perhotelan', '2026-12-01 21:00:36'),
(56, 5, 'Informatika', '2026-12-01 21:00:36'),
(57, 5, 'Koding dan Kecerdasan Artifisial', '2026-12-01 21:00:36'),
(58, 5, 'Matematika', '2026-12-01 21:00:36'),
(59, 5, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:36'),
(60, 5, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:36'),
(61, 5, 'Pendidikan Jasmani, Olahraga dan Kesehatan', '2026-12-01 21:00:36'),
(62, 5, 'Pendidikan Pancasila', '2026-12-01 21:00:36'),
(63, 5, 'Projek Ilmu Pengetahuan Alam dan Sosial', '2026-12-01 21:00:36'),
(64, 5, 'Sejarah', '2026-12-01 21:00:36'),
(65, 5, 'Seni Tari', '2026-12-01 21:00:36'),
(66, 6, 'Bahasa Indonesia', '2026-12-01 21:00:36'),
(67, 6, 'Bahasa Inggris', '2026-12-01 21:00:36'),
(68, 6, 'Dasar-Dasar Teknik Jaringan Komputer dan Telekomunikasi', '2026-12-01 21:00:36'),
(69, 6, 'Informatika', '2026-12-01 21:00:36'),
(70, 6, 'Koding dan Kecerdasan Artifisial', '2026-12-01 21:00:36'),
(71, 6, 'Matematika', '2026-12-01 21:00:36'),
(72, 6, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:36'),
(73, 6, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:36'),
(74, 6, 'Pendidikan Jasmani, Olahraga dan Kesehatan', '2026-12-01 21:00:36'),
(75, 6, 'Pendidikan Pancasila', '2026-12-01 21:00:36'),
(76, 6, 'Projek Ilmu Pengetahuan Alam dan Sosial', '2026-12-01 21:00:36'),
(77, 6, 'Sejarah', '2026-12-01 21:00:36'),
(78, 6, 'Seni Tari', '2026-12-01 21:00:36'),
(79, 7, 'Bahasa Indonesia', '2026-12-01 21:00:36'),
(80, 7, 'Bahasa Inggris', '2026-12-01 21:00:36'),
(81, 7, 'Konsentrasi Keahlian Akuntansi', '2026-12-01 21:00:36'),
(82, 7, 'Kreativitas, Inovasi, dan Kewirausahaan', '2026-12-01 21:00:36'),
(83, 7, 'Mata Pelajaran Pilihan', '2026-12-01 21:00:36'),
(84, 7, 'Matematika', '2026-12-01 21:00:36'),
(85, 7, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:36'),
(86, 7, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:36'),
(87, 7, 'Pendidikan Jasmani, Olahraga dan Kesehatan', '2026-12-01 21:00:36'),
(88, 7, 'Pendidikan Pancasila', '2026-12-01 21:00:36'),
(89, 7, 'Sejarah', '2026-12-01 21:00:36'),
(90, 8, 'Bahasa Indonesia', '2026-12-01 21:00:36'),
(91, 8, 'Bahasa Inggris', '2026-12-01 21:00:36'),
(92, 8, 'Konsentrasi Keahlian Bisnis Ritel dan Bisnis Digital', '2026-12-01 21:00:36'),
(93, 8, 'Kreativitas, Inovasi, dan Kewirausahaan', '2026-12-01 21:00:36'),
(94, 8, 'Mata Pelajaran Pilihan', '2026-12-01 21:00:36'),
(95, 8, 'Matematika', '2026-12-01 21:00:36'),
(96, 8, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:36'),
(97, 8, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:36'),
(98, 8, 'Pendidikan Jasmani, Olahraga dan Kesehatan', '2026-12-01 21:00:36'),
(99, 8, 'Pendidikan Pancasila', '2026-12-01 21:00:36'),
(100, 8, 'Sejarah', '2026-12-01 21:00:36'),
(101, 9, 'Bahasa Indonesia', '2026-12-01 21:00:36'),
(102, 9, 'Bahasa Inggris', '2026-12-01 21:00:36'),
(103, 9, 'Konsentrasi Keahlian Kuliner', '2026-12-01 21:00:36'),
(104, 9, 'Kreativitas, Inovasi, dan Kewirausahaan', '2026-12-01 21:00:36'),
(105, 9, 'Mata Pelajaran Pilihan (Bahasa Jepang)', '2026-12-01 21:00:36'),
(106, 9, 'Matematika', '2026-12-01 21:00:36'),
(107, 9, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:36'),
(108, 9, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:36'),
(109, 9, 'Pendidikan Jasmani, Olahraga dan Kesehatan', '2026-12-01 21:00:36'),
(110, 9, 'Pendidikan Pancasila', '2026-12-01 21:00:36'),
(111, 9, 'Sejarah', '2026-12-01 21:00:36'),
(112, 10, 'Bahasa Indonesia', '2026-12-01 21:00:36'),
(113, 10, 'Bahasa Inggris', '2026-12-01 21:00:36'),
(114, 10, 'Konsentrasi Keahlian Manajemen Perkantoran', '2026-12-01 21:00:36'),
(115, 10, 'Kreativitas, Inovasi, dan Kewirausahaan', '2026-12-01 21:00:36'),
(116, 10, 'Mata Pelajaran Pilihan', '2026-12-01 21:00:36'),
(117, 10, 'Matematika', '2026-12-01 21:00:36'),
(118, 10, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:36'),
(119, 10, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:36'),
(120, 10, 'Pendidikan Jasmani, Olahraga dan Kesehatan', '2026-12-01 21:00:36'),
(121, 10, 'Pendidikan Pancasila', '2026-12-01 21:00:36'),
(122, 10, 'Sejarah', '2026-12-01 21:00:36'),
(123, 11, 'Bahasa Indonesia', '2026-12-01 21:00:36'),
(124, 11, 'Bahasa Inggris', '2026-12-01 21:00:36'),
(125, 11, 'Konsentrasi Keahlian Perhotelan', '2026-12-01 21:00:36'),
(126, 11, 'Kreativitas, Inovasi, dan Kewirausahaan', '2026-12-01 21:00:36'),
(127, 11, 'Mata Pelajaran Pilihan (Bahasa Jepang)', '2026-12-01 21:00:36'),
(128, 11, 'Matematika', '2026-12-01 21:00:36'),
(129, 11, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:36'),
(130, 11, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:36'),
(131, 11, 'Pendidikan Jasmani, Olahraga dan Kesehatan', '2026-12-01 21:00:36'),
(132, 11, 'Pendidikan Pancasila', '2026-12-01 21:00:36'),
(133, 11, 'Sejarah', '2026-12-01 21:00:36'),
(134, 12, 'Bahasa Indonesia', '2026-12-01 21:00:36'),
(135, 12, 'Bahasa Inggris', '2026-12-01 21:00:36'),
(136, 12, 'Konsentrasi Keahlian Teknik Komputer dan Jaringan', '2026-12-01 21:00:36'),
(137, 12, 'Kreativitas, Inovasi, dan Kewirausahaan', '2026-12-01 21:00:36'),
(138, 12, 'Mata Pelajaran Pilihan', '2026-12-01 21:00:36'),
(139, 12, 'Matematika', '2026-12-01 21:00:36'),
(140, 12, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:36'),
(141, 12, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:36'),
(142, 12, 'Pendidikan Jasmani, Olahraga dan Kesehatan', '2026-12-01 21:00:36'),
(143, 12, 'Pendidikan Pancasila', '2026-12-01 21:00:36'),
(144, 12, 'Sejarah', '2026-12-01 21:00:36'),
(145, 13, 'Bahasa Indonesia', '2026-12-01 21:00:36'),
(146, 13, 'Bahasa Inggris', '2026-12-01 21:00:36'),
(147, 13, 'Konsentrasi Keahlian Akuntansi', '2026-12-01 21:00:36'),
(148, 13, 'Kreativitas, Inovasi, dan Kewirausahaan', '2026-12-01 21:00:36'),
(149, 13, 'Mata Pelajaran Pilihan', '2026-12-01 21:00:36'),
(150, 13, 'Matematika', '2026-12-01 21:00:36'),
(151, 13, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:36'),
(152, 13, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:36'),
(153, 13, 'Pendidikan Pancasila', '2026-12-01 21:00:36'),
(154, 13, 'Praktik Kerja Lapangan', '2026-12-01 21:00:36'),
(155, 14, 'Bahasa Indonesia', '2026-12-01 21:00:36'),
(156, 14, 'Bahasa Inggris', '2026-12-01 21:00:36'),
(157, 14, 'Konsentrasi Keahlian Bisnis Ritel dan Bisnis Digital', '2026-12-01 21:00:36'),
(158, 14, 'Kreativitas, Inovasi, dan Kewirausahaan', '2026-12-01 21:00:36'),
(159, 14, 'Mata Pelajaran Pilihan', '2026-12-01 21:00:36'),
(160, 14, 'Matematika', '2026-12-01 21:00:36'),
(161, 14, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:36'),
(162, 14, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:36'),
(163, 14, 'Pendidikan Pancasila', '2026-12-01 21:00:36'),
(164, 14, 'Praktik Kerja Lapangan', '2026-12-01 21:00:36'),
(165, 15, 'Bahasa Indonesia', '2026-12-01 21:00:36'),
(166, 15, 'Bahasa Inggris', '2026-12-01 21:00:36'),
(167, 15, 'Konsentrasi Keahlian Kuliner', '2026-12-01 21:00:36'),
(168, 15, 'Kreativitas, Inovasi, dan Kewirausahaan', '2026-12-01 21:00:36'),
(169, 15, 'Mata Pelajaran Pilihan', '2026-12-01 21:00:36'),
(170, 15, 'Matematika', '2026-12-01 21:00:36'),
(171, 15, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:36'),
(172, 15, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:36'),
(173, 15, 'Pendidikan Pancasila', '2026-12-01 21:00:36'),
(174, 15, 'Praktik Kerja Lapangan', '2026-12-01 21:00:36'),
(175, 16, 'Bahasa Indonesia', '2026-12-01 21:00:36'),
(176, 16, 'Bahasa Inggris', '2026-12-01 21:00:36'),
(177, 16, 'Konsentrasi Keahlian Manajemen Perkantoran', '2026-12-01 21:00:36'),
(178, 16, 'Kreativitas, Inovasi, dan Kewirausahaan', '2026-12-01 21:00:36'),
(179, 16, 'Mata Pelajaran Pilihan', '2026-12-01 21:00:36'),
(180, 16, 'Matematika', '2026-12-01 21:00:36'),
(181, 16, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:36'),
(182, 16, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:36'),
(183, 16, 'Pendidikan Pancasila', '2026-12-01 21:00:36'),
(184, 16, 'Praktik Kerja Lapangan', '2026-12-01 21:00:36'),
(185, 17, 'Bahasa Indonesia', '2026-12-01 21:00:36'),
(186, 17, 'Bahasa Inggris', '2026-12-01 21:00:36'),
(187, 17, 'Konsentrasi Keahlian Perhotelan', '2026-12-01 21:00:36'),
(188, 17, 'Kreativitas, Inovasi, dan Kewirausahaan', '2026-12-01 21:00:36'),
(189, 17, 'Mata Pelajaran Pilihan', '2026-12-01 21:00:36'),
(190, 17, 'Matematika', '2026-12-01 21:00:36'),
(191, 17, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:36'),
(192, 17, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:36'),
(193, 17, 'Pendidikan Pancasila', '2026-12-01 21:00:36'),
(194, 17, 'Praktik Kerja Lapangan', '2026-12-01 21:00:36'),
(195, 18, 'Bahasa Indonesia', '2026-12-01 21:00:36'),
(196, 18, 'Bahasa Inggris', '2026-12-01 21:00:36'),
(197, 18, 'Konsentrasi Keahlian Teknik Komputer dan Jaringan', '2026-12-01 21:00:36'),
(198, 18, 'Kreativitas, Inovasi, dan Kewirausahaan', '2026-12-01 21:00:36'),
(199, 18, 'Mata Pelajaran Pilihan', '2026-12-01 21:00:36'),
(200, 18, 'Matematika', '2026-12-01 21:00:36'),
(201, 18, 'Muatan Lokal Keminangkabauan', '2026-12-01 21:00:36'),
(202, 18, 'Pendidikan Agama Islam dan Budi Pekerti', '2026-12-01 21:00:36'),
(203, 18, 'Pendidikan Pancasila', '2026-12-01 21:00:36'),
(204, 18, 'Praktik Kerja Lapangan', '2026-12-01 21:00:36');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `admins`
--
ALTER TABLE `admins`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `uq_admin_email` (`email`);

--
-- Indexes for table `admin_password_resets`
--
ALTER TABLE `admin_password_resets`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `token_hash` (`token_hash`),
  ADD KEY `idx_admin_reset_admin_created` (`admin_id`,`created_at`);

--
-- Indexes for table `bank_questions`
--
ALTER TABLE `bank_questions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_question_subject` (`subject_id`),
  ADD KEY `idx_question_material` (`material_id`);

--
-- Indexes for table `materials`
--
ALTER TABLE `materials`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_material_subject` (`subject_id`);

--
-- Indexes for table `portfolios`
--
ALTER TABLE `portfolios`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_portfolio_status_created` (`status`,`created_at`);

--
-- Indexes for table `programs`
--
ALTER TABLE `programs`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_program_grade_name` (`grade`,`name`);

--
-- Indexes for table `subjects`
--
ALTER TABLE `subjects`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_subject_program_name` (`program_id`,`name`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `admins`
--
ALTER TABLE `admins`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `admin_password_resets`
--
ALTER TABLE `admin_password_resets`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `bank_questions`
--
ALTER TABLE `bank_questions`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `materials`
--
ALTER TABLE `materials`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `portfolios`
--
ALTER TABLE `portfolios`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `programs`
--
ALTER TABLE `programs`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `subjects`
--
ALTER TABLE `subjects`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=205;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `admin_password_resets`
--
ALTER TABLE `admin_password_resets`
  ADD CONSTRAINT `fk_admin_reset_admin` FOREIGN KEY (`admin_id`) REFERENCES `admins` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `bank_questions`
--
ALTER TABLE `bank_questions`
  ADD CONSTRAINT `fk_question_material` FOREIGN KEY (`material_id`) REFERENCES `materials` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `fk_question_subject` FOREIGN KEY (`subject_id`) REFERENCES `subjects` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `materials`
--
ALTER TABLE `materials`
  ADD CONSTRAINT `fk_material_subject` FOREIGN KEY (`subject_id`) REFERENCES `subjects` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `subjects`
--
ALTER TABLE `subjects`
  ADD CONSTRAINT `fk_subject_program` FOREIGN KEY (`program_id`) REFERENCES `programs` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
