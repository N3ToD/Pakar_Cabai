-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Jul 12, 2026 at 03:46 AM
-- Server version: 8.0.30
-- PHP Version: 8.3.29

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `db_diagnosacabai`
--

-- --------------------------------------------------------

--
-- Table structure for table `aturan_pakar`
--

CREATE TABLE `aturan_pakar` (
  `id` int NOT NULL,
  `kode_penyakit` varchar(10) NOT NULL,
  `kode_gejala` varchar(10) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `aturan_pakar`
--

INSERT INTO `aturan_pakar` (`id`, `kode_penyakit`, `kode_gejala`) VALUES
(1, 'P001', 'G001'),
(2, 'P001', 'G002'),
(3, 'P002', 'G005'),
(4, 'P002', 'G007'),
(5, 'P003', 'G007'),
(6, 'P003', 'G008');

-- --------------------------------------------------------

--
-- Table structure for table `gejala`
--

CREATE TABLE `gejala` (
  `kode_gejala` varchar(10) NOT NULL,
  `nama_gejala` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `gejala`
--

INSERT INTO `gejala` (`kode_gejala`, `nama_gejala`) VALUES
('G001', 'Terdapat bercak hitam kecokelatan pada permukaan buah'),
('G002', 'Seluruh permukaan buah berkerut'),
('G005', 'Daun berbentuk bulat kecil dan terdapat bercak kering'),
('G007', 'Daun menguning dan rontok'),
('G008', 'Tanaman layu mulai dari daun bagian bawah');

-- --------------------------------------------------------

--
-- Table structure for table `penyakit`
--

CREATE TABLE `penyakit` (
  `kode_penyakit` varchar(10) NOT NULL,
  `nama_penyakit` varchar(100) NOT NULL,
  `deskripsi` text,
  `solusi` text
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `penyakit`
--

INSERT INTO `penyakit` (`kode_penyakit`, `nama_penyakit`, `deskripsi`, `solusi`) VALUES
('P001', 'Antraknosa (Patek)', NULL, '1. Musnahkan buah cabai yang terinfeksi.\n2. Lakukan penyemprotan fungisida berbahan aktif propineb atau mankozeb.\n3. Atur jarak tanam agar kelembaban terjaga.'),
('P002', 'Bercak Daun', NULL, '1. Cabut daun yang terinfeksi parah.\n2. Semprotkan fungisida.\n3. Kurangi pemupukan nitrogen yang terlalu tinggi.'),
('P003', 'Layu Fusarium', NULL, '1. Cabut dan bakar tanaman yang sakit.\n2. Gunakan agen hayati Trichoderma pada tanah sebelum tanam.\n3. Perbaiki drainase air di area kebun.');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int NOT NULL,
  `nama` varchar(100) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('admin','user') NOT NULL DEFAULT 'user'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `aturan_pakar`
--
ALTER TABLE `aturan_pakar`
  ADD PRIMARY KEY (`id`),
  ADD KEY `index_kode_penyakit` (`kode_penyakit`),
  ADD KEY `index_kode_gejala` (`kode_gejala`);

--
-- Indexes for table `gejala`
--
ALTER TABLE `gejala`
  ADD PRIMARY KEY (`kode_gejala`);

--
-- Indexes for table `penyakit`
--
ALTER TABLE `penyakit`
  ADD PRIMARY KEY (`kode_penyakit`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `index_username` (`username`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `aturan_pakar`
--
ALTER TABLE `aturan_pakar`
  MODIFY `id` int NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `aturan_pakar`
--
ALTER TABLE `aturan_pakar`
  ADD CONSTRAINT `fk_aturan_gejala` FOREIGN KEY (`kode_gejala`) REFERENCES `gejala` (`kode_gejala`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_aturan_penyakit` FOREIGN KEY (`kode_penyakit`) REFERENCES `penyakit` (`kode_penyakit`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
