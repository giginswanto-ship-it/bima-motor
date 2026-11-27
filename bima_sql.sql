-- ==============================================================================
-- DATABASE: bima_sql
-- APLIKASI LAPORAN HARIAN & ANALISA LABA RUGI BENGKEL MOBIL
-- BENGKEL MOBIL: LEGENDA BIMA MOTOR
-- Alamat: Jln kalijamde - Lamnagsari - tambun Selatan | Telp: 0218251445
-- Rekening: Bank Mandiri 1560023250204 a/n PT Dutaraya Berjaya
-- ==============================================================================
-- KETENTUAN FORMULA KEUANGAN:
-- 1. Tagihan Pelanggan (Kasir) = Jasa Servis + Harga Jual Spareparts
-- 2. Selisih Sparepart         = Harga Jual Sparepart - Harga Beli (Modal/HPP) Sparepart
-- 3. Pemasukan Bengkel         = Jasa Servis + Selisih Sparepart
-- 4. Pengeluaran Bengkel       = Pengeluaran Operasional Bengkel (Custom Sesuai Kebutuhan)
-- 5. Keuntungan Bersih Bengkel = Pemasukan Bengkel - Pengeluaran Bengkel
-- 6. Margin Keuntungan (%)     = (Keuntungan Bersih / Pemasukan Bengkel) * 100%
-- ==============================================================================

CREATE DATABASE IF NOT EXISTS `bima_sql` 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE `bima_sql`;

