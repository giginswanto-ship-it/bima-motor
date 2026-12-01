-- ==============================================================================
-- DATABASE: bima_sql
-- APLIKASI LAPORAN HARIAN & ANALISA LABA RUGI BENGKEL MOBIL
-- BENGKEL MOBIL: LEGENDA BIMA MOTOR
-- Alamat: Jln kalijamde - Lamnagsari - tambun Selatan | Telp: 0218251445
-- Rekening: Bank Mandiri 1560023250204 a/n PT Dutaraya Berjaya
-- ==============================================================================
-- MENDUKUNG MULTI-SERVICE PER KENDARAAN:
-- 1 Kendaraan (transaksi_servis) dapat memiliki lebih dari 1 Service
-- (detail_service_kendaraan: Service #1, Service #2, dst.), masing-masing dengan
-- Biaya Jasa, Harga Jual Sparepart, dan Harga Beli/Modal Sparepart terpisah.
-- ==============================================================================
-- KETENTUAN FORMULA KEUANGAN:
-- 1. Tagihan Pelanggan (Kasir) = Total Jasa Servis + Total Harga Jual Spareparts
-- 2. Selisih Sparepart         = Harga Jual Sparepart - Harga Beli (Modal/HPP)
-- 3. Pemasukan Bengkel         = Total Jasa Servis + Total Selisih Sparepart
-- 4. Pengeluaran Bengkel       = Pengeluaran Operasional Bengkel (Custom)
-- 5. Keuntungan Bersih Bengkel = Pemasukan Bengkel - Pengeluaran Bengkel
-- 6. Margin Keuntungan (%)     = (Keuntungan Bersih / Pemasukan Bengkel) * 100%
-- ==============================================================================

CREATE DATABASE IF NOT EXISTS `bima_sql`
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE `bima_sql`;

SET FOREIGN_KEY_CHECKS = 0;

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
    `nama_owner` VARCHAR(100) DEFAULT 'LEGENDA BIMA MOTOR',
    `nama_bank` VARCHAR(50) NOT NULL DEFAULT 'Bank Mandiri',
    `nomor_rekening` VARCHAR(50) NOT NULL DEFAULT '1560023250204',
    `atas_nama_rekening` VARCHAR(150) NOT NULL DEFAULT 'PT Dutaraya Berjaya',
    `pengeluaran_default` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    `catatan_bengkel` TEXT NULL,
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
    `no_hp` VARCHAR(30) NULL COMMENT 'No. WhatsApp / HP Customer',
    `alamat` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ------------------------------------------------------------------------------
-- 4. TABEL: kendaraan
-- Master data mobil yang diservis di bengkel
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
-- 6. TABEL: transaksi_servis (HEADER TRANSAKSI PER KENDARAAN)
-- Menyimpan header kunjungan 1 kendaraan, jam masuk/selesai, dan total rekap
-- seluruh Service yang dikerjakan pada kendaraan tersebut.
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
    `jumlah_service` INT NOT NULL DEFAULT 1 COMMENT 'Jumlah item service dalam 1 kendaraan',
    `deskripsi_servis` TEXT NOT NULL COMMENT 'Ringkasan gabungan semua service pada kendaraan ini',

    -- Akumulasi Keuangan Pemasukan (otomatis disinkronkan dari detail_service_kendaraan)
    `total_jasa` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Total Biaya Jasa seluruh service',
    `total_jual_part` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Total Penjualan Sparepart seluruh service',
    `total_tagihan_customer` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Total Tagihan Pelanggan (Total Jasa + Total Jual Part)',
    `total_modal_part` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Total Modal/HPP Sparepart seluruh service',
    `selisih_part` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Selisih Jual & Beli Part (Laba Sparepart)',
    `total_pemasukan_bengkel` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Pemasukan Bengkel = Total Jasa + Selisih Part',

    -- Pengeluaran Bengkel (Custom per kendaraan, tidak dibagi upah mekanik / bahan)
    `pengeluaran_bengkel` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Pengeluaran Bengkel Custom Sesuai Kebutuhan',

    -- Hasil Keuntungan Bersih
    `keuntungan_bersih` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Keuntungan Bersih = Pemasukan - Pengeluaran',
    `margin_keuntungan_persen` DECIMAL(5,2) NOT NULL DEFAULT 0.00 COMMENT 'Margin Profit (%)',

    -- Status & Informasi Faktur
    `status_kendaraan` ENUM('Selesai', 'Proses', 'Antri') DEFAULT 'Selesai',
    `status_pembayaran` ENUM('LUNAS', 'BELUM LUNAS') DEFAULT 'LUNAS',
    `metode_pembayaran` VARCHAR(50) DEFAULT 'Transfer Mandiri',
    `rekomendasi_servis_berikutnya` VARCHAR(150) NULL,
    `catatan_bengkel` TEXT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT `fk_transaksi_kendaraan` FOREIGN KEY (`id_kendaraan`)
        REFERENCES `kendaraan`(`id_kendaraan`) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT `fk_transaksi_pelanggan` FOREIGN KEY (`id_pelanggan`)
        REFERENCES `pelanggan`(`id_pelanggan`) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT `fk_transaksi_mekanik` FOREIGN KEY (`id_mekanik`)
        REFERENCES `mekanik`(`id_mekanik`) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX `idx_transaksi_tanggal` (`tanggal_servis`),
    INDEX `idx_transaksi_nopol` (`no_polisi`)
) ENGINE=InnoDB;

