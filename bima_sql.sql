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
-- DML: DATA PROFIL BENGKEL RESMI LEGENDA BIMA MOTOR
-- (Tanpa data transaksi / pelanggan / mekanik dummy - database siap pakai)
-- ==============================================================================

-- Insert Profil Bengkel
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
