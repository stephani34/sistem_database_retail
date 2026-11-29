# sistem_database_retail
# Arsitektur Sistem Basis Data Ritel Multi-Cabang (MySQL)

Perancangan sistem basis data relasional terpusat untuk mengelola operasional 1 Gudang Pusat (Distribution Center) dan 4 cabang toko ritel

## Fitur Utama & Otomasi Backend
- **25 Tabel Relasional:** Mencakup manajemen inventaris, penjualan POS, mutasi stok antar-cabang, utang *supplier*, absensi pegawai, hingga pencatatan kas.
- **12 Database Triggers Otomatis:**
  - Pengajuan *restock* otomatis saat stok rak menyentuh batas minimal.
  - Kalkulasi diskon kupon promo dan poin loyalitas member (0,5%) secara otomatis.
  - Pembaruan saldo kas otomatis berdasarkan metode pembayaran (Tunai/Non-tunai).
  - Pencatatan *audit log* otomatis untuk setiap perubahan harga jual dan barang rusak.

## Teknologi yang Digunakan
- MySQL (DDL, DML, Triggers, Analytical Queries)
