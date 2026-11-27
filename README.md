# LEGENDA BIMA MOTOR - Sistem Manajemen Bengkel Mobil & Keuangan Harian

Aplikasi dan sistem pelaporan operasional bengkel mobil **LEGENDA BIMA MOTOR**:
- **Bidang Usaha:** Service perbaikan kenderaan
- **Alamat:** Jln kalijamde - Lamnagsari - tambun Selatan
- **Telepon:** 0218251445
- **Rekening Pembayaran:** Bank Mandiri `1560023250204` a/n PT Dutaraya Berjaya

---

## 📌 Ketentuan Formula Keuangan Bengkel
1. **Tagihan Customer (Kasir)** = Biaya Jasa Servis + Total Harga Jual Spareparts
2. **Selisih Sparepart (Laba Part)** = Total Harga Jual Sparepart - Total Harga Beli (Modal Toko)
3. **Pemasukan Bengkel** = Biaya Jasa Servis + Selisih Sparepart
4. **Pengeluaran Bengkel** = Pengeluaran Custom Sesuai Kebutuhan (tidak dibagi upah mekanik / bahan)
5. **Keuntungan Bersih Bengkel** = Pemasukan Bengkel - Pengeluaran Bengkel
6. **Margin Keuntungan (%)** = (Keuntungan Bersih / Pemasukan Bengkel) × 100%

---

## 🚀 Fitur & Komponen Berkas

### 1. Aplikasi Dashboard Laporan Harian (`Aplikasi_Laporan_Bima_Motor.html`)
* Pencatatan servis kendaraan harian lengkap dengan **Waktu Masuk** dan **Waktu Selesai**.
* Kolom tunggal **Pengeluaran Bengkel (Custom)** fleksibel sesuai kebutuhan tiap pengerjaan.
* **Integrasi WhatsApp Customer**: Simpan nomor WhatsApp customer dan kirim invoice resmi 1-klik langsung via WhatsApp (`📱 WA`).
* **Ringkasan KPI Real-Time**: Mobil Dilayani, Tagihan Customer (Kasir), Total Pemasukan Bengkel, Total Pengeluaran, Keuntungan Bersih, dan Margin Profit.
* **Pengaturan Bengkel (`⚙️ Pengaturan`)**: Ubah nama, slogan, alamat, telepon, dan pimpinan bengkel yang tersimpan di browser `localStorage`.
* Ekspor data ke berkas CSV dan cadangan JSON.

### 2. Invoice Kertas A4 Rangkap 2 (`Invoice_Customer_A4_Rangkap.html`)
* Dirancang khusus untuk kertas A4 (dapat dicetak / disimpan sebagai PDF).
* Menampilkan dua lembar sekaligus dalam 1 halaman:
  * **Lembar 1 (Kiri/Atas)**: `LEMBAR 1: UNTUK CUSTOMER (ASLI)`
  * **Garis Pemisah**: `✂ POTONG / GUNTING DI SINI ✂`
  * **Lembar 2 (Kanan/Bawah)**: `LEMBAR 2: UNTUK FILE / ARSIP BENGKEL`
* Fitur *live-sync* otomatis: pengeditan teks pada Lembar 1 langsung menyalin ke Lembar 2.
* Tombol **`📱 Kirim via WhatsApp`** untuk mengirimkan notifikasi rincian tagihan faktur ke HP pelanggan.
* Dukungan pergantian tata letak: Mode Kiri-Kanan (A4 Landscape) & Mode Atas-Bawah (A4 Portrait).

### 3. Invoice Kertas A5 Tunggal (`Invoice_Customer_A5.html`)
* Faktur format A5 siap cetak dengan kop resmi 4 baris bengkel dan nomor rekening Bank Mandiri PT Dutaraya Berjaya.
* Dilengkapi fungsi penulisan angka terbilang rupiah otomatis dan tombol kirim WhatsApp.

### 4. Database SQL Relasional (`bima_sql.sql`)
* Skema database `bima_sql` untuk MySQL / MariaDB.
* Tabel terstruktur: `profil_bengkel`, `mekanik`, `pelanggan`, `kendaraan`, `spareparts`, `transaksi_servis`, `detail_jasa_servis`, `detail_sparepart_servis`.
* Dilengkapi database triggers (`trg_sebelum_insert_transaksi` & `trg_sebelum_update_transaksi`) untuk mengunci kebenaran formula pemasukan & laba secara otomatis.
* Views laporan:
  * `v_laporan_harian_bengkel`: Rekapitulasi omzet kasir, pemasukan, pengeluaran custom, dan laba per hari.
  * `v_rekap_per_kendaraan`: Rincian per mobil, jam masuk/selesai, dan nomor WhatsApp customer.
  * `v_kinerja_mekanik`: Kontribusi pengerjaan dan pendapatan tiap mekanik.
* Data sampel 6 mobil riil (Avanza, CR-V, Pajero Sport, Ertiga, Innova Reborn, Terios).

### 5. Laporan Spreadsheet Excel & CSV
* `Laporan_Harian_LEGENDA_BIMA_MOTOR.xlsx`: File spreadsheet Excel dengan formula aktif (`SUM`, `IF`, margin persentase), kartu ringkasan KPI, dan format mata uang rupiah.
* `Template_Laporan_Harian_LEGENDA_BIMA_MOTOR.csv`: Berkas CSV untuk impor/ekspor data transaksi.
