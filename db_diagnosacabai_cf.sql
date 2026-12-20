-- =====================================================================
-- Database Pakar Cabai - metode Certainty Factor (CF), diagnosa per blok
-- MySQL 8.x (collation utf8mb4_0900_ai_ci)
--
-- PERINGATAN: skrip ini MENGHAPUS tabel lama lalu membuatnya ulang.
-- Cadangkan (export) db_diagnosacabai_cf yang lama sebelum menjalankannya.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS `db_diagnosacabai_cf`
  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE `db_diagnosacabai_cf`;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `diagnosa_pohon_gejala`;
DROP TABLE IF EXISTS `hasil_diagnosa_pohon`;
DROP TABLE IF EXISTS `diagnosa_pohon`;
DROP TABLE IF EXISTS `diagnosa_blok`;
DROP TABLE IF EXISTS `berita`;
DROP TABLE IF EXISTS `aturan_pakar`;
DROP TABLE IF EXISTS `gejala`;
DROP TABLE IF EXISTS `penyakit`;
DROP TABLE IF EXISTS `users`;

SET FOREIGN_KEY_CHECKS = 1;

-- ---------------------------------------------------------------------
-- 1. USERS (admin dan petani)
-- ---------------------------------------------------------------------
CREATE TABLE `users` (
  `id`         INT NOT NULL AUTO_INCREMENT,
  `nama`       VARCHAR(100) NOT NULL,
  `username`   VARCHAR(50)  NOT NULL,
  `password`   VARCHAR(255) NOT NULL,
  `role`       ENUM('admin','user') NOT NULL DEFAULT 'user',   -- 'user' = petani
  `usia`       TINYINT UNSIGNED NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `last_login` DATETIME NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ---------------------------------------------------------------------
-- 2. PENYAKIT
-- ---------------------------------------------------------------------
CREATE TABLE `penyakit` (
  `kode_penyakit` VARCHAR(10)  NOT NULL,
  `nama_penyakit` VARCHAR(100) NOT NULL,
  `deskripsi`     TEXT NULL,
  `solusi`        TEXT NULL,
  PRIMARY KEY (`kode_penyakit`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `penyakit` (`kode_penyakit`, `nama_penyakit`, `deskripsi`, `solusi`) VALUES
('P001', 'Antraknosa (Patek)', NULL,
 '1. Musnahkan buah cabai yang terinfeksi.\n2. Lakukan penyemprotan fungisida berbahan aktif propineb atau mankozeb.\n3. Atur jarak tanam agar kelembaban terjaga.'),
('P002', 'Bercak Daun', NULL,
 '1. Cabut daun yang terinfeksi parah.\n2. Semprotkan fungisida.\n3. Kurangi pemupukan nitrogen yang terlalu tinggi.'),
('P003', 'Layu Fusarium', NULL,
 '1. Cabut dan bakar tanaman yang sakit.\n2. Gunakan agen hayati Trichoderma pada tanah sebelum tanam.\n3. Perbaiki drainase air di area kebun.');

-- ---------------------------------------------------------------------
-- 3. GEJALA
-- ---------------------------------------------------------------------
CREATE TABLE `gejala` (
  `kode_gejala` VARCHAR(10) NOT NULL,
  `nama_gejala` TEXT NOT NULL,
  PRIMARY KEY (`kode_gejala`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `gejala` (`kode_gejala`, `nama_gejala`) VALUES
('G001', 'Terdapat bercak hitam kecokelatan pada permukaan buah'),
('G002', 'Seluruh permukaan buah berkerut'),
('G005', 'Daun berbentuk bulat kecil dan terdapat bercak kering'),
('G007', 'Daun menguning dan rontok'),
('G008', 'Tanaman layu mulai dari daun bagian bawah');

-- ---------------------------------------------------------------------
-- 4. ATURAN PAKAR (basis pengetahuan CF)
--    cf_pakar = tingkat keyakinan pakar (0.00 - 1.00) bahwa gejala
--    tersebut menunjukkan penyakit tersebut.
-- ---------------------------------------------------------------------
CREATE TABLE `aturan_pakar` (
  `id`            INT NOT NULL AUTO_INCREMENT,
  `kode_penyakit` VARCHAR(10) NOT NULL,
  `kode_gejala`   VARCHAR(10) NOT NULL,
  `cf_pakar`      DECIMAL(3,2) NOT NULL DEFAULT 0.80,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_penyakit_gejala` (`kode_penyakit`, `kode_gejala`),
  KEY `index_kode_gejala` (`kode_gejala`),
  CONSTRAINT `fk_aturan_penyakit` FOREIGN KEY (`kode_penyakit`)
    REFERENCES `penyakit` (`kode_penyakit`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_aturan_gejala` FOREIGN KEY (`kode_gejala`)
    REFERENCES `gejala` (`kode_gejala`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_cf_pakar` CHECK (`cf_pakar` BETWEEN 0 AND 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- NILAI cf_pakar DI BAWAH ADALAH PENAMPUNG SEMENTARA (0.80).
-- Ganti dengan nilai dari pakar sebelum dipakai untuk laporan.
INSERT INTO `aturan_pakar` (`id`, `kode_penyakit`, `kode_gejala`, `cf_pakar`) VALUES
(1, 'P001', 'G001', 0.80),
(2, 'P001', 'G002', 0.80),
(3, 'P002', 'G005', 0.80),
(4, 'P002', 'G007', 0.80),
(5, 'P003', 'G007', 0.80),
(6, 'P003', 'G008', 0.80);

-- ---------------------------------------------------------------------
-- 5. DIAGNOSA PER BLOK (satu kali diagnosa = satu blok, 5-10 pohon)
--    Baris inilah yang tampil di Log admin dan History user.
-- ---------------------------------------------------------------------
CREATE TABLE `diagnosa_blok` (
  `id`                INT NOT NULL AUTO_INCREMENT,
  `user_id`           INT NOT NULL,
  `kode_blok`         VARCHAR(10) NOT NULL,                  -- contoh: A-01
  `jumlah_pohon`      TINYINT UNSIGNED NOT NULL,
  `kode_penyakit`     VARCHAR(10) NULL,                      -- penyakit dominan, NULL = sehat
  `cf_blok`           DECIMAL(5,4) NULL,                     -- rata-rata CF penyakit dominan
  `persen_terinfeksi` DECIMAL(5,2) NOT NULL DEFAULT 0,
  `tingkat`           ENUM('sehat','ringan','sedang','berat') NOT NULL DEFAULT 'sehat',
  `created_at`        DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_db_user` (`user_id`),
  KEY `idx_db_waktu` (`created_at`),
  KEY `idx_db_blok` (`kode_blok`),
  CONSTRAINT `chk_jumlah_pohon` CHECK (`jumlah_pohon` BETWEEN 5 AND 10),
  CONSTRAINT `fk_db_user` FOREIGN KEY (`user_id`)
    REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_db_penyakit` FOREIGN KEY (`kode_penyakit`)
    REFERENCES `penyakit` (`kode_penyakit`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ---------------------------------------------------------------------
-- 6. DIAGNOSA POHON (pohon ke-1 s.d. ke-N di dalam satu blok)
-- ---------------------------------------------------------------------
CREATE TABLE `diagnosa_pohon` (
  `id`               INT NOT NULL AUTO_INCREMENT,
  `diagnosa_blok_id` INT NOT NULL,
  `nomor_pohon`      TINYINT UNSIGNED NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_blok_pohon` (`diagnosa_blok_id`, `nomor_pohon`),
  CONSTRAINT `fk_dp_blok` FOREIGN KEY (`diagnosa_blok_id`)
    REFERENCES `diagnosa_blok` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ---------------------------------------------------------------------
-- 7. HASIL DIAGNOSA POHON (satu baris per penyakit yang cocok)
--    Pohon sehat = tidak ada baris di tabel ini.
-- ---------------------------------------------------------------------
CREATE TABLE `hasil_diagnosa_pohon` (
  `id`                INT NOT NULL AUTO_INCREMENT,
  `diagnosa_pohon_id` INT NOT NULL,
  `kode_penyakit`     VARCHAR(10) NOT NULL,
  `cf_hasil`          DECIMAL(5,4) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pohon_penyakit` (`diagnosa_pohon_id`, `kode_penyakit`),
  KEY `idx_hdp_penyakit` (`kode_penyakit`),
  CONSTRAINT `fk_hdp_pohon` FOREIGN KEY (`diagnosa_pohon_id`)
    REFERENCES `diagnosa_pohon` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_hdp_penyakit` FOREIGN KEY (`kode_penyakit`)
    REFERENCES `penyakit` (`kode_penyakit`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ---------------------------------------------------------------------
-- 8. JAWABAN GEJALA PER POHON (supaya detail history bisa dibuka lagi)
--    cf_user: Ya/Tidak = 1/0, atau skala keyakinan (0.4 / 0.8 / 1.0)
-- ---------------------------------------------------------------------
CREATE TABLE `diagnosa_pohon_gejala` (
  `id`                INT NOT NULL AUTO_INCREMENT,
  `diagnosa_pohon_id` INT NOT NULL,
  `kode_gejala`       VARCHAR(10) NOT NULL,
  `cf_user`           DECIMAL(3,2) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_pohon_gejala` (`diagnosa_pohon_id`, `kode_gejala`),
  CONSTRAINT `fk_dpg_pohon` FOREIGN KEY (`diagnosa_pohon_id`)
    REFERENCES `diagnosa_pohon` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_dpg_gejala` FOREIGN KEY (`kode_gejala`)
    REFERENCES `gejala` (`kode_gejala`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_cf_user` CHECK (`cf_user` BETWEEN 0 AND 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ---------------------------------------------------------------------
-- 9. BERITA
-- ---------------------------------------------------------------------
CREATE TABLE `berita` (
  `id`         INT NOT NULL AUTO_INCREMENT,
  `judul`      VARCHAR(200) NOT NULL,
  `isi`        TEXT NOT NULL,
  `gambar`     VARCHAR(255) NULL,
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- ---------------------------------------------------------------------
-- 10. VIEW untuk Log admin
-- ---------------------------------------------------------------------
CREATE OR REPLACE VIEW `v_log_diagnosa` AS
SELECT
  b.id,
  b.created_at,
  u.nama            AS nama_petani,
  u.usia,
  b.kode_blok,
  b.jumlah_pohon,
  p.nama_penyakit   AS penyakit_dominan,
  b.cf_blok,
  b.persen_terinfeksi,
  b.tingkat
FROM diagnosa_blok b
JOIN users u        ON u.id = b.user_id
LEFT JOIN penyakit p ON p.kode_penyakit = b.kode_penyakit
ORDER BY b.created_at DESC;

-- =====================================================================
-- CONTOH QUERY (bukan bagian dari struktur, hanya untuk dicopy ke PHP)
-- =====================================================================
-- Jumlah petani terdaftar:
--   SELECT COUNT(*) FROM users WHERE role = 'user';
-- Petani yang login dalam 7 hari terakhir:
--   SELECT COUNT(*) FROM users WHERE role = 'user' AND last_login >= NOW() - INTERVAL 7 DAY;
-- Jumlah deteksi (diagnosa blok):
--   SELECT COUNT(*) FROM diagnosa_blok;
-- Penyakit utama (CF tertinggi) tiap pohon dalam satu blok:
--   SELECT diagnosa_pohon_id, kode_penyakit, cf_hasil FROM (
--     SELECT h.*, ROW_NUMBER() OVER (PARTITION BY h.diagnosa_pohon_id ORDER BY h.cf_hasil DESC) AS rn
--     FROM hasil_diagnosa_pohon h
--     JOIN diagnosa_pohon p ON p.id = h.diagnosa_pohon_id
--     WHERE p.diagnosa_blok_id = ?
--   ) x WHERE rn = 1;