-- ------------------------------------------------------------------------------
-- 1. TABEL: profil_bengkel
-- Menyimpan identitas bengkel, kontak, nomor rekening, dan catatan operasional
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `profil_bengkel`;
CREATE TABLE `profil_bengkel` (
    `id_profil` INT AUTO_INCREMENT PRIMARY KEY,
    `nama_bengkel` VARCHAR(150) NOT NULL DEFAULT 'LEGENDA BIMA MOTOR',
    `bidang_usaha` VARCHAR(150) NOT NULL DEFAULT 'Service perbaikan kenderaan',
    `alamat` TEXT NOT NULL,
    `telepon` VARCHAR(50) NOT NULL DEFAULT '0218251445',
    `nama_owner` VARCHAR(100) DEFAULT 'Pimpinan Bengkel',
    `pin_owner` VARCHAR(50) NOT NULL DEFAULT '1234' COMMENT 'PIN otorisasi owner bengkel untuk izin perubahan faktur terkunci',
    `nama_bank` VARCHAR(50) NOT NULL DEFAULT 'Bank Mandiri',
    `nomor_rekening` VARCHAR(50) NOT NULL DEFAULT '1560023250204',
    `atas_nama_rekening` VARCHAR(150) NOT NULL DEFAULT 'PT Dutaraya Berjaya',
    `catatan_bengkel` TEXT DEFAULT 'Pengeluaran bengkel diatur custom sesuai kebutuhan per servis.',
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ------------------------------------------------------------------------------
-- 2. TABEL: mekanik
-- Daftar mekanik dan teknisi bengkel
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `mekanik`;
CREATE TABLE `mekanik` (
    `id_mekanik` INT AUTO_INCREMENT PRIMARY KEY,
    `kode_mekanik` VARCHAR(20) UNIQUE NOT NULL,
    `nama_mekanik` VARCHAR(100) NOT NULL,
    `no_hp` VARCHAR(30) NULL,
    `spesialisasi` VARCHAR(100) DEFAULT 'Mesin & Perawatan Berkala',
    `persentase_komisi` DECIMAL(5,2) DEFAULT 30.00,
    `status` ENUM('Aktif', 'Cuti', 'Nonaktif') DEFAULT 'Aktif',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ------------------------------------------------------------------------------
-- 3. TABEL: pelanggan
-- Data pelanggan dan pemilik kendaraan
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `pelanggan`;
CREATE TABLE `pelanggan` (
    `id_pelanggan` INT AUTO_INCREMENT PRIMARY KEY,
    `kode_pelanggan` VARCHAR(20) UNIQUE NOT NULL,
    `nama_pelanggan` VARCHAR(150) NOT NULL,
    `no_hp` VARCHAR(30) NULL,
    `alamat` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ------------------------------------------------------------------------------
-- 4. TABEL: kendaraan
-- Data mobil yang diservis di bengkel
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `kendaraan`;
CREATE TABLE `kendaraan` (
    `id_kendaraan` INT AUTO_INCREMENT PRIMARY KEY,
    `no_polisi` VARCHAR(20) UNIQUE NOT NULL,
    `id_pelanggan` INT NULL,
    `merk_mobil` VARCHAR(50) NOT NULL,
    `tipe_model` VARCHAR(100) NOT NULL,
    `tahun_pembuatan` INT NULL,
    `warna` VARCHAR(50) NULL,
    `odometer_terakhir_km` INT DEFAULT 0,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT `fk_kendaraan_pelanggan` FOREIGN KEY (`id_pelanggan`) 
        REFERENCES `pelanggan`(`id_pelanggan`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------------------------
-- 5. TABEL: spareparts
-- Master data suku cadang, pelumas, dan chemical bengkel
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `spareparts`;
CREATE TABLE `spareparts` (
    `id_sparepart` INT AUTO_INCREMENT PRIMARY KEY,
    `kode_part` VARCHAR(50) UNIQUE NOT NULL,
    `nama_part` VARCHAR(150) NOT NULL,
    `kategori` VARCHAR(50) DEFAULT 'Pelumas/Oli',
    `satuan` VARCHAR(20) DEFAULT 'Pcs',
    `harga_beli_modal` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'HPP / Modal Pembelian',
    `harga_jual` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Harga Jual ke Pelanggan',
    `selisih_margin_standar` DECIMAL(12,2) GENERATED ALWAYS AS (`harga_jual` - `harga_beli_modal`) STORED,
    `stok_saat_ini` INT DEFAULT 0,
    `min_stok` INT DEFAULT 2,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ------------------------------------------------------------------------------
-- 6. TABEL: transaksi_servis (HEADER TRANSAKSI HARIAN)
-- Menyimpan transaksi servis mobil, jam masuk, jam selesai, dan rekap keuangan
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `transaksi_servis`;
CREATE TABLE `transaksi_servis` (
    `id_transaksi` INT AUTO_INCREMENT PRIMARY KEY,
    `no_invoice` VARCHAR(50) UNIQUE NOT NULL,
    `tanggal_servis` DATE NOT NULL,
    `waktu_masuk` TIME NOT NULL,
    `waktu_selesai` TIME NULL,
    `id_kendaraan` INT NULL,
    `no_polisi` VARCHAR(20) NOT NULL,
    `tipe_mobil` VARCHAR(100) NOT NULL,
    `id_pelanggan` INT NULL,
    `nama_pelanggan` VARCHAR(150) NOT NULL,
    `no_hp_pelanggan` VARCHAR(30) NULL COMMENT 'No. WhatsApp / HP Customer untuk pengiriman invoice',
    `odometer_km` INT NULL,
    `id_mekanik` INT NULL,
    `nama_mekanik` VARCHAR(100) NOT NULL,
    `deskripsi_servis` TEXT NOT NULL,

    -- Nilai Keuangan Pemasukan
    `total_jasa` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Biaya Jasa Servis',
    `total_jual_part` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Total Penjualan Sparepart',
    `total_tagihan_customer` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Total Tagihan Pelanggan (Jasa + Jual Part)',
    `total_modal_part` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Total Modal/HPP Sparepart',
    `selisih_part` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Selisih Jual & Beli Part (Laba Sparepart)',
    `total_pemasukan_bengkel` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Pemasukan Bengkel = Jasa + Selisih Part',

    -- Nilai Keuangan Pengeluaran (Custom sesuai kebutuhan, tidak dibagi upah mekanik / bahan)
    `pengeluaran_bengkel` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Pengeluaran Bengkel Custom Sesuai Kebutuhan',

    -- Nilai Hasil Keuntungan Bersih
    `keuntungan_bersih` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Keuntungan Bersih = Pemasukan - Pengeluaran',
    `margin_keuntungan_persen` DECIMAL(5,2) NOT NULL DEFAULT 0.00 COMMENT 'Margin Profit (%)',

    -- Status & Informasi Faktur
    `status_kendaraan` ENUM('Selesai', 'Sedang Dikerjakan', 'Antri') DEFAULT 'Selesai',
    `status_pembayaran` ENUM('LUNAS', 'BELUM LUNAS') DEFAULT 'LUNAS',
    `metode_pembayaran` VARCHAR(50) DEFAULT 'Transfer Mandiri',
    `rekomendasi_servis_berikutnya` VARCHAR(150) NULL,
    `catatan_bengkel` TEXT NULL,

    -- Penguncian Faktur & Otorisasi Owner Bengkel (Setelah Cetak / Kirim WA)
    `is_locked` TINYINT(1) NOT NULL DEFAULT 0 COMMENT '1 = Faktur telah dicetak/dikirim dan terkunci di database',
    `status_kunci` ENUM('DRAFT', 'TERKUNCI', 'DIBUKA_IZIN_OWNER') NOT NULL DEFAULT 'DRAFT' COMMENT 'Status penguncian invoice',
    `waktu_cetak_kirim` DATETIME NULL COMMENT 'Waktu invoice dicetak atau dikirim ke WhatsApp customer',
    `aksi_kunci` VARCHAR(50) NULL COMMENT 'Jenis aksi (Cetak Faktur A4 / Cetak Faktur A5 / Kirim WhatsApp)',
    `diizinkan_oleh_owner` VARCHAR(100) NULL COMMENT 'Nama Owner yang memberi izin pembukaan faktur terkunci',
    `waktu_izin_owner` DATETIME NULL COMMENT 'Waktu izin diberikan oleh owner',
    `alasan_perubahan` TEXT NULL COMMENT 'Alasan perubahan transaksi setelah dicetak',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT `fk_transaksi_kendaraan` FOREIGN KEY (`id_kendaraan`) 
        REFERENCES `kendaraan`(`id_kendaraan`) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT `fk_transaksi_pelanggan` FOREIGN KEY (`id_pelanggan`) 
        REFERENCES `pelanggan`(`id_pelanggan`) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT `fk_transaksi_mekanik` FOREIGN KEY (`id_mekanik`) 
        REFERENCES `mekanik`(`id_mekanik`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------------------------
-- 7. TABEL: detail_jasa_servis (RINCIAN JASA PER FAKTUR)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `detail_jasa_servis`;
CREATE TABLE `detail_jasa_servis` (
    `id_detail_jasa` INT AUTO_INCREMENT PRIMARY KEY,
    `id_transaksi` INT NOT NULL,
    `nama_pekerjaan` VARCHAR(200) NOT NULL,
    `qty` INT DEFAULT 1,
    `satuan` VARCHAR(50) DEFAULT 'Paket',
    `harga_satuan` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    `subtotal_jasa` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT `fk_detail_jasa_transaksi` FOREIGN KEY (`id_transaksi`) 
        REFERENCES `transaksi_servis`(`id_transaksi`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------------------------
-- 8. TABEL: detail_sparepart_servis (RINCIAN PART PER FAKTUR)
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `detail_sparepart_servis`;
CREATE TABLE `detail_sparepart_servis` (
    `id_detail_part` INT AUTO_INCREMENT PRIMARY KEY,
    `id_transaksi` INT NOT NULL,
    `id_sparepart` INT NULL,
    `nama_part` VARCHAR(200) NOT NULL,
    `qty` INT DEFAULT 1,
    `satuan` VARCHAR(50) DEFAULT 'Pcs',
    `harga_beli_satuan` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Modal beli per unit',
    `harga_jual_satuan` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Harga jual ke customer',
    `total_modal` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'qty * harga_beli_satuan',
    `total_jual` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'qty * harga_jual_satuan',
    `selisih_part` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'total_jual - total_modal',
    CONSTRAINT `fk_detail_part_transaksi` FOREIGN KEY (`id_transaksi`) 
        REFERENCES `transaksi_servis`(`id_transaksi`) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_detail_part_master` FOREIGN KEY (`id_sparepart`) 
        REFERENCES `spareparts`(`id_sparepart`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ==============================================================================
-- TRIGGER: trg_kalkulasi_transaksi_servis (SEBELUM SIMPAN & UPDATE)
-- Mengunci secara otomatis kebenaran rumus keuangan:
-- Pemasukan = Jasa + (Jual Part - Beli Part)
-- Pengeluaran = Nilai Custom Sesuai Kebutuhan
-- Keuntungan = Pemasukan - Pengeluaran
-- ==============================================================================
DELIMITER $$

DROP TRIGGER IF EXISTS `trg_sebelum_insert_transaksi`$$
CREATE TRIGGER `trg_sebelum_insert_transaksi`
BEFORE INSERT ON `transaksi_servis`
FOR EACH ROW
BEGIN
    -- 1. Tagihan Pelanggan (Omzet Kasir)
    SET NEW.total_tagihan_customer = NEW.total_jasa + NEW.total_jual_part;
    
    -- 2. Selisih Sparepart (Laba Part)
    SET NEW.selisih_part = NEW.total_jual_part - NEW.total_modal_part;
    
    -- 3. Pemasukan Bengkel = Jasa + Selisih Sparepart (Ketentuan Owner)
    SET NEW.total_pemasukan_bengkel = NEW.total_jasa + NEW.selisih_part;
    
    -- 4. Keuntungan Bersih Bengkel = Pemasukan - Pengeluaran (Custom)
    SET NEW.keuntungan_bersih = NEW.total_pemasukan_bengkel - NEW.pengeluaran_bengkel;
    
    -- 5. Margin Keuntungan (%)
    IF NEW.total_pemasukan_bengkel > 0 THEN
        SET NEW.margin_keuntungan_persen = ROUND((NEW.keuntungan_bersih / NEW.total_pemasukan_bengkel) * 100, 2);
    ELSE
        SET NEW.margin_keuntungan_persen = 0.00;
    END IF;
END$$

DROP TRIGGER IF EXISTS `trg_sebelum_update_transaksi`$$
CREATE TRIGGER `trg_sebelum_update_transaksi`
BEFORE UPDATE ON `transaksi_servis`
FOR EACH ROW
BEGIN
    -- Validasi Keamanan: Jika transaksi telah dicetak/dikirim (is_locked = 1) dan status masih TERKUNCI,
    -- maka seluruh perubahan data keuangan & pengerjaan DITOLAK kecuali status_kunci diubah menjadi DIBUKA_IZIN_OWNER.
    IF OLD.is_locked = 1 AND NEW.is_locked = 1 AND OLD.status_kunci = 'TERKUNCI' AND NEW.status_kunci = 'TERKUNCI' THEN
        IF (OLD.total_jasa <> NEW.total_jasa OR 
            OLD.total_jual_part <> NEW.total_jual_part OR 
            OLD.total_modal_part <> NEW.total_modal_part OR 
            OLD.pengeluaran_bengkel <> NEW.pengeluaran_bengkel OR 
            OLD.deskripsi_servis <> NEW.deskripsi_servis OR
            OLD.status_pembayaran <> NEW.status_pembayaran) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'DITOLAK: Transaksi telah dicetak/dikirim dan TERKUNCI di database! Perubahan data hanya dapat dilakukan seizin Owner Bengkel (Ubah status_kunci menjadi DIBUKA_IZIN_OWNER).';
        END IF;
    END IF;

    SET NEW.total_tagihan_customer = NEW.total_jasa + NEW.total_jual_part;
    SET NEW.selisih_part = NEW.total_jual_part - NEW.total_modal_part;
    SET NEW.total_pemasukan_bengkel = NEW.total_jasa + NEW.selisih_part;
    SET NEW.keuntungan_bersih = NEW.total_pemasukan_bengkel - NEW.pengeluaran_bengkel;
    IF NEW.total_pemasukan_bengkel > 0 THEN
        SET NEW.margin_keuntungan_persen = ROUND((NEW.keuntungan_bersih / NEW.total_pemasukan_bengkel) * 100, 2);
    ELSE
        SET NEW.margin_keuntungan_persen = 0.00;
    END IF;
END$$

DROP TRIGGER IF EXISTS `trg_sebelum_delete_transaksi`$$
CREATE TRIGGER `trg_sebelum_delete_transaksi`
BEFORE DELETE ON `transaksi_servis`
FOR EACH ROW
BEGIN
    IF OLD.is_locked = 1 AND OLD.status_kunci = 'TERKUNCI' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'DITOLAK: Transaksi telah dicetak/dikirim dan TERKUNCI di database! Penghapusan data transaksi hanya dapat dilakukan seizin Owner Bengkel.';
    END IF;
END$$

-- ==============================================================================
-- STORED PROCEDURES: PENGUNCIAN & PEMBUKAAN IZIN OWNER BENGKEL
-- ==============================================================================

-- 1. Prosedur Kunci Transaksi Setelah Cetak / Kirim WA
DROP PROCEDURE IF EXISTS `sp_kunci_transaksi_setelah_cetak`$$
CREATE PROCEDURE `sp_kunci_transaksi_setelah_cetak`(
    IN p_id_transaksi INT,
    IN p_aksi_kunci VARCHAR(50)
)
BEGIN
    UPDATE `transaksi_servis`
    SET `is_locked` = 1,
        `status_kunci` = 'TERKUNCI',
        `waktu_cetak_kirim` = NOW(),
        `aksi_kunci` = p_aksi_kunci,
        `diizinkan_oleh_owner` = NULL
    WHERE `id_transaksi` = p_id_transaksi;
END$$

-- 2. Prosedur Buka Kunci Transaksi Berdasarkan PIN Otorisasi Owner Bengkel
DROP PROCEDURE IF EXISTS `sp_buka_kunci_izin_owner`$$
CREATE PROCEDURE `sp_buka_kunci_izin_owner`(
    IN p_id_transaksi INT,
    IN p_pin_owner_input VARCHAR(50),
    IN p_nama_owner VARCHAR(100),
    IN p_alasan_perubahan TEXT
)
BEGIN
    DECLARE v_pin_valid VARCHAR(50);
    
    SELECT `pin_owner` INTO v_pin_valid 
    FROM `profil_bengkel` 
    ORDER BY `id_profil` ASC LIMIT 1;
    
    IF v_pin_valid IS NULL THEN
        SET v_pin_valid = '1234';
    END IF;

    IF p_pin_owner_input <> v_pin_valid THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'PIN Owner Bengkel salah! Pembukaan kunci transaksi ditolak.';
    ELSE
        UPDATE `transaksi_servis`
        SET `is_locked` = 0,
            `status_kunci` = 'DIBUKA_IZIN_OWNER',
            `diizinkan_oleh_owner` = p_nama_owner,
            `waktu_izin_owner` = NOW(),
            `alasan_perubahan` = p_alasan_perubahan
        WHERE `id_transaksi` = p_id_transaksi;
    END IF;
END$$

DELIMITER ;

-- ==============================================================================
-- VIEWS: LAPORAN REKAPITULASI SIAP PAKAI
-- ==============================================================================

-- 1. VIEW: v_laporan_harian_bengkel (Rekapitulasi Harian Omzet, Pengeluaran & Laba)
DROP VIEW IF EXISTS `v_laporan_harian_bengkel`;
CREATE VIEW `v_laporan_harian_bengkel` AS
SELECT 
    `tanggal_servis`,
    COUNT(*) AS `total_unit_masuk`,
    SUM(CASE WHEN `status_kendaraan` = 'Selesai' THEN 1 ELSE 0 END) AS `total_unit_selesai`,
    SUM(CASE WHEN `is_locked` = 1 THEN 1 ELSE 0 END) AS `total_faktur_terkunci`,
    SUM(`total_tagihan_customer`) AS `total_omzet_kasir`,
    SUM(`total_jasa`) AS `total_jasa_servis`,
    SUM(`total_jual_part`) AS `total_jual_sparepart`,
    SUM(`total_modal_part`) AS `total_modal_sparepart`,
    SUM(`selisih_part`) AS `total_selisih_sparepart`,
    SUM(`total_pemasukan_bengkel`) AS `total_pemasukan_bengkel`,
    SUM(`pengeluaran_bengkel`) AS `total_pengeluaran_bengkel`,
    SUM(`keuntungan_bersih`) AS `total_keuntungan_bersih`,
    ROUND(
        (SUM(`keuntungan_bersih`) / NULLIF(SUM(`total_pemasukan_bengkel`), 0)) * 100, 
        2
    ) AS `margin_keuntungan_persen`
FROM `transaksi_servis`
GROUP BY `tanggal_servis`
ORDER BY `tanggal_servis` DESC;

-- 2. VIEW: v_rekap_per_kendaraan (Rincian per Mobil Lengkap Jam Masuk & Selesai)
DROP VIEW IF EXISTS `v_rekap_per_kendaraan`;
CREATE VIEW `v_rekap_per_kendaraan` AS
SELECT 
    `id_transaksi`,
    `no_invoice`,
    `tanggal_servis`,
    TIME_FORMAT(`waktu_masuk`, '%H:%i') AS `jam_masuk`,
    TIME_FORMAT(`waktu_selesai`, '%H:%i') AS `jam_selesai`,
    `no_polisi`,
    `tipe_mobil`,
    `nama_pelanggan`,
    `no_hp_pelanggan` AS `no_whatsapp_customer`,
    `nama_mekanik`,
    `deskripsi_servis`,
    `total_jasa`,
    `total_jual_part`,
    `total_tagihan_customer`,
    `total_modal_part`,
    `selisih_part`,
    `total_pemasukan_bengkel`,
    `pengeluaran_bengkel`,
    `keuntungan_bersih`,
    `margin_keuntungan_persen`,
    `status_kendaraan`,
    `status_pembayaran`,
    `is_locked`,
    `status_kunci`,
    `waktu_cetak_kirim`,
    `aksi_kunci`,
    `diizinkan_oleh_owner`
FROM `transaksi_servis`
ORDER BY `tanggal_servis` DESC, `waktu_masuk` ASC;

-- 3. VIEW: v_kinerja_mekanik (Analisa Pendapatan & Mobil Selesai per Mekanik)
DROP VIEW IF EXISTS `v_kinerja_mekanik`;
CREATE VIEW `v_kinerja_mekanik` AS
SELECT 
    `nama_mekanik`,
    COUNT(*) AS `total_mobil_dikerjakan`,
    SUM(`total_jasa`) AS `kontribusi_jasa`,
    SUM(`total_pemasukan_bengkel`) AS `kontribusi_pemasukan_bengkel`
FROM `transaksi_servis`
WHERE `status_kendaraan` = 'Selesai'
GROUP BY `nama_mekanik`
ORDER BY `total_mobil_dikerjakan` DESC;


-- ==============================================================================
-- DML: DATA AWAL / SAMPLE DATA RESMI LEGENDA BIMA MOTOR
-- ==============================================================================

-- 1. Insert Profil Bengkel
INSERT INTO `profil_bengkel` (
    `id_profil`, `nama_bengkel`, `bidang_usaha`, `alamat`, `telepon`, `nama_owner`,
    `pin_owner`, `nama_bank`, `nomor_rekening`, `atas_nama_rekening`, `catatan_bengkel`
) VALUES (
    1,
    'LEGENDA BIMA MOTOR',
    'Service perbaikan kenderaan',
    'Jln kalijamde - Lamnagsari - tambun Selatan',
    '0218251445',
    'LEGENDA BIMA MOTOR',
    '1234',
    'Bank Mandiri',
    '1560023250204',
    'PT Dutaraya Berjaya',
    'Pengeluaran bengkel diatur custom sesuai kebutuhan per servis.'
);

-- 2. Insert Mekanik
INSERT INTO `mekanik` (`id_mekanik`, `kode_mekanik`, `nama_mekanik`, `no_hp`, `spesialisasi`, `persentase_komisi`) VALUES
(1, 'MEK-01', 'Agus', '0812-1111-2222', 'Spesialis Mesin & Tune Up', 30.00),
(2, 'MEK-02', 'Budi', '0813-2222-3333', 'Spesialis Rem & Kaki-Kaki', 30.00),
(3, 'MEK-03', 'Doni', '0856-3333-4444', 'Spesialis Kelistrikan & Suspensi', 30.00),
(4, 'MEK-04', 'Bambang', '0878-4444-5555', 'Spesialis AC Mobil & Transmisi', 30.00);

-- 3. Insert Pelanggan
INSERT INTO `pelanggan` (`id_pelanggan`, `kode_pelanggan`, `nama_pelanggan`, `no_hp`, `alamat`) VALUES
(1, 'CUST-001', 'Bpk. Hendra Wijaya', '0812-9876-5432', 'Tambun Selatan, Bekasi'),
(2, 'CUST-002', 'Ibu Ratna Kumala', '0813-8765-4321', 'Grand Wisata, Bekasi'),
(3, 'CUST-003', 'Bpk. Wijaya Kusuma', '0811-7654-3210', 'Lambangsari, Tambun Selatan'),
(4, 'CUST-004', 'Sdr. Dimas Prasetyo', '0856-6543-2109', 'Cikarang Barat, Bekasi'),
(5, 'CUST-005', 'Bpk. Anton Nugroho', '0878-5432-1098', 'Kalijambe, Tambun Selatan'),
(6, 'CUST-006', 'Ibu Melinda Sari', '0821-4321-0987', 'Mangunjaya, Tambun Selatan');

-- 4. Insert Kendaraan
INSERT INTO `kendaraan` (`id_kendaraan`, `no_polisi`, `id_pelanggan`, `merk_mobil`, `tipe_model`, `tahun_pembuatan`, `warna`, `odometer_terakhir_km`) VALUES
(1, 'B 1423 EKA', 1, 'Toyota', 'Avanza 1.3 G Manual', 2018, 'Hitam Metalik', 78450),
(2, 'D 1892 AKU', 2, 'Honda', 'CR-V 2.0 Turbo Prestige', 2020, 'Putih Mutiara', 54200),
(3, 'B 2209 KZR', 3, 'Mitsubishi', 'Pajero Sport Dakar 4x2', 2019, 'Abu-abu Grey', 86100),
(4, 'F 1045 RT', 4, 'Suzuki', 'Ertiga GL Manual', 2017, 'Silver Metalik', 104300),
(5, 'B 1158 SOT', 5, 'Toyota', 'Innova Reborn 2.4 V Diesel', 2021, 'Coklat Phantom', 92300),
(6, 'B 2981 JKL', 6, 'Daihatsu', 'Terios R Deluxe', 2019, 'Putih', 68900);

-- 5. Insert Master Spareparts
INSERT INTO `spareparts` (`id_sparepart`, `kode_part`, `nama_part`, `kategori`, `satuan`, `harga_beli_modal`, `harga_jual`, `stok_saat_ini`, `min_stok`) VALUES
(1, 'OIL-TMO-1040', 'Oli Mesin TMO 10W-40 Synthetic (Galon 4L)', 'Pelumas Mesin', 'Galon', 260000.00, 360000.00, 15, 3),
(2, 'FLT-DENSO-AVZ', 'Filter Oli Original Toyota Denso Avanza/Xenia', 'Filter', 'Pcs', 28000.00, 45000.00, 24, 5),
(3, 'CHM-BRAKE-CLN', 'Cairan Cleaner / Karburator & Brake Cleaner', 'Chemical', 'Kaleng', 22000.00, 37500.00, 30, 6),
(4, 'BRK-CRV-FR', 'Kampas Rem Depan Honda CR-V Original Bendix', 'Sistem Rem', 'Set', 450000.00, 650000.00, 6, 2),
(5, 'BRK-DOT4-500', 'Minyak Rem DOT 4 Synthetic 500ml', 'Cairan Rem', 'Botol', 50000.00, 85000.00, 12, 4),
(6, 'OIL-MED-DSL', 'Oli Mesin Diesel Meditran SX 15W-40 (Galon 5L)', 'Pelumas Diesel', 'Galon', 480000.00, 680000.00, 10, 2),
(7, 'FLT-SOLAR-PAJ', 'Filter Solar Atas Bawah Pajero Sport Original', 'Filter', 'Set', 310000.00, 470000.00, 8, 2),
(8, 'SUS-TIEROD-ERT', 'Tierod End & Rack End Suzuki Ertiga (555 Japan)', 'Kaki-kaki', 'Set', 320000.00, 450000.00, 4, 1),
(9, 'SUS-LINK-STAB', 'Link Stabilizer Depan Kiri Kanan', 'Kaki-kaki', 'Pasang', 130000.00, 200000.00, 6, 2),
(10, 'AC-FLT-CABIN', 'Filter AC Kabin Karbon Original Toyota Innova', 'Filter AC', 'Pcs', 75000.00, 125000.00, 12, 3),
(11, 'AC-FREON-R134', 'Freon R134a Murni + Oli Kompresor ND-Oil 8', 'Chemical AC', 'Paket', 105000.00, 225000.00, 10, 2),
(12, 'ENG-BELT-TER', 'Fanbelt / Vanbelt Ribbed Daihatsu Terios Bando', 'Belt Mesin', 'Pcs', 110000.00, 180000.00, 8, 2),
(13, 'ENG-COOLANT-PR', 'Air Radiator / Coolant Prestone Hijau 4L', 'Pendingin', 'Galon', 85000.00, 140000.00, 14, 4);

-- 6. Insert 6 Transaksi Servis Hari Ini
-- Rumus: Pemasukan = Jasa + Selisih Part; Pengeluaran = Custom Sesuai Kebutuhan; Laba = Pemasukan - Pengeluaran
-- Penguncian: Setelah cetak / kirim WA -> is_locked = 1, status_kunci = 'TERKUNCI'
INSERT INTO `transaksi_servis` (
    `id_transaksi`, `no_invoice`, `tanggal_servis`, `waktu_masuk`, `waktu_selesai`,
    `id_kendaraan`, `no_polisi`, `tipe_mobil`, `id_pelanggan`, `nama_pelanggan`, `no_hp_pelanggan`, `odometer_km`,
    `id_mekanik`, `nama_mekanik`, `deskripsi_servis`,
    `total_jasa`, `total_jual_part`, `total_modal_part`, `pengeluaran_bengkel`,
    `status_kendaraan`, `status_pembayaran`, `rekomendasi_servis_berikutnya`,
    `is_locked`, `status_kunci`, `waktu_cetak_kirim`, `aksi_kunci`, `diizinkan_oleh_owner`
) VALUES 
(
    1, 'INV/LBM/2611/001', '2026-11-27', '08:30:00', '10:45:00',
    1, 'B 1423 EKA', 'Toyota Avanza 1.3 G Manual', 1, 'Bpk. Hendra Wijaya', '0812-9876-5432', 78450,
    1, 'Agus', 'Tune Up Lengkap + Ganti Oli & Filter Oli + Bersih Rem',
    250000.00, 480000.00, 350000.00, 95000.00,
    'Selesai', 'LUNAS', '83.450 KM atau 27 Feb 2027',
    1, 'TERKUNCI', '2026-11-27 10:50:00', 'Cetak Faktur A4 Rangkap', NULL
),
(
    2, 'INV/LBM/2611/002', '2026-11-27', '09:15:00', '11:30:00',
    2, 'D 1892 AKU', 'Honda CR-V 2.0 Turbo Prestige', 2, 'Ibu Ratna Kumala', '0813-8765-4321', 54200,
    2, 'Budi', 'Servis Rem 4 Roda + Ganti Kampas Rem Depan + Bleeding Minyak Rem',
    300000.00, 850000.00, 620000.00, 105000.00,
    'Selesai', 'LUNAS', '60.000 KM atau 27 Mei 2027',
    1, 'TERKUNCI', '2026-11-27 11:35:00', 'Cetak Faktur A5', NULL
),
(
    3, 'INV/LBM/2611/003', '2026-11-27', '10:00:00', '11:45:00',
    3, 'B 2209 KZR', 'Mitsubishi Pajero Sport Dakar 4x2', 3, 'Bpk. Wijaya Kusuma', '0811-7654-3210', 86100,
    1, 'Agus', 'Ganti Oli Mesin Diesel 7L + Ganti Filter Solar Atas Bawah',
    200000.00, 1150000.00, 870000.00, 70000.00,
    'Selesai', 'LUNAS', '91.000 KM atau 27 Feb 2027',
    1, 'TERKUNCI', '2026-11-27 11:50:00', 'Kirim WhatsApp Customer', NULL
),
(
    4, 'INV/LBM/2611/004', '2026-11-27', '11:10:00', '13:30:00',
    4, 'F 1045 RT', 'Suzuki Ertiga GL Manual', 4, 'Sdr. Dimas Prasetyo', '0856-6543-2109', 104300,
    3, 'Doni', 'Perbaikan Kaki-kaki Depan: Ganti Tierod End & Link Stabilizer',
    350000.00, 650000.00, 450000.00, 125000.00,
    'Selesai', 'LUNAS', '114.000 KM atau 27 Nov 2027',
    0, 'DRAFT', NULL, NULL, NULL
),
(
    5, 'INV/LBM/2611/005', '2026-11-27', '13:00:00', '15:15:00',
    5, 'B 1158 SOT', 'Toyota Innova Reborn 2.4 V Diesel', 5, 'Bpk. Anton Nugroho', '0878-5432-1098', 92300,
    4, 'Bambang', 'Servis AC Berkala + Flushing Komputer + Ganti Filter Kabin',
    400000.00, 350000.00, 180000.00, 155000.00,
    'Selesai', 'LUNAS', '97.300 KM atau 27 Mei 2027',
    1, 'TERKUNCI', '2026-11-27 15:20:00', 'Cetak Faktur A4 Rangkap', NULL
),
(
    6, 'INV/LBM/2611/006', '2026-11-27', '14:20:00', '16:00:00',
    6, 'B 2981 JKL', 'Daihatsu Terios R Deluxe', 6, 'Ibu Melinda Sari', '0821-4321-0987', 68900,
    2, 'Budi', 'Ganti Vanbelt Mesin, Kuras Radiator Coolant, Tune Up Ringan',
    200000.00, 320000.00, 210000.00, 75000.00,
    'Selesai', 'LUNAS', '75.000 KM atau 27 Feb 2027',
    0, 'DRAFT', NULL, NULL, NULL
);

-- 7. Insert Detail Jasa Servis
INSERT INTO `detail_jasa_servis` (`id_transaksi`, `nama_pekerjaan`, `qty`, `satuan`, `harga_satuan`, `subtotal_jasa`) VALUES
(1, 'Tune Up Lengkap + Carbon Clean Mesin', 1, 'Paket', 150000.00, 150000.00),
(1, 'Jasa Penggantian Oli Mesin & Filter Oli', 1, 'Jasa', 50000.00, 50000.00),
(1, 'Pembersihan Rem 4 Roda & Throttle Body', 1, 'Paket', 50000.00, 50000.00),

(2, 'Bongkar Pasang & Penggantian Kampas Rem Depan', 1, 'Paket', 150000.00, 150000.00),
(2, 'Bleeding & Kuras Minyak Rem 4 Roda ABS', 1, 'Paket', 150000.00, 150000.00),

(3, 'Jasa Kuras Oli Mesin Diesel & Filter Solar Atas Bawah', 1, 'Paket', 200000.00, 200000.00),

(4, 'Bongkar Pasang Kaki-kaki Depan & Ganti Tierod', 1, 'Paket', 250000.00, 250000.00),
(4, 'Pemasangan Link Stabilizer Kiri Kanan', 1, 'Paket', 100000.00, 100000.00),

(5, 'Servis AC Flushing Freon Mesin Komputer', 1, 'Paket', 250000.00, 250000.00),
(5, 'Pembersihan Blower Evaporator & Fogging Bakteri', 1, 'Paket', 150000.00, 150000.00),

(6, 'Pemasangan Fanbelt / Vanbelt Alternator & AC', 1, 'Paket', 100000.00, 100000.00),
(6, 'Kuras Radiator & Sirkulasi Coolant', 1, 'Paket', 100000.00, 100000.00);

-- 8. Insert Detail Spareparts per Transaksi
INSERT INTO `detail_sparepart_servis` (
    `id_transaksi`, `id_sparepart`, `nama_part`, `qty`, `satuan`,
    `harga_beli_satuan`, `harga_jual_satuan`, `total_modal`, `total_jual`, `selisih_part`
) VALUES
-- Transaksi 1 (Avanza)
(1, 1, 'Oli Mesin TMO 10W-40 Synthetic (Galon 4L)', 1, 'Galon', 260000.00, 360000.00, 260000.00, 360000.00, 100000.00),
(1, 2, 'Filter Oli Original Toyota Denso Avanza', 1, 'Pcs', 28000.00, 45000.00, 28000.00, 45000.00, 17000.00),
(1, 3, 'Cairan Cleaner / Karburator & Brake Cleaner', 2, 'Kaleng', 22000.00, 37500.00, 44000.00, 75000.00, 31000.00),

-- Transaksi 2 (CR-V)
(2, 4, 'Kampas Rem Depan Honda CR-V Original Bendix', 1, 'Set', 450000.00, 650000.00, 450000.00, 650000.00, 200000.00),
(2, 5, 'Minyak Rem DOT 4 Synthetic 500ml', 2, 'Botol', 50000.00, 85000.00, 100000.00, 170000.00, 70000.00),
(2, 3, 'Brake Cleaner Aerosol', 2, 'Kaleng', 22000.00, 30000.00, 44000.00, 60000.00, 16000.00),

-- Transaksi 3 (Pajero)
(3, 6, 'Oli Mesin Diesel Meditran SX 15W-40', 1, 'Galon 5L', 480000.00, 680000.00, 480000.00, 680000.00, 200000.00),
(3, 7, 'Filter Solar Atas Bawah Pajero Sport', 1, 'Set', 310000.00, 470000.00, 310000.00, 470000.00, 160000.00),

-- Transaksi 4 (Ertiga)
(4, 8, 'Tierod End & Rack End Suzuki Ertiga 555', 1, 'Set', 320000.00, 450000.00, 320000.00, 450000.00, 130000.00),
(4, 9, 'Link Stabilizer Depan Kiri Kanan', 1, 'Pasang', 130000.00, 200000.00, 130000.00, 200000.00, 70000.00),

-- Transaksi 5 (Innova Reborn)
(5, 10, 'Filter AC Kabin Karbon Original Innova', 1, 'Pcs', 75000.00, 125000.00, 75000.00, 125000.00, 50000.00),
(5, 11, 'Freon R134a Murni + Oli Kompresor ND-Oil 8', 1, 'Paket', 105000.00, 225000.00, 105000.00, 225000.00, 120000.00),

-- Transaksi 6 (Terios)
(6, 12, 'Fanbelt / Vanbelt Ribbed Daihatsu Terios', 1, 'Pcs', 110000.00, 180000.00, 110000.00, 180000.00, 70000.00),
(6, 13, 'Air Radiator Coolant Prestone Hijau 4L', 1, 'Galon', 85000.00, 140000.00, 85000.00, 140000.00, 55000.00);

-- ==============================================================================
-- CONTOH QUERY ANALISA OPERASIONAL & KEUANGAN
-- ==============================================================================

-- 1. Rekap Laporan Keuangan Harian
-- SELECT * FROM v_laporan_harian_bengkel;

-- 2. Daftar Mobil Dilayani Hari Ini (Lengkap Jam Masuk & Keluar)
-- SELECT no_invoice, jam_masuk, jam_selesai, no_polisi, tipe_mobil, total_pemasukan_bengkel, keuntungan_bersih 
-- FROM v_rekap_per_kendaraan 
-- WHERE tanggal_servis = CURRENT_DATE();

-- 3. Rekap Performa & Upah Mekanik Hari Ini
-- SELECT * FROM v_kinerja_mekanik;

-- ==============================================================================
-- AKHIR DARI FILE bima_sql.sql
-- ==============================================================================
