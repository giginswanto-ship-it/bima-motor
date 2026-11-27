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

## 🔐 Sistem Penguncian Faktur & Otorisasi Seizin Owner Bengkel
Sesuai SOP operasional bengkel, setiap transaksi yang telah dikeluarkan dokumen resminya kepada pelanggan memiliki mekanisme keamanan ketat:
1. **Otomatis Tersimpan ke Database Saat Cetak / Kirim WA**:
   * Setiap kali tombol **`🖨️ Cetak / Print Invoice`** atau **`📱 Kirim via WhatsApp`** ditekan (baik pada faktur A4 maupun A5), seluruh data transaksi, nama pelanggan, mekanik, rincian pekerjaan, hingga item sparepart otomatis disimpan/diperbarui ke database (`localStorage` sinkron dengan `bima_sql.sql`).
2. **Status Faktur Menjadi TERKUNCI (`🔒 Terkunci`)**:
   * Setelah dicetak atau dikirim, status faktur seketika berubah menjadi **`🔒 Terkunci`**.
   * Semua tombol penambahan baris (`+ Tambah Baris`), penghapusan baris, pengeditan teks langsung di faktur, dan tombol ganti status lunas dinonaktifkan secara otomatis untuk mencegah manipulasi atau manipulasi nota kasir/faktur.
3. **Perubahan Hanya Dapat Dilakukan Seizin Owner Bengkel**:
   * Jika ada kesalahan pengetikan atau revisi pengerjaan setelah invoice dicetak/dikirim, staf/kasir **wajib meminta otorisasi dari Owner Bengkel**.
   * Tombol **`🔓 Izin Owner untuk Merubah`** di faktur dan **`🔓 Buka`** / **`✏️ Edit`** di dashboard akan memunculkan dialog pop-up otorisasi PIN.
   * **PIN Default Owner:** `1234` (Dapat diubah kapan saja secara langsung melalui tombol toolbar **`🔐 Ganti PIN Owner`** di Dashboard Laporan, Faktur A4, maupun Faktur A5).
   * Dialog otorisasi mencatat nama pemberi izin dan alasan perubahan untuk menjaga transparansi (*audit trail*), serta dilengkapi tautan cepat ganti PIN.
   * Setelah verifikasi PIN berhasil, dokumen masuk status **`🔓 Izin Owner`** dan dapat diedit kembali. Setelah dicetak atau disimpan ulang, sistem otomatis menguncinya kembali.
4. **Sinkronisasi Tab Real-Time**:
   * Buka faktur A4/A5 di tab terpisah; begitu dicetak atau diubah statusnya, Dashboard Laporan Harian di tab lain akan langsung mendeteksi event dan memperbarui status faktur serta kartu KPI secara instan (*real-time storage event listener*).
5. **Keamanan di Level Database MySQL (`bima_sql.sql`)**:
   * **Trigger Keamanan (`trg_sebelum_update_transaksi` & `trg_sebelum_delete_transaksi`)**: Menolak operasi UPDATE atau DELETE terhadap transaksi berstatus `TERKUNCI` dengan error code `SQLSTATE '45000'`, kecuali jika status telah diizinkan menjadi `DIBUKA_IZIN_OWNER`.
   * **Stored Procedures**:
     * `sp_kunci_transaksi_setelah_cetak(p_id_transaksi, p_aksi_kunci)`: Mengunci faktur saat dicetak/dikirim.
     * `sp_buka_kunci_izin_owner(p_id_transaksi, p_pin_owner_input, p_nama_owner, p_alasan_perubahan)`: Memvalidasi PIN owner dan membuka proteksi transaksi.

---

## 🚀 Fitur & Komponen Berkas

### 1. Aplikasi Dashboard Laporan Harian (`Aplikasi_Laporan_Bima_Motor.html`)
* Pencatatan servis kendaraan harian lengkap dengan **Waktu Masuk** dan **Waktu Selesai**.
* Kolom tunggal **Pengeluaran Bengkel (Custom)** fleksibel sesuai kebutuhan tiap pengerjaan.
* **Integrasi WhatsApp Customer**: Simpan nomor WhatsApp customer dan kirim invoice resmi 1-klik langsung via WhatsApp (`📱 WA`).
* **Ringkasan KPI Real-Time**: Mobil Dilayani, Tagihan Customer (Kasir), Total Pemasukan Bengkel, Total Pengeluaran, Keuntungan Bersih, dan Margin Profit.
* **Badges Penguncian Faktur**: Menampilkan badge `🔒 Terkunci`, `🔓 Izin Owner`, dan `📝 Draft`.
* **Proteksi Aksi Kasir**: Mengedit, menghapus, atau merubah status pembayaran mobil terkunci dicegat dengan modal otorisasi PIN Owner Bengkel.
* **Pengaturan Bengkel (`⚙️ Pengaturan`)**: Pengaturan data bengkel serta **PIN Otorisasi Owner Bengkel** (default: `1234`).
* Ekspor data ke berkas CSV dan cadangan JSON.