-- ------------------------------------------------------------------------------
-- 7. TABEL: detail_service_kendaraan (MULTI-SERVICE PER KENDARAAN)
-- Menyimpan setiap item Service (#1, #2, #3, ...) dalam 1 kendaraan, lengkap
-- dengan Biaya Jasa, Harga Jual Sparepart, dan Harga Beli/Modal Part terpisah.
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `detail_service_kendaraan`;
CREATE TABLE `detail_service_kendaraan` (
    `id_detail_service` INT AUTO_INCREMENT PRIMARY KEY,
    `id_transaksi` INT NOT NULL,
    `urutan_service` INT NOT NULL DEFAULT 1 COMMENT 'Nomor urut Service #1, #2, dst. pada kendaraan ini',
    `deskripsi_servis` VARCHAR(255) NOT NULL COMMENT 'Deskripsi Service / Keluhan',
    `biaya_jasa` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Biaya Jasa untuk service ini',
    `harga_jual_part` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Harga Jual Sparepart untuk service ini',
    `harga_beli_part` DECIMAL(12,2) NOT NULL DEFAULT 0.00 COMMENT 'Harga Beli / Modal Toko untuk service ini',
    `selisih_part` DECIMAL(12,2) GENERATED ALWAYS AS (`harga_jual_part` - `harga_beli_part`) STORED COMMENT 'Selisih Jual - Beli Part per service',
    `tagihan_service` DECIMAL(12,2) GENERATED ALWAYS AS (`biaya_jasa` + `harga_jual_part`) STORED COMMENT 'Total Tagihan Customer untuk service ini',
    `pemasukan_service` DECIMAL(12,2) GENERATED ALWAYS AS (`biaya_jasa` + (`harga_jual_part` - `harga_beli_part`)) STORED COMMENT 'Pemasukan Bengkel untuk service ini',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT `fk_detail_service_transaksi` FOREIGN KEY (`id_transaksi`)
        REFERENCES `transaksi_servis`(`id_transaksi`) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX `idx_detail_service_trx_urut` (`id_transaksi`, `urutan_service`)
) ENGINE=InnoDB;

-- ------------------------------------------------------------------------------
-- 8. TABEL: detail_jasa_servis (RINCIAN ITEM JASA PADA FAKTUR/INVOICE)
-- Opsional: rincian sub-item jasa per transaksi atau per detail_service_kendaraan
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `detail_jasa_servis`;
CREATE TABLE `detail_jasa_servis` (
    `id_detail_jasa` INT AUTO_INCREMENT PRIMARY KEY,
    `id_transaksi` INT NOT NULL,
    `id_detail_service` INT NULL COMMENT 'Relasi ke Service #1/#2 pada detail_service_kendaraan',
    `nama_pekerjaan` VARCHAR(200) NOT NULL,
    `qty` INT DEFAULT 1,
    `satuan` VARCHAR(50) DEFAULT 'Jasa',
    `harga_satuan` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    `subtotal_jasa` DECIMAL(12,2) NOT NULL DEFAULT 0.00,

    CONSTRAINT `fk_detail_jasa_transaksi` FOREIGN KEY (`id_transaksi`)
        REFERENCES `transaksi_servis`(`id_transaksi`) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT `fk_detail_jasa_service` FOREIGN KEY (`id_detail_service`)
        REFERENCES `detail_service_kendaraan`(`id_detail_service`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------------------------
-- 9. TABEL: detail_sparepart_servis (RINCIAN ITEM SPAREPART PADA FAKTUR/INVOICE)
-- Opsional: rincian per suku cadang yang dipakai tiap transaksi / tiap Service
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS `detail_sparepart_servis`;
CREATE TABLE `detail_sparepart_servis` (
    `id_detail_part` INT AUTO_INCREMENT PRIMARY KEY,
    `id_transaksi` INT NOT NULL,
    `id_detail_service` INT NULL COMMENT 'Relasi ke Service #1/#2 pada detail_service_kendaraan',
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
    CONSTRAINT `fk_detail_part_service` FOREIGN KEY (`id_detail_service`)
        REFERENCES `detail_service_kendaraan`(`id_detail_service`) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT `fk_detail_part_master` FOREIGN KEY (`id_sparepart`)
        REFERENCES `spareparts`(`id_sparepart`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

SET FOREIGN_KEY_CHECKS = 1;

-- ==============================================================================
-- STORED PROCEDURES & TRIGGERS KALKULASI OTOMATIS
-- 1. Mengunci kebenaran rumus keuangan pada transaksi_servis
-- 2. Menyinkronkan total_jasa, total_jual_part, total_modal_part, jumlah_service,
--    dan deskripsi_servis secara otomatis dari detail_service_kendaraan
-- ==============================================================================
DELIMITER $$

DROP TRIGGER IF EXISTS `trg_sebelum_insert_transaksi`$$
CREATE TRIGGER `trg_sebelum_insert_transaksi`
BEFORE INSERT ON `transaksi_servis`
FOR EACH ROW
BEGIN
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

DROP TRIGGER IF EXISTS `trg_sebelum_update_transaksi`$$
CREATE TRIGGER `trg_sebelum_update_transaksi`
BEFORE UPDATE ON `transaksi_servis`
FOR EACH ROW
BEGIN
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

DROP PROCEDURE IF EXISTS `sp_sinkron_total_transaksi`$$
CREATE PROCEDURE `sp_sinkron_total_transaksi`(IN p_id_transaksi INT)
BEGIN
    DECLARE v_jumlah INT DEFAULT 0;
    DECLARE v_jasa DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_jual DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_beli DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_ringkasan TEXT DEFAULT '';

    SELECT
        COUNT(*),
        COALESCE(SUM(`biaya_jasa`), 0.00),
        COALESCE(SUM(`harga_jual_part`), 0.00),
        COALESCE(SUM(`harga_beli_part`), 0.00),
        COALESCE(
            CASE
                WHEN COUNT(*) = 1 THEN MAX(`deskripsi_servis`)
                ELSE GROUP_CONCAT(CONCAT(`urutan_service`, '. ', `deskripsi_servis`) ORDER BY `urutan_service` ASC SEPARATOR '; ')
            END,
            '-'
        )
    INTO v_jumlah, v_jasa, v_jual, v_beli, v_ringkasan
    FROM `detail_service_kendaraan`
    WHERE `id_transaksi` = p_id_transaksi;

    UPDATE `transaksi_servis`
    SET
        `jumlah_service` = v_jumlah,
        `deskripsi_servis` = v_ringkasan,
        `total_jasa` = v_jasa,
        `total_jual_part` = v_jual,
        `total_modal_part` = v_beli
    WHERE `id_transaksi` = p_id_transaksi;
END$$

DROP PROCEDURE IF EXISTS `sp_hapus_detail_service`$$
CREATE PROCEDURE `sp_hapus_detail_service`(IN p_id_detail_service INT)
BEGIN
    DECLARE v_id_transaksi INT DEFAULT NULL;

    SELECT `id_transaksi` INTO v_id_transaksi
    FROM `detail_service_kendaraan`
    WHERE `id_detail_service` = p_id_detail_service;

    IF v_id_transaksi IS NOT NULL THEN
        DELETE FROM `detail_service_kendaraan`
        WHERE `id_detail_service` = p_id_detail_service;

        CALL `sp_sinkron_total_transaksi`(v_id_transaksi);
    END IF;
END$$

DROP TRIGGER IF EXISTS `trg_setelah_insert_detail_service`$$
CREATE TRIGGER `trg_setelah_insert_detail_service`
AFTER INSERT ON `detail_service_kendaraan`
FOR EACH ROW
BEGIN
    CALL `sp_sinkron_total_transaksi`(NEW.id_transaksi);
END$$

DROP TRIGGER IF EXISTS `trg_setelah_update_detail_service`$$
CREATE TRIGGER `trg_setelah_update_detail_service`
AFTER UPDATE ON `detail_service_kendaraan`
FOR EACH ROW
BEGIN
    CALL `sp_sinkron_total_transaksi`(NEW.id_transaksi);
    IF OLD.id_transaksi <> NEW.id_transaksi THEN
        CALL `sp_sinkron_total_transaksi`(OLD.id_transaksi);
    END IF;
END$$

DELIMITER ;

-- ==============================================================================
-- VIEWS: LAPORAN REKAPITULASI & RINCIAN PER SERVICE SIAP PAKAI
-- ==============================================================================

-- 1. VIEW: v_laporan_harian_bengkel (Rekapitulasi Harian Omzet, Pengeluaran & Laba)
DROP VIEW IF EXISTS `v_laporan_harian_bengkel`;
CREATE VIEW `v_laporan_harian_bengkel` AS
SELECT
    `tanggal_servis`,
    COUNT(*) AS `total_unit_masuk`,
    SUM(`jumlah_service`) AS `total_item_service`,
    SUM(CASE WHEN `status_kendaraan` = 'Selesai' THEN 1 ELSE 0 END) AS `total_unit_selesai`,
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

-- 2. VIEW: v_rekap_per_kendaraan (Rekap Total per Mobil Lengkap Jam Masuk & Selesai)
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
    `jumlah_service`,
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
    `status_pembayaran`
FROM `transaksi_servis`
ORDER BY `tanggal_servis` DESC, `waktu_masuk` ASC;

-- 3. VIEW: v_rincian_service_per_kendaraan (Rincian Terpisah per Service #1, #2, dst.)
DROP VIEW IF EXISTS `v_rincian_service_per_kendaraan`;
CREATE VIEW `v_rincian_service_per_kendaraan` AS
SELECT
    t.`id_transaksi`,
    t.`no_invoice`,
    t.`tanggal_servis`,
    TIME_FORMAT(t.`waktu_masuk`, '%H:%i') AS `jam_masuk`,
    TIME_FORMAT(t.`waktu_selesai`, '%H:%i') AS `jam_selesai`,
    t.`no_polisi`,
    t.`tipe_mobil`,
    t.`nama_pelanggan`,
    t.`no_hp_pelanggan` AS `no_whatsapp_customer`,
    t.`nama_mekanik`,
    d.`id_detail_service`,
    d.`urutan_service` AS `service_ke`,
    d.`deskripsi_servis`,
    d.`biaya_jasa`,
    d.`harga_jual_part`,
    d.`harga_beli_part`,
    d.`selisih_part`,
    d.`tagihan_service`,
    d.`pemasukan_service`,
    t.`status_kendaraan`,
    t.`status_pembayaran`
FROM `transaksi_servis` t
INNER JOIN `detail_service_kendaraan` d ON d.`id_transaksi` = t.`id_transaksi`
ORDER BY t.`tanggal_servis` DESC, t.`waktu_masuk` ASC, d.`urutan_service` ASC;

-- 4. VIEW: v_kinerja_mekanik (Analisa Pendapatan, Mobil & Jumlah Service per Mekanik)
DROP VIEW IF EXISTS `v_kinerja_mekanik`;
CREATE VIEW `v_kinerja_mekanik` AS
SELECT
    `nama_mekanik`,
    COUNT(*) AS `total_mobil_dikerjakan`,
    SUM(`jumlah_service`) AS `total_item_service`,
    SUM(`total_jasa`) AS `kontribusi_jasa`,
    SUM(`total_pemasukan_bengkel`) AS `kontribusi_pemasukan_bengkel`
FROM `transaksi_servis`
WHERE `status_kendaraan` = 'Selesai'
GROUP BY `nama_mekanik`
ORDER BY `total_mobil_dikerjakan` DESC;


-- ==============================================================================
-- DML: DATA AWAL / SAMPLE DATA RESMI LEGENDA BIMA MOTOR
-- Selaras dengan Aplikasi_Laporan_Bima_Motor.html (6 Kendaraan, 13 Item Service)
-- ==============================================================================

-- 1. Insert Profil Bengkel
INSERT INTO `profil_bengkel` (
    `id_profil`, `nama_bengkel`, `bidang_usaha`, `alamat`, `telepon`, `nama_owner`,
    `nama_bank`, `nomor_rekening`, `atas_nama_rekening`, `pengeluaran_default`, `catatan_bengkel`
) VALUES (
    1,
    'LEGENDA BIMA MOTOR',
    'Service perbaikan kenderaan',
    'Jln kalijamde - Lamnagsari - tambun Selatan',
    '0218251445',
    'LEGENDA BIMA MOTOR',
    'Bank Mandiri',
    '1560023250204',
    'PT Dutaraya Berjaya',
    0.00,
    'Pengeluaran bengkel diatur custom sesuai kebutuhan per kendaraan.'
);

-- 2. Insert Mekanik
INSERT INTO `mekanik` (`id_mekanik`, `kode_mekanik`, `nama_mekanik`, `no_hp`, `spesialisasi`, `persentase_komisi`) VALUES
(1, 'MEK-01', 'Agus', '0812-1111-2222', 'Spesialis Mesin & Tune Up', 30.00),
(2, 'MEK-02', 'Budi', '0813-2222-3333', 'Spesialis Rem & Kaki-Kaki', 30.00),
(3, 'MEK-03', 'Doni', '0856-3333-4444', 'Spesialis Kelistrikan & Suspensi', 30.00),
(4, 'MEK-04', 'Bambang', '0878-4444-5555', 'Spesialis AC Mobil & Transmisi', 30.00);

-- 3. Insert Pelanggan
INSERT INTO `pelanggan` (`id_pelanggan`, `kode_pelanggan`, `nama_pelanggan`, `no_hp`, `alamat`) VALUES
(1, 'CUST-001', 'Bpk. Hendra Wijaya', '081298765432', 'Tambun Selatan, Bekasi'),
(2, 'CUST-002', 'Ibu Ratna Kumala', '081387654321', 'Grand Wisata, Bekasi'),
(3, 'CUST-003', 'Bpk. Wijaya Kusuma', '081176543210', 'Lambangsari, Tambun Selatan'),
(4, 'CUST-004', 'Sdr. Dimas Prasetyo', '085665432109', 'Cikarang Barat, Bekasi'),
(5, 'CUST-005', 'Bpk. Anton Nugroho', '087854321098', 'Kalijambe, Tambun Selatan'),
(6, 'CUST-006', 'Ibu Melinda Sari', '082143210987', 'Mangunjaya, Tambun Selatan');

-- 4. Insert Kendaraan
INSERT INTO `kendaraan` (`id_kendaraan`, `no_polisi`, `id_pelanggan`, `merk_mobil`, `tipe_model`, `tahun_pembuatan`, `warna`, `odometer_terakhir_km`) VALUES
(1, 'B 1423 EKA', 1, 'Toyota', 'Avanza 1.3 G', 2018, 'Hitam Metalik', 78450),
(2, 'D 1892 AKU', 2, 'Honda', 'CR-V 2.0 Turbo', 2020, 'Putih Mutiara', 54200),
(3, 'B 2209 KZR', 3, 'Mitsubishi', 'Pajero Sport', 2019, 'Abu-abu Grey', 86100),
(4, 'F 1045 RT', 4, 'Suzuki', 'Ertiga GL', 2017, 'Silver Metalik', 104300),
(5, 'B 1158 SOT', 5, 'Toyota', 'Innova Reborn', 2021, 'Coklat Phantom', 92300),
(6, 'B 2981 JKL', 6, 'Daihatsu', 'Terios R', 2019, 'Putih', 68900);

-- 5. Insert Master Spareparts
INSERT INTO `spareparts` (`id_sparepart`, `kode_part`, `nama_part`, `kategori`, `satuan`, `harga_beli_modal`, `harga_jual`, `stok_saat_ini`, `min_stok`) VALUES
(1, 'OIL-TMO-1040', 'Oli Mesin TMO 10W-40 Synthetic (Galon 4L)', 'Pelumas Mesin', 'Galon', 278000.00, 360000.00, 15, 3),
(2, 'FLT-DENSO-AVZ', 'Filter Oli Original Toyota Denso Avanza/Xenia', 'Filter', 'Pcs', 28000.00, 45000.00, 24, 5),
(3, 'CHM-BRAKE-CLN', 'Cairan Cleaner / Karburator & Brake Cleaner', 'Chemical', 'Kaleng', 22000.00, 37500.00, 30, 6),
(4, 'BRK-CRV-FR', 'Kampas Rem Depan Honda CR-V Original Bendix', 'Sistem Rem', 'Set', 480000.00, 650000.00, 6, 2),
(5, 'BRK-DOT4-500', 'Minyak Rem DOT 4 Synthetic 500ml', 'Cairan Rem', 'Botol', 50000.00, 70000.00, 12, 4),
(6, 'OIL-MED-DSL', 'Oli Mesin Diesel Meditran SX 15W-40 (Galon 5L)', 'Pelumas Diesel', 'Galon', 510000.00, 680000.00, 10, 2),
(7, 'FLT-SOLAR-PAJ', 'Filter Solar Atas Bawah Pajero Sport Original', 'Filter', 'Set', 360000.00, 470000.00, 8, 2),
(8, 'SUS-TIEROD-ERT', 'Tierod End & Rack End Suzuki Ertiga (555 Japan)', 'Kaki-kaki', 'Set', 320000.00, 450000.00, 4, 1),
(9, 'SUS-LINK-STAB', 'Link Stabilizer Depan Kiri Kanan', 'Kaki-kaki', 'Pasang', 130000.00, 200000.00, 6, 2),
(10, 'AC-FLT-CABIN', 'Filter AC Kabin Karbon Original Toyota Innova', 'Filter AC', 'Pcs', 75000.00, 125000.00, 12, 3),
(11, 'AC-FREON-R134', 'Freon R134a Murni + Oli Kompresor ND-Oil 8', 'Chemical AC', 'Paket', 105000.00, 225000.00, 10, 2),
(12, 'ENG-BELT-TER', 'Fanbelt / Vanbelt Ribbed Daihatsu Terios Bando', 'Belt Mesin', 'Pcs', 115000.00, 180000.00, 8, 2),
(13, 'ENG-COOLANT-PR', 'Air Radiator / Coolant Prestone Hijau 4L', 'Pendingin', 'Galon', 95000.00, 140000.00, 14, 4);

-- 6. Insert 6 Header Transaksi Servis Kendaraan
-- Nilai total_jasa, total_jual_part, total_modal_part, deskripsi_servis, dan jumlah_service
-- akan disinkronkan otomatis saat detail_service_kendaraan di-insert di langkah 7.
INSERT INTO `transaksi_servis` (
    `id_transaksi`, `no_invoice`, `tanggal_servis`, `waktu_masuk`, `waktu_selesai`,
    `id_kendaraan`, `no_polisi`, `tipe_mobil`, `id_pelanggan`, `nama_pelanggan`, `no_hp_pelanggan`, `odometer_km`,
    `id_mekanik`, `nama_mekanik`, `jumlah_service`, `deskripsi_servis`,
    `total_jasa`, `total_jual_part`, `total_modal_part`, `pengeluaran_bengkel`,
    `status_kendaraan`, `status_pembayaran`, `rekomendasi_servis_berikutnya`
) VALUES
(
    1, 'INV/LBM/B1423EKA/001', '2026-12-01', '08:30:00', '10:45:00',
    1, 'B 1423 EKA', 'Toyota Avanza 1.3 G', 1, 'Bpk. Hendra Wijaya', '081298765432', 78450,
    1, 'Agus', 3, '1. Tune Up Lengkap; 2. Ganti Oli Mesin & Filter Oli; 3. Pembersihan Rem 4 Roda',
    250000.00, 480000.00, 350000.00, 95000.00,
    'Selesai', 'LUNAS', '83.450 KM atau 01 Mar 2027'
),
(
    2, 'INV/LBM/D1892AKU/002', '2026-12-01', '09:15:00', '11:30:00',
    2, 'D 1892 AKU', 'Honda CR-V 2.0 Turbo', 2, 'Ibu Ratna Kumala', '081387654321', 54200,
    2, 'Budi', 2, '1. Ganti Kampas Rem Depan; 2. Servis Rem 4 Roda & Bleeding Minyak Rem',
    300000.00, 850000.00, 620000.00, 105000.00,
    'Selesai', 'LUNAS', '60.000 KM atau 01 Jun 2027'
),
(
    3, 'INV/LBM/B2209KZR/003', '2026-12-01', '10:00:00', '11:45:00',
    3, 'B 2209 KZR', 'Mitsubishi Pajero Sport', 3, 'Bpk. Wijaya Kusuma', '081176543210', 86100,
    1, 'Agus', 2, '1. Ganti Oli Mesin Diesel; 2. Ganti Filter Solar Atas & Bawah',
    200000.00, 1150000.00, 870000.00, 70000.00,
    'Selesai', 'LUNAS', '91.000 KM atau 01 Mar 2027'
),
(
    4, 'INV/LBM/F1045RT/004', '2026-12-01', '11:10:00', '13:30:00',
    4, 'F 1045 RT', 'Suzuki Ertiga GL', 4, 'Sdr. Dimas Prasetyo', '085665432109', 104300,
    3, 'Doni', 2, '1. Perbaikan Kaki-kaki: Ganti Tierod End; 2. Ganti Link Stabilizer Kiri Kanan',
    350000.00, 650000.00, 450000.00, 125000.00,
    'Selesai', 'LUNAS', '114.000 KM atau 01 Des 2027'
),
(
    5, 'INV/LBM/B1158SOT/005', '2026-12-01', '13:00:00', '15:15:00',
    5, 'B 1158 SOT', 'Toyota Innova Reborn', 5, 'Bpk. Anton Nugroho', '087854321098', 92300,
    4, 'Bambang', 2, '1. Servis AC Berkala + Flushing Freon; 2. Ganti Filter Kabin & Pembersihan Blower',
    400000.00, 350000.00, 180000.00, 155000.00,
    'Selesai', 'LUNAS', '97.300 KM atau 01 Jun 2027'
),
(
    6, 'INV/LBM/B2981JKL/006', '2026-12-01', '14:20:00', '16:00:00',
    6, 'B 2981 JKL', 'Daihatsu Terios R', 6, 'Ibu Melinda Sari', '082143210987', 68900,
    2, 'Budi', 2, '1. Ganti Vanbelt Mesin; 2. Kuras Radiator & Ganti Coolant',
    200000.00, 320000.00, 210000.00, 75000.00,
    'Selesai', 'LUNAS', '75.000 KM atau 01 Mar 2027'
);

-- 7. Insert Detail Service per Kendaraan (Multi-Service dengan Jasa & Part Terpisah)
INSERT INTO `detail_service_kendaraan` (
    `id_detail_service`, `id_transaksi`, `urutan_service`, `deskripsi_servis`,
    `biaya_jasa`, `harga_jual_part`, `harga_beli_part`
) VALUES
-- Transaksi 1: Toyota Avanza 1.3 G (3 Service)
(1, 1, 1, 'Tune Up Lengkap', 150000.00, 75000.00, 44000.00),
(2, 1, 2, 'Ganti Oli Mesin & Filter Oli', 50000.00, 405000.00, 306000.00),
(3, 1, 3, 'Pembersihan Rem 4 Roda', 50000.00, 0.00, 0.00),

-- Transaksi 2: Honda CR-V 2.0 Turbo (2 Service)
(4, 2, 1, 'Ganti Kampas Rem Depan', 150000.00, 650000.00, 480000.00),
(5, 2, 2, 'Servis Rem 4 Roda & Bleeding Minyak Rem', 150000.00, 200000.00, 140000.00),

-- Transaksi 3: Mitsubishi Pajero Sport (2 Service)
(6, 3, 1, 'Ganti Oli Mesin Diesel', 100000.00, 680000.00, 510000.00),
(7, 3, 2, 'Ganti Filter Solar Atas & Bawah', 100000.00, 470000.00, 360000.00),

-- Transaksi 4: Suzuki Ertiga GL (2 Service)
(8, 4, 1, 'Perbaikan Kaki-kaki: Ganti Tierod End', 250000.00, 450000.00, 320000.00),
(9, 4, 2, 'Ganti Link Stabilizer Kiri Kanan', 100000.00, 200000.00, 130000.00),

-- Transaksi 5: Toyota Innova Reborn (2 Service)
(10, 5, 1, 'Servis AC Berkala + Flushing Freon', 250000.00, 225000.00, 105000.00),
(11, 5, 2, 'Ganti Filter Kabin & Pembersihan Blower', 150000.00, 125000.00, 75000.00),

-- Transaksi 6: Daihatsu Terios R (2 Service)
(12, 6, 1, 'Ganti Vanbelt Mesin', 100000.00, 180000.00, 115000.00),
(13, 6, 2, 'Kuras Radiator & Ganti Coolant', 100000.00, 140000.00, 95000.00);

-- 8. Insert Detail Jasa Servis (Terhubung ke masing-masing id_detail_service)
INSERT INTO `detail_jasa_servis` (`id_transaksi`, `id_detail_service`, `nama_pekerjaan`, `qty`, `satuan`, `harga_satuan`, `subtotal_jasa`) VALUES
(1, 1, 'Tune Up Lengkap', 1, 'Jasa', 150000.00, 150000.00),
(1, 2, 'Ganti Oli Mesin & Filter Oli', 1, 'Jasa', 50000.00, 50000.00),
(1, 3, 'Pembersihan Rem 4 Roda', 1, 'Jasa', 50000.00, 50000.00),
(2, 4, 'Ganti Kampas Rem Depan', 1, 'Jasa', 150000.00, 150000.00),
(2, 5, 'Servis Rem 4 Roda & Bleeding Minyak Rem', 1, 'Jasa', 150000.00, 150000.00),
(3, 6, 'Ganti Oli Mesin Diesel', 1, 'Jasa', 100000.00, 100000.00),
(3, 7, 'Ganti Filter Solar Atas & Bawah', 1, 'Jasa', 100000.00, 100000.00),
(4, 8, 'Perbaikan Kaki-kaki: Ganti Tierod End', 1, 'Jasa', 250000.00, 250000.00),
(4, 9, 'Ganti Link Stabilizer Kiri Kanan', 1, 'Jasa', 100000.00, 100000.00),
(5, 10, 'Servis AC Berkala + Flushing Freon', 1, 'Jasa', 250000.00, 250000.00),
(5, 11, 'Ganti Filter Kabin & Pembersihan Blower', 1, 'Jasa', 150000.00, 150000.00),
(6, 12, 'Ganti Vanbelt Mesin', 1, 'Jasa', 100000.00, 100000.00),
(6, 13, 'Kuras Radiator & Ganti Coolant', 1, 'Jasa', 100000.00, 100000.00);

-- 9. Insert Detail Spareparts per Transaksi & per Service
INSERT INTO `detail_sparepart_servis` (
    `id_transaksi`, `id_detail_service`, `id_sparepart`, `nama_part`, `qty`, `satuan`,
    `harga_beli_satuan`, `harga_jual_satuan`, `total_modal`, `total_jual`, `selisih_part`
) VALUES
-- Transaksi 1 (Avanza)
(1, 1, 3, 'Cairan Cleaner / Karburator & Brake Cleaner', 2, 'Kaleng', 22000.00, 37500.00, 44000.00, 75000.00, 31000.00),
(1, 2, 1, 'Oli Mesin TMO 10W-40 Synthetic (Galon 4L)', 1, 'Galon', 278000.00, 360000.00, 278000.00, 360000.00, 82000.00),
(1, 2, 2, 'Filter Oli Original Toyota Denso Avanza', 1, 'Pcs', 28000.00, 45000.00, 28000.00, 45000.00, 17000.00),

-- Transaksi 2 (CR-V)
(2, 4, 4, 'Kampas Rem Depan Honda CR-V Original Bendix', 1, 'Set', 480000.00, 650000.00, 480000.00, 650000.00, 170000.00),
(2, 5, 5, 'Minyak Rem DOT 4 Synthetic 500ml', 2, 'Botol', 50000.00, 70000.00, 100000.00, 140000.00, 40000.00),
(2, 5, 3, 'Brake Cleaner Aerosol', 2, 'Kaleng', 20000.00, 30000.00, 40000.00, 60000.00, 20000.00),

-- Transaksi 3 (Pajero)
(3, 6, 6, 'Oli Mesin Diesel Meditran SX 15W-40', 1, 'Galon 5L', 510000.00, 680000.00, 510000.00, 680000.00, 170000.00),
(3, 7, 7, 'Filter Solar Atas Bawah Pajero Sport', 1, 'Set', 360000.00, 470000.00, 360000.00, 470000.00, 110000.00),

-- Transaksi 4 (Ertiga)
(4, 8, 8, 'Tierod End & Rack End Suzuki Ertiga 555', 1, 'Set', 320000.00, 450000.00, 320000.00, 450000.00, 130000.00),
(4, 9, 9, 'Link Stabilizer Depan Kiri Kanan', 1, 'Pasang', 130000.00, 200000.00, 130000.00, 200000.00, 70000.00),

-- Transaksi 5 (Innova Reborn)
(5, 10, 11, 'Freon R134a Murni + Oli Kompresor ND-Oil 8', 1, 'Paket', 105000.00, 225000.00, 105000.00, 225000.00, 120000.00),
(5, 11, 10, 'Filter AC Kabin Karbon Original Innova', 1, 'Pcs', 75000.00, 125000.00, 75000.00, 125000.00, 50000.00),

-- Transaksi 6 (Terios)
(6, 12, 12, 'Fanbelt / Vanbelt Ribbed Daihatsu Terios', 1, 'Pcs', 115000.00, 180000.00, 115000.00, 180000.00, 65000.00),
(6, 13, 13, 'Air Radiator Coolant Prestone Hijau 4L', 1, 'Galon', 95000.00, 140000.00, 95000.00, 140000.00, 45000.00);

-- ==============================================================================
-- CONTOH QUERY ANALISA OPERASIONAL & MULTI-SERVICE PER KENDARAAN
-- ==============================================================================

-- 1. Rekap Laporan Keuangan Harian
-- SELECT * FROM v_laporan_harian_bengkel;

-- 2. Rekap Total per Kendaraan (Lengkap Jumlah Service, Jam Masuk & Selesai)
-- SELECT no_invoice, jam_masuk, jam_selesai, no_polisi, tipe_mobil, jumlah_service,
--        total_jasa, total_jual_part, total_modal_part, selisih_part,
--        total_pemasukan_bengkel, pengeluaran_bengkel, keuntungan_bersih
-- FROM v_rekap_per_kendaraan;

-- 3. Rincian Terpisah per Service (#1, #2, dst.) untuk Setiap Kendaraan
-- SELECT no_invoice, no_polisi, tipe_mobil, service_ke, deskripsi_servis,
--        biaya_jasa, harga_jual_part, harga_beli_part, selisih_part, pemasukan_service
-- FROM v_rincian_service_per_kendaraan;

-- 4. Rekap Performa Mekanik
-- SELECT * FROM v_kinerja_mekanik;

-- 5. Contoh Menghapus 1 Item Service & Sinkron Otomatis Total Transaksi:
-- CALL sp_hapus_detail_service(3);

-- ==============================================================================
-- AKHIR DARI FILE bima_sql.sql
-- ==============================================================================