### 2. Invoice Kertas A4 Rangkap 2 (`Invoice_Customer_A4_Rangkap.html`)
* Dirancang khusus untuk kertas A4 (dapat dicetak / disimpan sebagai PDF).
* Menampilkan dua lembar sekaligus dalam 1 halaman:
  * **Lembar 1 (Kiri/Atas)**: `LEMBAR 1: UNTUK CUSTOMER (ASLI)`
  * **Garis Pemisah**: `✂ POTONG / GUNTING DI SINI ✂`
  * **Lembar 2 (Kanan/Bawah)**: `LEMBAR 2: UNTUK FILE / ARSIP BENGKEL`
* Fitur *live-sync* otomatis: pengeditan teks pada Lembar 1 langsung menyalin ke Lembar 2.
* Tombol **`💾 Simpan ke Database`** dan **`🔓 Izin Owner untuk Merubah`** di *toolbar* atas.
* **Auto-Lock on Print/WA**: Tombol `🖨️ Cetak / Print Invoice` dan `📱 Kirim via WhatsApp` otomatis menyimpan perubahan rincian servis ke database dan mengunci faktur.
* Banner peringatan visual ketika faktur dalam keadaan terkunci (`🔒 FAKTUR INI TELAH DICETAK & TERKUNCI DI DATABASE`).
* Dukungan pergantian tata letak: Mode Kiri-Kanan (A4 Landscape) & Mode Atas-Bawah (A4 Portrait).

### 3. Invoice Kertas A5 Tunggal (`Invoice_Customer_A5.html`)
* Faktur format A5 siap cetak dengan kop resmi 4 baris bengkel dan nomor rekening Bank Mandiri PT Dutaraya Berjaya.
* Dilengkapi fungsi penulisan angka terbilang rupiah otomatis, tombol simpan database, tombol izin owner PIN, dan tombol kirim WhatsApp.
* **Auto-Lock on Print/WA**: Otomatis menyimpan dan mengunci dokumen saat dicetak atau dikirim.

### 4. Database SQL Relasional (`bima_sql.sql`)
* Skema database `bima_sql` untuk MySQL / MariaDB.
* Tabel terstruktur: `profil_bengkel` (dengan `pin_owner`), `mekanik`, `pelanggan`, `kendaraan`, `spareparts`, `transaksi_servis` (dengan `is_locked`, `status_kunci`, dll.), `detail_jasa_servis`, `detail_sparepart_servis`.
* Dilengkapi database triggers:
  * `trg_sebelum_insert_transaksi` & `trg_sebelum_update_transaksi`: Mengunci kebenaran formula keuangan dan menolak revisi data terkunci tanpa izin owner (`SQLSTATE 45000`).
  * `trg_sebelum_delete_transaksi`: Menolak penghapusan transaksi terkunci.
* Stored procedures: `sp_kunci_transaksi_setelah_cetak` dan `sp_buka_kunci_izin_owner`.
* Views laporan:
  * `v_laporan_harian_bengkel`: Rekapitulasi omzet kasir, pemasukan, pengeluaran custom, total faktur terkunci, dan laba per hari.
  * `v_rekap_per_kendaraan`: Rincian per mobil, jam masuk/selesai, nomor WhatsApp customer, status kunci, dan aksi penguncian.
  * `v_kinerja_mekanik`: Kontribusi pengerjaan dan pendapatan tiap mekanik.
* Data sampel 6 mobil riil (Avanza, CR-V, Pajero Sport, Ertiga, Innova Reborn, Terios) lengkap dengan status penguncian faktur.

### 5. Laporan Spreadsheet Excel & CSV
* `Laporan_Harian_LEGENDA_BIMA_MOTOR.xlsx`: File spreadsheet Excel dengan formula aktif (`SUM`, `IF`, margin persentase), kartu ringkasan KPI, dan format mata uang rupiah.
* `Template_Laporan_Harian_LEGENDA_BIMA_MOTOR.csv`: Berkas CSV untuk impor/ekspor data transaksi.
