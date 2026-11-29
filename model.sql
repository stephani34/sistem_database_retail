CREATE DATABASE toko_retail_db;
USE toko_retail_db;

CREATE TABLE toko (
    id_toko INT AUTO_INCREMENT PRIMARY KEY,
    nama_toko VARCHAR(100) NOT NULL,
    tipe_toko ENUM('DC', 'Express', 'Reguler') NOT NULL,
    alamat TEXT NOT NULL
);

CREATE TABLE kategori_barang (
    id_kategori INT AUTO_INCREMENT PRIMARY KEY,
    nama_kategori VARCHAR(100) NOT NULL
);

CREATE TABLE supplier (
    id_supplier INT AUTO_INCREMENT PRIMARY KEY,
    nama_supplier VARCHAR(100) NOT NULL,
    kontak_pt VARCHAR(50) NOT NULL
);

CREATE TABLE tipe_penyimpanan (
    id_tipe INT PRIMARY KEY AUTO_INCREMENT,
    nama_tipe VARCHAR(50) NOT NULL,
    suhu_standar_celcius DECIMAL(5,2) 
);

CREATE TABLE metode_pembayaran (
    id_metode INT AUTO_INCREMENT PRIMARY KEY,
    nama_metode VARCHAR(50) NOT NULL
);

CREATE TABLE pelanggan (
    id_pelanggan VARCHAR(10) PRIMARY KEY,
    nama_pelanggan VARCHAR(100) NOT NULL,
    no_hp VARCHAR(15) NOT NULL,
    total_poin_tersimpan DECIMAL(10,2) DEFAULT 0.00
);

CREATE TABLE kupon_promo (
    id_kupon VARCHAR(20) PRIMARY KEY,
    nama_promo VARCHAR(100) NOT NULL,
    tipe_potongan ENUM('NOMINAL', 'PERSENTASE') NOT NULL,
    potongan_harga DECIMAL(12,2) NOT NULL,
    minimal_pembelian DECIMAL(12,2) DEFAULT 0.00,
    tanggal_kadaluarsa DATE NOT NULL
);

CREATE TABLE pegawai (
    id_pegawai VARCHAR(10) PRIMARY KEY,
    nama_pegawai VARCHAR(100) NOT NULL,
    no_hp VARCHAR(15) NOT NULL,
    status_jabatan ENUM('Manager Pusat', 'Manager Toko', 'Manager Gudang', 'Operasional Gudang', 'Staf Toko') NOT NULL,
    id_toko INT NOT NULL,
    tanggal_mulai_tugas DATE NOT NULL,
    status_aktif TINYINT(1) DEFAULT 1,
    FOREIGN KEY (id_toko) REFERENCES toko(id_toko)
);

CREATE TABLE akun_kas_keuangan (
    id_kas INT AUTO_INCREMENT PRIMARY KEY,
    id_toko INT DEFAULT NULL,
    nama_akun_kas VARCHAR(100) NOT NULL,
    saldo_saat_ini DECIMAL(15,2) DEFAULT 0.00,
    INDEX (id_toko)
);

CREATE TABLE kontrak_suplier_dc (
    id_kontrak INT AUTO_INCREMENT PRIMARY KEY,
    id_supplier INT NOT NULL,
    hari_pengiriman_rutin VARCHAR(20) NOT NULL,
    waktu_estimasi_kedatangan TIME,
    FOREIGN KEY (id_supplier) REFERENCES supplier(id_supplier)
);

CREATE TABLE barang (
    id_barang VARCHAR(20) PRIMARY KEY,
    nama_brand_produk VARCHAR(150) NOT NULL,
    varian_rasa_aroma VARCHAR(100) DEFAULT 'Original',
    netto_ukuran VARCHAR(30) NOT NULL,
    tipe_kemasan VARCHAR(50) NOT NULL,
    id_kategori INT NOT NULL,
    id_supplier_utama INT NOT NULL,
    id_tipe INT,
    FOREIGN KEY (id_kategori) REFERENCES kategori_barang(id_kategori),
    FOREIGN KEY (id_supplier_utama) REFERENCES supplier(id_supplier),
    FOREIGN KEY (id_tipe) REFERENCES tipe_penyimpanan(id_tipe)
);

CREATE TABLE stok_lokasi (
    id_toko INT NOT NULL,
    id_barang VARCHAR(20) NOT NULL,
    stok_display_rak INT DEFAULT 0,
    batas_stok_minimal INT NOT NULL,
    batas_stok_maksimal INT NOT NULL,
    PRIMARY KEY (id_toko, id_barang),
    FOREIGN KEY (id_toko) REFERENCES toko(id_toko),
    FOREIGN KEY (id_barang) REFERENCES barang(id_barang)
);

CREATE TABLE master_harga_pusat (
    id_barang VARCHAR(20) NOT NULL,
    harga_modal_beli DECIMAL(12,2) NOT NULL,
    harga_jual_express DECIMAL(12,2) NOT NULL,
    harga_jual_reguler DECIMAL(12,2) NOT NULL,
    status_disetujui ENUM('Draft', 'Approved') DEFAULT 'Draft',
    id_manager_pusat VARCHAR(10),
    PRIMARY KEY (id_barang),
    FOREIGN KEY (id_barang) REFERENCES barang(id_barang),
    FOREIGN KEY (id_manager_pusat) REFERENCES pegawai(id_pegawai)
);

CREATE TABLE penerimaan_barang_dc (
    id_penerimaan INT AUTO_INCREMENT PRIMARY KEY,
    id_supplier INT NOT NULL,
    tgl_terima TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_nilai_pembelian DECIMAL(15,2) NOT NULL, 
    status_pembayaran ENUM('Cash Direct', 'Kredit/Utang') NOT NULL,
    id_petugas_dc VARCHAR(10) NOT NULL,
    FOREIGN KEY (id_supplier) REFERENCES supplier(id_supplier),
    FOREIGN KEY (id_petugas_dc) REFERENCES pegawai(id_pegawai)
);

CREATE TABLE detail_penerimaan_dc (
    id_penerimaan INT NOT NULL,
    id_barang VARCHAR(20) NOT NULL,
    jumlah_masuk INT NOT NULL,
    harga_modal_saat_ini DECIMAL(12,2) NOT NULL, 
    PRIMARY KEY (id_penerimaan, id_barang),
    FOREIGN KEY (id_penerimaan) REFERENCES penerimaan_barang_dc(id_penerimaan),
    FOREIGN KEY (id_barang) REFERENCES barang(id_barang)
);

CREATE TABLE hutang_supplier (
    id_hutang INT AUTO_INCREMENT PRIMARY KEY,
    id_supplier INT NOT NULL,
    tanggal_hutang DATE NOT NULL,
    jatuh_tempo DATE NOT NULL,
    jumlah_hutang DECIMAL(12,2) NOT NULL,
    status_lunas ENUM('Belum Lunas', 'Lunas') DEFAULT 'Belum Lunas',
    FOREIGN KEY (id_supplier) REFERENCES supplier(id_supplier)
);

CREATE TABLE mutasi_barang (
    id_mutasi INT AUTO_INCREMENT PRIMARY KEY,
    id_barang VARCHAR(20) NOT NULL,
    id_toko_asal INT NOT NULL,  
    id_toko_tujuan INT NOT NULL, 
    jumlah_mutasi INT NOT NULL,
    waktu_mutasi TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_barang) REFERENCES barang(id_barang)
);

CREATE TABLE pengajuan_restock (
    id_pengajuan INT AUTO_INCREMENT PRIMARY KEY,
    id_toko INT NOT NULL,
    id_manager_toko VARCHAR(10) NOT NULL,
    tgl_pengajuan DATETIME NOT NULL,
    tipe_pengajuan ENUM('Rutin', 'Darurat') DEFAULT 'Rutin',
    status_persetujuan_pusat ENUM('Pending', 'Disetujui', 'Ditolak') DEFAULT 'Pending',
    id_manager_pusat VARCHAR(10) DEFAULT NULL,
    FOREIGN KEY (id_toko) REFERENCES toko(id_toko),
    FOREIGN KEY (id_manager_toko) REFERENCES pegawai(id_pegawai),
    FOREIGN KEY (id_manager_pusat) REFERENCES pegawai(id_pegawai)
);

CREATE TABLE detail_pengajuan_restock (
    id_pengajuan INT NOT NULL,
    id_barang VARCHAR(20) NOT NULL,
    jumlah_minta INT NOT NULL,
    PRIMARY KEY (id_pengajuan, id_barang),
    FOREIGN KEY (id_pengajuan) REFERENCES pengajuan_restock(id_pengajuan),
    FOREIGN KEY (id_barang) REFERENCES barang(id_barang)
);

CREATE TABLE penjualan (
    id_penjualan VARCHAR(30) PRIMARY KEY,
    id_toko INT NOT NULL,
    id_kasir VARCHAR(10) NOT NULL,
    id_pelanggan VARCHAR(10) DEFAULT NULL,
    tgl_transaksi TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    id_metode INT NOT NULL,
    total_belanja_kotor DECIMAL(12,2) NOT NULL,
    total_potongan_diskon DECIMAL(12,2) DEFAULT 0.00,
    total_bayar_bersih DECIMAL(12,2) NOT NULL,
    poin_didapat DECIMAL(10,2) DEFAULT 0.00,
    id_kupon VARCHAR(20) DEFAULT NULL,
    FOREIGN KEY (id_kupon) REFERENCES kupon_promo(id_kupon),
    FOREIGN KEY (id_toko) REFERENCES toko(id_toko),
    FOREIGN KEY (id_kasir) REFERENCES pegawai(id_pegawai),
    FOREIGN KEY (id_pelanggan) REFERENCES pelanggan(id_pelanggan),
    FOREIGN KEY (id_metode) REFERENCES metode_pembayaran(id_metode)
);

CREATE TABLE detail_penjualan (
    id_penjualan VARCHAR(30) NOT NULL,
    id_barang VARCHAR(20) NOT NULL,
    jumlah_beli INT NOT NULL,
    harga_satuan_jual DECIMAL(12,2) NOT NULL,
    PRIMARY KEY (id_penjualan, id_barang),
    FOREIGN KEY (id_penjualan) REFERENCES penjualan(id_penjualan),
    FOREIGN KEY (id_barang) REFERENCES barang(id_barang)
);

CREATE TABLE log_barang_bermasalah (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    tanggal_ditemukan TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    id_toko INT NOT NULL,
    id_barang VARCHAR(20) NOT NULL,
    jumlah_rusak INT NOT NULL,
    kategori_masalah ENUM('Kaldaluarsa', 'Kelalaian Toko', 'Cacat Pengiriman') NOT NULL,
    penanggung_jawab ENUM('Supplier', 'Toko') NOT NULL,
    catatan TEXT,
    FOREIGN KEY (id_toko) REFERENCES toko(id_toko),
    FOREIGN KEY (id_barang) REFERENCES barang(id_barang)
);

CREATE TABLE setoran_toko_ke_pusat (
    id_setoran INT AUTO_INCREMENT PRIMARY KEY,
    id_toko INT NOT NULL,
    tgl_pengajuan TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    jumlah_setoran DECIMAL(15,2) NOT NULL,
    metode_setoran ENUM('Cash', 'Transfer Bank') NOT NULL,
    status_verifikasi ENUM('Pending', 'Approved', 'Rejected') DEFAULT 'Pending',
    tgl_verifikasi TIMESTAMP NULL ON UPDATE CURRENT_TIMESTAMP,
    id_manager_pusat VARCHAR(10) NULL,
    catatan TEXT,
    FOREIGN KEY (id_toko) REFERENCES toko(id_toko),
    FOREIGN KEY (id_manager_pusat) REFERENCES pegawai(id_pegawai)
);

CREATE TABLE absensi_pegawai (
    id_absensi INT AUTO_INCREMENT PRIMARY KEY,
    id_pegawai VARCHAR(10) NOT NULL,
    tanggal DATE NOT NULL,
    jam_masuk TIME NOT NULL,
    jam_keluar TIME,
    status_kehadiran ENUM('Hadir', 'Sakit', 'Izin', 'Alpa') NOT NULL DEFAULT 'Hadir',
    keterangan VARCHAR(255),
    FOREIGN KEY (id_pegawai) REFERENCES pegawai(id_pegawai) ON DELETE RESTRICT
);

CREATE TABLE log_perubahan_harga (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    id_barang VARCHAR(20) NOT NULL,
    harga_modal_lama DECIMAL(12,2) NOT NULL,
    harga_modal_baru DECIMAL(12,2) NOT NULL,
    harga_express_lama DECIMAL(12,2) NOT NULL,
    harga_express_baru DECIMAL(12,2) NOT NULL,
    harga_reguler_lama DECIMAL(12,2) NOT NULL,
    harga_reguler_baru DECIMAL(12,2) NOT NULL,
    waktu_perubahan TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    id_petugas_perubah VARCHAR(10),
    FOREIGN KEY (id_barang) REFERENCES barang(id_barang),
    FOREIGN KEY (id_petugas_perubah) REFERENCES pegawai(id_pegawai)
);

-- 1. Trigger otomatis tambah hutang supplier
DELIMITER //
CREATE TRIGGER otomatis_tambah_hutang_supplier
AFTER INSERT ON penerimaan_barang_dc
FOR EACH ROW
BEGIN
    IF NEW.status_pembayaran = 'Kredit/Utang' THEN
        INSERT INTO hutang_supplier (
            id_supplier, tanggal_hutang, jatuh_tempo, jumlah_hutang, status_lunas
        ) VALUES (
            NEW.id_supplier, DATE(NEW.tgl_terima), DATE_ADD(DATE(NEW.tgl_terima), INTERVAL 30 DAY), 
            NEW.total_nilai_pembelian, 'Belum Lunas'
        );
    END IF;
END //
DELIMITER ;

-- 2. Trigger otomatis tambah stok DC
DELIMITER //
CREATE TRIGGER otomatis_tambah_stok_dc
AFTER INSERT ON detail_penerimaan_dc
FOR EACH ROW
BEGIN
    UPDATE stok_lokasi 
    SET stok_display_rak = stok_display_rak + NEW.jumlah_masuk
    WHERE id_toko = 1 AND id_barang = NEW.id_barang;
END //
DELIMITER ;

-- 3. Trigger otomatis distribusi stok
DELIMITER //
CREATE TRIGGER otomatis_distribusi_stok
AFTER INSERT ON mutasi_barang
FOR EACH ROW
BEGIN
    DECLARE v_stok_asal INT DEFAULT 0;
    SELECT IFNULL(stok_display_rak, 0) INTO v_stok_asal
    FROM stok_lokasi
    WHERE id_toko = NEW.id_toko_asal AND id_barang = NEW.id_barang;

    IF v_stok_asal < NEW.jumlah_mutasi THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Gagal Mutasi: Stok di lokasi asal tidak mencukupi atau belum di-input!';
    ELSE
        UPDATE stok_lokasi 
        SET stok_display_rak = stok_display_rak - NEW.jumlah_mutasi
        WHERE id_toko = NEW.id_toko_asal AND id_barang = NEW.id_barang;

        INSERT INTO stok_lokasi (id_toko, id_barang, stok_display_rak, batas_stok_minimal, batas_stok_maksimal)
        VALUES (NEW.id_toko_tujuan, NEW.id_barang, NEW.jumlah_mutasi, 2, 20)
        ON DUPLICATE KEY UPDATE 
            stok_display_rak = stok_display_rak + NEW.jumlah_mutasi;
    END IF;
END //
DELIMITER ;

-- 4. Trigger untuk menghitung poin pelanggan (khusus member mendapat poin 0,5% setiap pembelian)
DELIMITER //
CREATE TRIGGER trg_hitung_poin_pelanggan
BEFORE INSERT ON penjualan
FOR EACH ROW
BEGIN
    IF NEW.id_pelanggan IS NOT NULL THEN
        SET NEW.poin_didapat = NEW.total_bayar_bersih * 0.005;
        UPDATE pelanggan 
        SET total_poin_tersimpan = total_poin_tersimpan + NEW.poin_didapat
        WHERE id_pelanggan = NEW.id_pelanggan;
    END IF;
END //
DELIMITER ;

-- 5. Trigger validasi penjualan (stok & harga) => harga divalidasi kembali karena bisa saja tiba-tiba pusat ingin menaikkan/menurunkan harga jual sebuah barang (merespon harga pasar yang terkadang fluktuatif) meskipun barang tersebut awalnya sudah di aprove harganya
DELIMITER //
CREATE TRIGGER after_penjualan_insert
BEFORE INSERT ON detail_penjualan
FOR EACH ROW
BEGIN
    DECLARE v_stok_tersedia INT;
    DECLARE v_id_toko INT;
    DECLARE v_status_harga VARCHAR(20);
    
    SELECT id_toko INTO v_id_toko FROM penjualan WHERE id_penjualan = NEW.id_penjualan;
    SELECT stok_display_rak INTO v_stok_tersedia FROM stok_lokasi WHERE id_barang = NEW.id_barang AND id_toko = v_id_toko;
    SELECT status_disetujui INTO v_status_harga FROM master_harga_pusat WHERE id_barang = NEW.id_barang;
    
    IF v_status_harga != 'Approved' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Barang belum disetujui pusat untuk dijual!';
    ELSEIF v_stok_tersedia < NEW.jumlah_beli THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stok tidak cukup!';
    ELSE
        UPDATE stok_lokasi SET stok_display_rak = stok_display_rak - NEW.jumlah_beli WHERE id_barang = NEW.id_barang AND id_toko = v_id_toko;
    END IF;
END //
DELIMITER ;

-- 6. Trigger inisialisasi stok di gudang & semua toko saat ada barang baru
DELIMITER //
CREATE TRIGGER after_barang_insert
AFTER INSERT ON barang
FOR EACH ROW
BEGIN
    INSERT INTO stok_lokasi (id_toko, id_barang, stok_display_rak, batas_stok_minimal, batas_stok_maksimal)
    SELECT 
        t.id_toko, 
        NEW.id_barang, 
        0,
        CASE 
            WHEN t.tipe_toko = 'DC' THEN 10 
            WHEN t.tipe_toko = 'Express' THEN 2 
            WHEN t.tipe_toko = 'Reguler' THEN 5 
        END,
        CASE 
            WHEN t.tipe_toko = 'DC' THEN 500 
            WHEN t.tipe_toko = 'Express' THEN 15 
            WHEN t.tipe_toko = 'Reguler' THEN 50 
        END
    FROM toko t;
END //
DELIMITER ;

-- 7. Trigger log barang rusak
DELIMITER //
CREATE TRIGGER after_log_rusak_insert
AFTER INSERT ON log_barang_bermasalah
FOR EACH ROW
BEGIN
    UPDATE stok_lokasi 
    SET stok_display_rak = stok_display_rak - NEW.jumlah_rusak
    WHERE id_toko = NEW.id_toko AND id_barang = NEW.id_barang;
END //
DELIMITER ;

-- 8. Trigger log perubahan harga
DELIMITER //
CREATE TRIGGER trg_log_perubahan_harga
BEFORE UPDATE ON master_harga_pusat
FOR EACH ROW
BEGIN
    IF OLD.harga_modal_beli <> NEW.harga_modal_beli OR 
       OLD.harga_jual_express <> NEW.harga_jual_express OR 
       OLD.harga_jual_reguler <> NEW.harga_jual_reguler THEN
       
        INSERT INTO log_perubahan_harga (
            id_barang, harga_modal_lama, harga_modal_baru,
            harga_express_lama, harga_express_baru,
            harga_reguler_lama, harga_reguler_baru, id_petugas_perubah
        ) VALUES (
            OLD.id_barang, OLD.harga_modal_beli, NEW.harga_modal_beli,
            OLD.harga_jual_express, NEW.harga_jual_express,
            OLD.harga_jual_reguler, NEW.harga_jual_reguler, NEW.id_manager_pusat
        );
    END IF;
END //
DELIMITER ;

-- 9. Trigger Pencatatan Kas Penjualan
DELIMITER //
CREATE TRIGGER trg_otomatis_pencatatan_kas_penjualan
AFTER INSERT ON penjualan
FOR EACH ROW
BEGIN
    IF NEW.id_metode = 1 THEN
        UPDATE akun_kas_keuangan SET saldo_saat_ini = saldo_saat_ini + NEW.total_bayar_bersih WHERE id_toko = NEW.id_toko;
    ELSE
        UPDATE akun_kas_keuangan SET saldo_saat_ini = saldo_saat_ini + NEW.total_bayar_bersih WHERE id_kas = 1; 
    END IF;
END //
DELIMITER ;

-- 10. Trigger otomatis pengajuan restock
DELIMITER //
CREATE TRIGGER trg_otomatis_pengajuan_restock
AFTER UPDATE ON stok_lokasi
FOR EACH ROW
BEGIN
    DECLARE v_id_pengajuan_baru INT;
    DECLARE v_id_manager VARCHAR(10);
    DECLARE v_sudah_ada_pending INT DEFAULT 0;
    DECLARE v_jabatan VARCHAR(20);

    IF NEW.stok_display_rak <= NEW.batas_stok_minimal AND NEW.stok_display_rak < OLD.stok_display_rak THEN
        SELECT COUNT(*) INTO v_sudah_ada_pending
        FROM pengajuan_restock pr
        JOIN detail_pengajuan_restock dpr ON pr.id_pengajuan = dpr.id_pengajuan
        WHERE pr.id_toko = NEW.id_toko AND dpr.id_barang = NEW.id_barang AND pr.status_persetujuan_pusat = 'Pending';

        IF v_sudah_ada_pending = 0 THEN
            SET v_jabatan = IF(NEW.id_toko = 1, 'Manager Gudang', 'Manager Toko');
            SELECT id_pegawai INTO v_id_manager 
            FROM pegawai 
            WHERE id_toko = NEW.id_toko AND status_jabatan = v_jabatan AND status_aktif = 1 LIMIT 1;
            
            IF v_id_manager IS NULL THEN
                SIGNAL SQLSTATE '45000' 
                SET MESSAGE_TEXT = 'Gagal Pengajuan: Manager Toko/Gudang tidak ditemukan atau tidak aktif!';
            END IF;

            INSERT INTO pengajuan_restock (id_toko, id_manager_toko, tgl_pengajuan, tipe_pengajuan, status_persetujuan_pusat)
            VALUES (NEW.id_toko, v_id_manager, NOW(), 'Rutin', 'Pending');

            SET v_id_pengajuan_baru = LAST_INSERT_ID();

            INSERT INTO detail_pengajuan_restock (id_pengajuan, id_barang, jumlah_minta)
            VALUES (v_id_pengajuan_baru, NEW.id_barang, (NEW.batas_stok_maksimal - NEW.stok_display_rak));
        END IF;
    END IF;
END //
DELIMITER ;

-- 11. Trigger approve setoran
DELIMITER //
CREATE TRIGGER trg_after_approve_setoran
AFTER UPDATE ON setoran_toko_ke_pusat
FOR EACH ROW
BEGIN
    IF OLD.status_verifikasi = 'Pending' AND NEW.status_verifikasi = 'Approved' THEN
        UPDATE akun_kas_keuangan SET saldo_saat_ini = saldo_saat_ini - NEW.jumlah_setoran WHERE id_toko = NEW.id_toko;
        UPDATE akun_kas_keuangan SET saldo_saat_ini = saldo_saat_ini + NEW.jumlah_setoran WHERE id_kas = 1; 
    END IF;
END //
DELIMITER ;

-- 12. Trigger otomatis potong kupon
DELIMITER //
CREATE TRIGGER trg_otomatis_potong_kupon
BEFORE INSERT ON penjualan
FOR EACH ROW
BEGIN
    DECLARE v_tipe VARCHAR(20);
    DECLARE v_potongan DECIMAL(12,2);
    DECLARE v_minimal DECIMAL(12,2);
    DECLARE v_nominal_diskon DECIMAL(12,2) DEFAULT 0.00;

    IF NEW.id_kupon IS NOT NULL THEN
        SELECT tipe_potongan, potongan_harga, minimal_pembelian 
        INTO v_tipe, v_potongan, v_minimal
        FROM kupon_promo
        WHERE id_kupon = NEW.id_kupon AND tanggal_kadaluarsa >= CURDATE()
        LIMIT 1;

        IF v_tipe IS NOT NULL AND NEW.total_belanja_kotor >= v_minimal THEN
            IF v_tipe = 'PERSENTASE' THEN
                SET v_nominal_diskon = (v_potongan / 100) * NEW.total_belanja_kotor;
            ELSE
                SET v_nominal_diskon = v_potongan;
            END IF;
        END IF;
    END IF;

    SET NEW.total_potongan_diskon = v_nominal_diskon;
    SET NEW.total_bayar_bersih = NEW.total_belanja_kotor - v_nominal_diskon;
END //
DELIMITER ;

INSERT INTO toko (id_toko, nama_toko, tipe_toko, alamat) VALUES
(1, 'Gudang DC Pusat Samara', 'DC', 'Kawasan Industri Margomulyo No. 12, Surabaya'),
(2, 'Samara Mart 1 Gubeng', 'Express', 'Jl. Raya Gubeng No. 88, Surabaya'),
(3, 'Samara Mart 2 Rungkut', 'Express', 'Jl. Rungkut Madya No. 45, Surabaya'),
(4, 'Supermarket Samara 1 Dharmahusada', 'Reguler', 'Jl. Dharmahusada Indah No. 10, Surabaya'),
(5, 'Supermarket Samara 2 Wiyung', 'Reguler', 'Jl. Raya Menganti Wiyung No. 200, Surabaya');

INSERT INTO kategori_barang (id_kategori, nama_kategori) VALUES
(1, 'Bahan Makanan Pokok & Kebutuhan Dapur'),
(2, 'Air Galon & Gas Elpiji'),
(3, 'Roti, Bakery & Kue'),
(4, 'Dairy, Olahan Susu & Makanan Beku (Frozen)'),
(5, 'Makanan Ringan & Minuman (Snack & Beverage)'),
(6, 'Perawatan Tubuh & Beauty (Personal Care)'),
(7, 'Obat-obatan & Suplemen Kesehatan (OTC)'),
(8, 'Rokok & Tembakau'),
(9, 'Home Care & Kebutuhan Rumah Tangga'),
(10, 'Perlengkapan Rumah Tangga & Alat Dapur');

INSERT INTO supplier (id_supplier, nama_supplier, kontak_pt) VALUES
(1, 'PT Indofood Sukses Makmur Tbk', '021-57958822'),
(2, 'PT Wilmar Nabati Indonesia', '021-25555000'),
(3, 'PT Sinarmas Agribisnis and Food', '021-50338888'),
(4, 'PT Musim Mas', '061-4513999'),
(5, 'PT Buyung Poetra Sembada Tbk', '021-82431111'),
(6, 'PT Tiga Pilar Sejahtera', '021-29240324'),
(7, 'PT Sugar Group Companies (Gulaku)', '021-5223366'),
(8, 'PT Kobe Boga Utama', '021-59403456'),
(9, 'PT Aqua Golden Mississippi (Danone)', '021-29961000'),
(10, 'PT Pertamina Patra Niaga (Agen Elpiji)', '135'),
(11, 'PT Nippon Indosari Corpindo Tbk (Sari Roti)', '021-89840623'),
(12, 'PT Yamazaki Indonesia (MyRoti)', '021-89982700'),
(13, 'PT Frisian Flag Indonesia', '021-79181188'),
(14, 'PT Cisarua Mountain Dairy Tbk (Cimory)', '021-58905393'),
(15, 'PT Nestle Indonesia', '021-29660000'),
(16, 'PT Campina Ice Cream Industry Tbk', '031-8432241'),
(17, 'PT Madusari Nusa Perdana', '021-8752251'),
(18, 'PT Mulia Boga Raya Tbk (Prochiz)', '021-53678000'),
(19, 'PT Mayora Indah Tbk', '021-80637000'),
(20, 'PT Kaldu Sari Nabati Indonesia', '022-7794000'),
(21, 'PT GarudaFood Putra Putri Jaya Tbk', '021-7290112'),
(22, 'PT Coca-Cola EuroPacific Partners Indonesia', '021-8832222'),
(23, 'PT Unilever Indonesia Tbk', '021-80827000'),
(24, 'PT Procter & Gamble Home Products (P&G)', '021-29375300'),
(25, 'PT Mandom Indonesia Tbk', '021-89981008'),
(26, 'PT Lion Wings', '021-4603410'),
(27, 'PT Kalbe Farma Tbk', '021-42873888'),
(28, 'PT Wings Surya', '031-5311999'),
(29, 'PT Kao Indonesia', '021-7975959'),
(30, 'PT Godrej Consumer Products Indonesia', '021-8832444'),
(31, 'PT H.M. Sampoerna Tbk', '031-3531617'),
(32, 'PT Gudang Garam Tbk', '0354-682091'),
(33, 'PT Djarum', '021-5346901'),
(34, 'PT International Chemical Industry (Baterai ABC)', '021-5664177');

INSERT INTO tipe_penyimpanan (id_tipe, nama_tipe, suhu_standar_celcius) VALUES
(1, 'Normal', 25.00),
(2, 'Frozen', -18.00),
(3, 'Chilled', 4.00);

INSERT INTO metode_pembayaran (id_metode, nama_metode) VALUES
(1, 'Tunai'), (2, 'QRIS'), (3, 'Debit / Kredit');

INSERT INTO pegawai (id_pegawai, nama_pegawai, no_hp, status_jabatan, id_toko, tanggal_mulai_tugas, status_aktif) VALUES
-- PUSAT / DC 
('PEG-HQ-001', 'Hendra Wijaya', '081111112222', 'Manager Pusat', 1, '2026-06-15', 1),
('PEG-HQ-002', 'Siska Amelia', '081122223333', 'Manager Pusat', 1, '2026-06-15', 1),
('PEG-DC-001', 'Rian Hidayat', '081233334444', 'Manager Gudang', 1, '2026-06-15', 1),
('PEG-DC-002', 'Joko Susilo', '081244445555', 'Operasional Gudang', 1, '2026-06-15', 1),
('PEG-DC-003', 'Slamet Riyadi', '081255556666', 'Operasional Gudang', 1, '2026-06-15', 1),
-- SAMARA MART 1 
('PEG-SM1-01', 'Budi Santoso', '081300010001', 'Manager Toko', 2, '2026-06-15', 1),
('PEG-SM1-02', 'Siti Rahma', '081300010002', 'Staf Toko', 2, '2026-06-15', 1),
('PEG-SM1-03', 'Agus Prayitno', '081300010003', 'Staf Toko', 2, '2026-06-15', 1),
('PEG-SM1-04', 'Rinaawati', '081300010004', 'Staf Toko', 2, '2026-06-15', 1),
-- SAMARA MART 2 
('PEG-SM2-01', 'Dimas Prasetyo', '081300020001', 'Manager Toko', 3, '2026-06-15', 1),
('PEG-SM2-02', 'Eko Wahyudi', '081300020002', 'Staf Toko', 3, '2026-06-15', 1),
('PEG-SM2-03', 'Fitriani', '081300020003', 'Staf Toko', 3, '2026-06-15', 1),
('PEG-SM2-04', 'Guntur Wibowo', '081300020004', 'Staf Toko', 3, '2026-06-15', 1),
-- SUPERMARKET SAMARA 1 
('PEG-SS1-01', 'Andi Wijaya', '081400010001', 'Manager Toko', 4, '2026-06-15', 1),
('PEG-SS1-02', 'Dewi Lestari', '081400010002', 'Staf Toko', 4, '2026-06-15', 1),
('PEG-SS1-03', 'Iwan Setiawan', '081400010003', 'Staf Toko', 4, '2026-06-15', 1),
('PEG-SS1-04', 'Bambang Utomo', '081400010004', 'Staf Toko', 4, '2026-06-15', 1),
('PEG-SS1-05', 'Sari Handayani', '081400010005', 'Staf Toko', 4, '2026-06-15', 1),
('PEG-SS1-06', 'Hendra Saputra', '081400010006', 'Staf Toko', 4, '2026-06-15', 1),
-- SUPERMARKET SAMARA 2 
('PEG-SS2-01', 'M. Faisal', '081400020001', 'Manager Toko', 5, '2026-06-15', 1),
('PEG-SS2-02', 'Nita Amelia', '081400020002', 'Staf Toko', 5, '2026-06-15', 1),
('PEG-SS2-03', 'Oki Lukman', '081400020002', 'Staf Toko', 5, '2026-06-15', 1),
('PEG-SS2-04', 'Putri Ayu', '081400020004', 'Staf Toko', 5, '2026-06-15', 1),
('PEG-SS2-05', 'Roni Wijaya', '081400020005', 'Staf Toko', 5, '2026-06-15', 1),
('PEG-SS2-06', 'Sinta Dewi', '081400020006', 'Staf Toko', 5, '2026-06-15', 1);

INSERT INTO akun_kas_keuangan (id_kas, id_toko, nama_akun_kas, saldo_saat_ini) VALUES
(1, NULL, 'Rekening Bank BCA Pusat Samara (HQ)', 1000000000.00),
(3, 2, 'Kas Laci Kasir - Samara Mart 1 Gubeng', 500000.00),
(4, 3, 'Kas Laci Kasir - Samara Mart 2 Rungkut', 500000.00),
(5, 4, 'Kas Laci Kasir - Supermarket Samara 1 Dharmahusada', 1500000.00),
(6, 5, 'Kas Laci Kasir - Supermarket Samara 2 Wiyung', 1500000.00);

-- Jadwal setoran dari suplier
INSERT INTO kontrak_suplier_dc (id_supplier, hari_pengiriman_rutin, waktu_estimasi_kedatangan) VALUES
-- Senin,Kamis
(1, 'Senin', '08:00:00'),  (1, 'Kamis', '08:00:00'), -- PT Indofood
(2, 'Senin', '09:00:00'),  (2, 'Kamis', '09:00:00'), -- PT Wilmar
(3, 'Senin', '10:00:00'),  (3, 'Kamis', '10:00:00'), -- PT Sinarmas
(4, 'Senin', '11:00:00'),  (4, 'Kamis', '11:00:00'), -- PT Musim Mas
(5, 'Senin', '13:00:00'),  (5, 'Kamis', '13:00:00'), -- PT Buyung Poetra
(6, 'Senin', '14:00:00'),  (6, 'Kamis', '14:00:00'), -- PT Tiga Pilar
(7, 'Senin', '15:00:00'),  (7, 'Kamis', '15:00:00'), -- PT Sugar Group
-- Selasa, Jumat
(8, 'Selasa', '08:30:00'),  (8, 'Jumat', '08:30:00'), -- PT Kobe Boga
(9, 'Selasa', '09:30:00'),  (9, 'Jumat', '09:30:00'), -- PT Aqua
(10, 'Selasa', '10:30:00'), (10, 'Jumat', '10:30:00'), -- PT Pertamina
(11, 'Selasa', '11:30:00'), (11, 'Jumat', '11:30:00'), -- PT Sari Roti
(12, 'Selasa', '13:30:00'), (12, 'Jumat', '14:30:00'), -- PT Yamazaki 
(22, 'Selasa', '14:30:00'), (22, 'Jumat', '15:30:00'), -- PT Coca-Cola
-- Rabu
(13, 'Rabu', '08:00:00'), -- PT Frisian Flag
(14, 'Rabu', '09:00:00'), -- PT Cimory
(15, 'Rabu', '10:00:00'), -- PT Nestle
(16, 'Rabu', '11:00:00'), -- PT Campina
(17, 'Rabu', '13:00:00'), -- PT Madusari
(18, 'Rabu', '14:00:00'), -- PT Prochiz
(19, 'Rabu', '15:00:00'), -- PT Mayora
(20, 'Rabu', '15:30:00'), -- PT Nabati
(21, 'Rabu', '16:00:00'), -- PT GarudaFood
-- Kamis 
(23, 'Kamis', '14:00:00'), -- PT Unilever
(24, 'Kamis', '15:00:00'), -- PT P&G
(25, 'Kamis', '15:30:00'), -- PT Mandom
-- Jumat
(26, 'Jumat', '13:30:00'), -- PT Lion Wings
(27, 'Jumat', '14:00:00'), -- PT Kalbe Farma
(28, 'Jumat', '15:00:00'), -- PT Wings Surya
(29, 'Jumat', '15:30:00'), -- PT Kao Indonesia
(30, 'Jumat', '16:00:00'), -- PT Godrej
-- Sabtu
(31, 'Sabtu', '08:30:00'), -- PT H.M. Sampoerna
(32, 'Sabtu', '09:30:00'), -- PT Gudang Garam
(33, 'Sabtu', '10:30:00'), -- PT Djarum
(34, 'Sabtu', '11:30:00'); -- PT ABC Baterai

-- Pembuatan katalog barang
INSERT INTO barang (id_barang, nama_brand_produk, varian_rasa_aroma, netto_ukuran, tipe_kemasan, id_kategori, id_supplier_utama, id_tipe) VALUES
('BRG-BPO-001', 'Bimoli Minyak Goreng', 'Kelapa Sawit', '1 Liter', 'Pouch', 1, 2, 1),
('BRG-BPO-002', 'Bimoli Minyak Goreng Spesial', 'Kelapa Sawit', '1 Liter', 'Botol', 1, 2, 1),
('BRG-BPO-003', 'Bimoli Minyak Goreng', 'Kelapa Sawit', '2 Liter', 'Pouch', 1, 2, 1),
('BRG-BPO-004', 'Bimoli Minyak Goreng', 'Kelapa Sawit', '2 Liter', 'Botol', 1, 2, 1),
('BRG-BPO-005', 'Filma Minyak Goreng', 'Kelapa Sawit', '2 Liter', 'Pouch', 1, 3, 1),
('BRG-BPO-006', 'Sania Minyak Goreng Premium', 'Kelapa Sawit', '2 Liter', 'Pouch', 1, 2, 1),
('BRG-BPO-007', 'Fortune Minyak Goreng', 'Kelapa Sawit', '2 Liter', 'Pouch', 1, 2, 1),
('BRG-BPO-008', 'SunCo Minyak Goreng', 'Kelapa Sawit', '2 Liter', 'Pouch', 1, 4, 1),
('BRG-BPO-009', 'Kunci Mas Minyak Goreng Refill', 'Kelapa Sawit', '2 Liter', 'Pouch', 1, 3, 1),
('BRG-BPO-010', 'Tropical Minyak Goreng', 'Kelapa Sawit', '2 Liter', 'Botol', 1, 4, 1),
('BRG-BPO-011', 'Minyak Goreng Kita', 'Kelapa Sawit', '1 Liter', 'Bantal Plastik', 1, 2, 1),
('BRG-BPO-012', 'Beras Sania Premium Rice', 'Pandan Wangi', '5 Kg', 'Karung Plastik', 1, 2, 1),
('BRG-BPO-013', 'Beras Topi Koki', 'Cianjur Setra Ramos', '5 Kg', 'Karung Plastik', 1, 5, 1),
('BRG-BPO-014', 'Beras Topi Koki Long Grain', 'Premium Hoki', '5 Kg', 'Karung Plastik', 1, 5, 1),
('BRG-BPO-015', 'Beras Anak Raja', 'Super Slip Premium', '5 Kg', 'Karung Plastik', 1, 5, 1),
('BRG-BPO-016', 'Fukumi Beras Porang', 'Diet Sehat Ketogenik', '1 Kg', 'Box Karton', 1, 6, 1),
('BRG-BPO-017', 'Beras Lahap Prima', 'Sentra Ramos', '5 Kg', 'Karung Plastik', 1, 6, 1),
('BRG-BPO-018', 'Beras King Platinum', 'Pandan Wangi Asli', '5 Kg', 'Karung Plastik', 1, 5, 1),
('BRG-BPO-019', 'Puregreen Beras', 'Beras Merah Organik', '2 Kg', 'Plastik Vacuum', 1, 6, 1),
('BRG-BPO-020', 'Gulaku', 'Gula Pasir Murni', '1 Kg', 'Bungkus Plastik', 1, 7, 1),
('BRG-BPO-021', 'Gulaku', 'Gula Pasir', '1 Kg', 'Bungkus Plastik', 1, 7, 1),
('BRG-BPO-022', 'GulaKita', 'Kristal Putih', '1 Kg', 'Bungkus Plastik', 1, 2, 1),
('BRG-BPO-023', 'Gula GMP Lampung', 'Putih Halus', '1 Kg', 'Bungkus Plastik', 1, 7, 1),
('BRG-BPO-024', 'Puravita Gula Rendah Kalori', 'Stevia Daun Alami', '250 Gram', 'Box Karton', 1, 8, 1),
('BRG-BPO-025', 'Segitiga Biru Tepung Terigu', 'Protein Sedang', '1 Kg', 'Bungkus Plastik', 1, 1, 1),
('BRG-BPO-026', 'Cakra Kembar Tepung Terigu', 'Protein Tinggi', '1 Kg', 'Bungkus Plastik', 1, 1, 1),
('BRG-BPO-027', 'Kunci Biru Tepung Terigu', 'Protein Rendah', '1 Kg', 'Bungkus Plastik', 1, 1, 1),
('BRG-BPO-028', 'Tepung Tapioka Cap Orang Tani', 'Spesial Liaw Liong Pit', '1 Kg', 'Bungkus Plastik', 1, 8, 1),
('BRG-BPO-029', 'Rose Brand', 'Tepung Beras', '500 Gram', 'Bungkus Plastik', 1, 7, 1),
('BRG-BPO-030', 'Rose Brand', 'Tepung Ketan', '500 Gram', 'Bungkus Plastik', 1, 7, 1),
('BRG-BPO-031', 'Garam Meja Refina', 'Beryodium Halus', '500 Gram', 'Bungkus Plastik', 1, 8, 1),
('BRG-BPO-032', 'Garam Dapur Cap Kapal', 'Garam Gurih Masakan', '500 Gram', 'Bungkus Plastik', 1, 8, 1),
('BRG-BPO-033', 'Indomie Goreng', 'Spesial Rasa Original', '85 Gram', 'Bungkus Plastik', 1, 1, 1),
('BRG-BPO-034', 'Indomie Goreng ', 'Aceh', '90 Gram', 'Bungkus Plastik', 1, 1, 1),
('BRG-BPO-035', 'Indomie Kuah ', 'Rasa Ayam Bawang', '75 Gram', 'Bungkus Plastik', 1, 1, 1),
('BRG-BPO-036', 'Indomie Kuah ', 'Rasa Soto Lamongan', '80 Gram', 'Bungkus Plastik', 1, 1, 1),
('BRG-BPO-037', 'Sedaap Mie Goreng', 'Kriuk Kriuk Banyak', '90 Gram', 'Bungkus Plastik', 1, 28, 1),
('BRG-BPO-038', 'Samyang Hot Chicken Ramen', 'Buldak Ekstra Pedas 2x', '140 Gram', 'Bungkus Plastik', 1, 1, 1),
('BRG-BPO-039', 'Supermi Rasa Ayam Bawang', 'Rasa Tradisional Mandiri', '75 Gram', 'Bungkus Plastik', 1, 1, 1),
('BRG-BPO-040', 'Sarimi Isi 2 Rasa Soto Ayam', 'Porsi Puas Double', '125 Gram', 'Bungkus Plastik', 1, 1, 1),
('BRG-BPO-041', 'Kecap Bango', 'Kecap manis', '520 ml', 'Pouch Refill', 1, 23, 1),
('BRG-BPO-042', 'Kecap ABC', 'Kecap manis', '600 ml', 'Botol Plastik', 1, 15, 1),
('BRG-BPO-043', 'Kecap Sedaap', 'Kecap manis', '275 ml', 'Pouch Plastik', 1, 28, 1),
('BRG-BPO-044', 'Saus Sambal ABC Asli', 'Saus Pedas', '335 ml', 'Botol Kaca', 1, 15, 1),
('BRG-BPO-045', 'Saus Sambal Indofood Pedas Dahsyat', 'Saus Pedas', '335 ml', 'Botol Plastik', 1, 1, 1),
('BRG-BPO-046', 'Saus Tomat ABC', 'Asam Manis', '335 ml', 'Botol Plastik', 1, 15, 1),
('BRG-BPO-047', 'Royco Kaldu Ayam', 'Ekstrak Daging Ayam Kampung', '230 Gram', 'Bungkus Plastik', 1, 23, 1),
('BRG-BPO-048', 'Royco Kaldu Sapi', 'Ekstrak Sapi', '100 Gram', 'Bungkus Plastik', 1, 23, 1),
('BRG-BPO-049', 'Masako Ekstrak Kaldu Ayam', 'Rasa Daging Segar Gurih', '250 Gram', 'Bungkus Plastik', 1, 8, 1),
('BRG-BPO-050', 'Masako Ekstrak Kaldu Sapi', 'Rasa Sapi Asli Alami', '250 Gram', 'Bungkus Plastik', 1, 8, 1),
('BRG-BPO-051', 'Sasa Monosodium Glutamat (Micin)', 'Penyedap Rasa Alami', '250 Gram', 'Bungkus Plastik', 1, 8, 1),
('BRG-BPO-052', 'Ladaku Merica Bubuk', 'Merica Putih Asli', 'Isi 12 Sachet', 'Renteng Plastik', 1, 8, 1),
('BRG-BPO-053', 'Sajiku Tepung Bumbu Serbaguna', 'Tepung bumbu', '220 Gram', 'Bungkus Plastik', 1, 8, 1),
('BRG-BPO-054', 'Kobe Tepung Pisang Goreng', 'Tepung bumbu', '200 Gram', 'Bungkus Plastik', 1, 8, 1),
('BRG-BPO-055', 'Blue Band Serbaguna Margarin', 'Vitamin A B D Lengkap', '200 Gram', 'Sachet Plastik', 1, 23, 1),
('BRG-BPO-056', 'Simas Margarin Palmia', 'Untuk kue', '200 Gram', 'Sachet Plastik', 1, 3, 1),
('BRG-BPO-057', 'Filsma Margarin Baker', 'Khusus Roti Lembut', '200 Gram', 'Sachet Plastik', 1, 3, 1),
('BRG-BPO-058', 'Sasa Santan Kelapa Cair', 'Santan Segar Siap Pakai', '65 ml', 'Kotak Tetrapack', 1, 8, 1),
('BRG-BPO-059', 'Kara Santan Kelapa Alami', 'Asli Perasan Kelapa Pilihan', '65 ml', 'Kotak Segitiga', 1, 8, 1),
('BRG-BPO-060', 'Terasi Udang ABC', 'Asli Cirebon Gurih Sedap', 'Isi 20 Pcs', 'Pack Plastik', 1, 15, 1),
('BRG-BPO-061', 'Saori Saus Tiram', 'Ekstrak Tiram Jepang Asli', '133 ml', 'Botol Plastik', 1, 8, 1),
('BRG-BPO-062', 'Saori Saus Teriyaki', 'Manis Gurih Khas Jepang', '133 ml', 'Botol Plastik', 1, 8, 1),
('BRG-BPO-063', 'Susu Kental Manis Frisian Flag', 'Putih Nikmat Lembut Kental', '490 Gram', 'Kaleng Besi', 1, 13, 1),
('BRG-BPO-064', 'Susu Kental Manis Indomilk', 'Rasa Cokelat Istimewa', '370 Gram', 'Kaleng Besi', 1, 1, 1),
('BRG-BPO-065', 'Susu Kental Manis Carnation', 'Susu Terang Bulan', '495 Gram', 'Kaleng Besi', 1, 15, 1),
('BRG-AGG-001', 'Aqua Galon', 'Air Mineral Murni', '19 Liter', 'Galon Guna Ulang', 2, 9, 1),
('BRG-AGG-002', 'Vit Air Galon Refill', 'Air Mineral Ekonomis', '19 Liter', 'Galon Guna Ulang', 2, 9, 1),
('BRG-AGG-003', 'Pertamina Elpiji Melon', 'Gas Subsidi Pemerintah', '3 Kg', 'Tabung Besi', 2, 10, 1),
('BRG-AGG-004', 'Pertamina Bright Gas Pink', 'Gas Non-Subsidi Aman', '5.5 Kg', 'Tabung Baja', 2, 10, 1),
('BRG-AGG-005', 'Pertamina Bright Gas Besar', 'Gas Rumah Tangga Utama', '12 Kg', 'Tabung Baja', 2, 10, 1),
('BRG-ROT-001', 'Sari Roti Tawar', 'Kupas Premium', '350 Gram', 'Bungkus Plastik', 3, 11, 1),
('BRG-ROT-002', 'Sari Roti Kasur', 'Cokelat Keju', '225 Gram', 'Bungkus Plastik', 3, 11, 1),
('BRG-ROT-003', 'Sari Roti Sandwich Isi', 'Krim Cokelat Lezat', '50 Gram', 'Bungkus Plastik', 3, 11, 1),
('BRG-ROT-004', 'MyRoti Roti Tawar Lembut', 'Susu Premium', '380 Gram', 'Bungkus Plastik', 3, 12, 1),
('BRG-ROT-005', 'MyRoti Roti Kasur Sobek', 'Rasa Srikaya Kaya', '200 Gram', 'Bungkus Plastik', 3, 12, 1),
('BRG-DRY-001', 'Ultra Milk UHT', 'Full Cream', '1 Liter', 'Kotak Karton', 4, 1, 3),
('BRG-DRY-002', 'Ultra Milk UHT', 'Cokelat Manis', '250 ml', 'Kotak Karton', 4, 13, 3),
('BRG-DRY-003', 'Frisian Flag UHT', 'Strawberry', '225 ml', 'Kotak Karton', 4, 13, 3),
('BRG-DRY-004', 'Bear Brand Susu Steril', 'Original', '189 ml', 'Kaleng Ready', 4, 15, 3),
('BRG-DRY-005', 'Cimory Yogurt Drink', 'Red Grape Segar', '250 ml', 'Botol Plastik', 4, 14, 3),
('BRG-DRY-006', 'Susu SGM Eksplor 1 Plus', 'Madu Nutrisi Anak', '900 Gram', 'Box Karton', 4, 15, 3),
('BRG-DRY-007', 'Keju Kraft Cheddar', 'Olahan Keju Serbaguna', '165 Gram', 'Box Karton', 4, 18, 3),
('BRG-DRY-008', 'Fiesta Chicken Nugget', 'Original Premium', '500 Gram', 'Bungkus Plastik', 4, 1, 2),
('BRG-DRY-009', 'So Good Chicken Nugget', 'Bentuk Alphabet Lucu', '400 Gram', 'Bungkus Plastik', 4, 17, 2),
('BRG-DRY-010', 'Kanzler Singkes', 'Sosis Keju Siap Makan', '65 Gram', 'Plastik Vacuum', 4, 14, 3),
('BRG-SNK-001', 'Chitato', 'Rasa Sapi Panggang BBQ', '68 Gram', 'Bungkus Plastik', 5, 1, 1),
('BRG-SNK-002', 'Lays Keripik Kentang', 'Rumput Laut Gurih', '68 Gram', 'Bungkus Plastik', 5, 1, 1),
('BRG-SNK-003', 'Qtela Keripik Singkong', 'Rasa Balado Pedas', '180 Gram', 'Bungkus Plastik', 5, 1, 1),
('BRG-SNK-004', 'Pringles Potato Crisps', 'Sour Cream and Onion', '107 Gram', 'Tabung Kaleng', 5, 19, 1),
('BRG-SNK-005', 'Silverqueen Chocolate', 'Cashew Kacang Mete', '58 Gram', 'Bungkus Kertas', 5, 19, 1),
('BRG-SNK-006', 'Nabati Wafer', 'Keju Richoco', '145 Gram', 'Bungkus Plastik', 5, 20, 1),
('BRG-SNK-007', 'Teh Pucuk Harum', 'Teh Melati Manis Pas', '350 ml', 'Botol Plastik', 5, 19, 1),
('BRG-SNK-008', 'Coca-Cola Zero Sugar', 'Minuman Karbonasi Bebas Gula', '330 ml', 'Kaleng Aluminium', 5, 22, 1),
('BRG-SNK-009', 'Pocari Sweat Ion', 'Minuman Isotonik Tubuh', '500 ml', 'Botol Plastik', 5, 22, 1),
('BRG-SNK-010', 'Kopi Kapal Api Mantap', 'Kopi Bubuk Hitam Gula', 'Isi 10 Sachet', 'Renteng Plastik', 5, 19, 1),
('BRG-PST-001', 'Pepsodent White', 'Pencegah Gigi Berlubang', '190 Gram', 'Kotak Karton', 6, 23, 1),
('BRG-PST-002', 'CloseUp Toothpaste', 'Green Everfresh Menthol', '160 Gram', 'Kotak Karton', 6, 23, 1),
('BRG-PST-003', 'Lifebuoy Sabun Mandi', 'Total 10 Merah Proteksi', '4 Pcs x 110g', 'Bundling Pack', 6, 23, 1),
('BRG-PST-004', 'Biore Body Wash Refill', 'Pouch Plastik', '450 ml', 'Pouch Plastik', 6, 29, 1),
('BRG-PST-005', 'Clear Anti Dandruff', 'Ice Cool Menthol Dingin', '160 ml', 'Botol Plastik', 6, 23, 1),
('BRG-PST-006', 'Pantene Pro-V Shampoo', 'Hair Fall Control Rontok', '290 ml', 'Botol Plastik', 6, 24, 1),
('BRG-PST-007', 'Garnier Men Face Wash', 'Acno Fight Jerawat Mask', '100 ml', 'Tube Plastik', 6, 25, 1),
('BRG-PST-008', 'Rexona Men Deodorant', 'Quantum Dry Roll On', '50 ml', 'Botol Kaca', 6, 23, 1),
('BRG-PST-009', 'Nivea Body Lotion', 'Extra Bright Radiant Smooth', '200 ml', 'Botol Plastik', 6, 24, 1),
('BRG-PST-010', 'Sunsilk Soft Smooth', 'Kuning Rambut Lembut Kilau', '160 ml', 'Botol Plastik', 6, 23, 1),
('BRG-MED-001', 'Panadol Extra', 'Obat Sakit Kepala & Demam', 'Isi 10 Kaplet', 'Blister Kotak', 7, 27, 1),
('BRG-MED-002', 'Bodrex Sakit Kepala', 'Formula Cepat Meredakan', 'Isi 20 Tablet', 'Blister Kotak', 7, 27, 1),
('BRG-MED-003', 'Tolak Angin SidoMuncul', 'Herbal Masuk Angin Cair', 'Isi 5 Sachet', 'Box Karton', 7, 27, 1),
('BRG-MED-004', 'Minyak Kayu Putih Cap Lang', 'Hangat Alami Keluarga', '120 ml', 'Botol Plastik', 7, 27, 1),
('BRG-MED-005', 'Hansaplast Kain Elastis', 'Plester Luka Anti Bakteri', 'Isi 10 Lembar', 'Amplop Kertas', 7, 27, 1),
('BRG-ROK-001', 'Sampoerna Mild', 'Rokok Kretek Filter', 'Isi 16 Batang', 'Kotak Kertas', 8, 31, 1),
('BRG-ROK-002', 'Gudang Garam Filter', 'Kretek International Klasik', 'Isi 12 Batang', 'Kotak Kertas', 8, 32, 1),
('BRG-ROK-003', 'Djarum Super Filter', 'Rokok Kretek Premium', 'Isi 16 Batang', 'Kotak Kertas', 8, 33, 1),
('BRG-ROK-004', 'Marlboro Red', 'Rokok Putih Mesin Internasional', 'Isi 20 Batang', 'Kotak Kertas', 8, 31, 1),
('BRG-ROK-005', 'Juara Teh Manis', 'Rokok Kretek Rasa Unik', 'Isi 12 Batang', 'Kotak Kertas', 8, 32, 1),
('BRG-HMC-001', 'Rinso Anti Noda', 'Deterjen Bubuk Classic', '700 Gram', 'Bungkus Plastik', 9, 23, 1),
('BRG-HMC-002', 'So Klin Liquid', 'Deterjen Cair Violet Blossom', '750 ml', 'Pouch Refill', 9, 28, 1),
('BRG-HMC-003', 'Sunlight Pencuci Piring', 'Jeruk Nipis Ekstra Dahsyat', '750 ml', 'Pouch Refill', 9, 23, 1),
('BRG-HMC-004', 'Mama Lemon Efektif', 'Ekstrak Jeruk Purut Bersih', '680 ml', 'Pouch Refill', 9, 26, 1),
('BRG-HMC-005', 'Wipol Karbol Wangi', 'Cemara Pengusir Kuman', '750 ml', 'Pouch Refill', 9, 23, 1),
('BRG-HMC-006', 'So Klin Lantai', 'Citrus Garden Wangi Segar', '780 ml', 'Pouch Refill', 9, 28, 1),
('BRG-HMC-007', 'Baygon Aerosol', 'Obat Nyamuk Semprot Citrus', '600 ml', 'Kaleng Teken', 9, 30, 1),
('BRG-HMC-008', 'Vanish Penghilang Noda', 'Cair Tanial Klorin Aman', '425 ml', 'Pouch Plastik', 9, 30, 1),
('BRG-HMC-009', 'Downi Parfum Collection', 'Mystique Pelembut Pakaian', '650 ml', 'Pouch Refill', 9, 24, 1),
('BRG-HMC-010', 'Stella Pengharum Ruangan', 'Lemon Fresh Gantung Automatic', '70 Gram', 'Pouch Kantong', 9, 30, 1),
('BRG-DPR-001', 'Baterai ABC Alkaline', 'Ukuran AA Batere Kuat', 'Isi 4 Pcs', 'Pack Plastik', 10, 34, 1),
('BRG-DPR-002', 'Baterai ABC Hitam Medium', 'Ukuran AAA Remot TV', 'Isi 4 Pcs', 'Pack Plastik', 10, 34, 1),
('BRG-DPR-003', 'Sponge Pencuci Piring Scotty', 'Sabut Hijau Tebal Kuat', 'Isi 2 Pcs', 'Plastik Pack', 10, 34, 1),
('BRG-DPR-004', 'Korek Api Gas Tokai', 'Pemantik Gas Keamanan', 'Original Pcs', 'Plastik Loss', 10, 31, 1),
('BRG-DPR-005', 'Tisu Wajah Paseo Premium', 'Lapis Dua Lembut Alami', '250 Sheets', 'Bungkus Plastik', 10, 3, 1);

INSERT INTO penerimaan_barang_dc (id_penerimaan, id_supplier, tgl_terima, total_nilai_pembelian, status_pembayaran, id_petugas_dc) 
VALUES (1, 1, '2026-06-17 05:00:00', 32014000.00, 'Kredit/Utang', 'PEG-DC-002');

INSERT INTO detail_penerimaan_dc (id_penerimaan, id_barang, jumlah_masuk, harga_modal_saat_ini) VALUES
(1, 'BRG-BPO-001', 20, 13500.00),
(1, 'BRG-BPO-002', 20, 13800.00),
(1, 'BRG-BPO-003', 10, 26000.00),
(1, 'BRG-BPO-004', 10, 27000.00),
(1, 'BRG-BPO-005', 10, 27500.00),
(1, 'BRG-BPO-006', 10, 26500.00),
(1, 'BRG-BPO-007', 10, 25500.00),
(1, 'BRG-BPO-008', 10, 26000.00),
(1, 'BRG-BPO-009', 10, 25000.00),
(1, 'BRG-BPO-010', 10, 24800.00),
(1, 'BRG-BPO-011', 20, 6500.00),
(1, 'BRG-BPO-012', 10, 41000.00),
(1, 'BRG-BPO-013', 10, 64000.00),
(1, 'BRG-BPO-014', 10, 42000.00),
(1, 'BRG-BPO-015', 10, 65000.00),
(1, 'BRG-BPO-016', 10, 85000.00),
(1, 'BRG-BPO-017', 10, 68000.00),
(1, 'BRG-BPO-018', 10, 66000.00),
(1, 'BRG-BPO-019', 10, 63000.00),
(1, 'BRG-BPO-020', 20, 14500.00),
(1, 'BRG-BPO-021', 20, 14000.00),
(1, 'BRG-BPO-022', 10, 13800.00),
(1, 'BRG-BPO-023', 10, 14200.00),
(1, 'BRG-BPO-024', 10, 13500.00),
(1, 'BRG-BPO-025', 10, 11000.00),
(1, 'BRG-BPO-026', 10, 11500.00),
(1, 'BRG-BPO-027', 10, 12000.00),
(1, 'BRG-BPO-028', 20, 10800.00),
(1, 'BRG-BPO-029', 20, 7000.00),
(1, 'BRG-BPO-030', 20, 7500.00),
(1, 'BRG-BPO-031', 10, 5000.00),
(1, 'BRG-BPO-032', 10, 4800.00),
(1, 'BRG-BPO-033', 10, 3100.00),
(1, 'BRG-BPO-034', 10, 3000.00),
(1, 'BRG-BPO-035', 10, 2800.00),
(1, 'BRG-BPO-036', 10, 4200.00),
(1, 'BRG-BPO-037', 10, 7200.00),
(1, 'BRG-BPO-038', 10, 19000.00),
(1, 'BRG-BPO-039', 10, 5000.00),
(1, 'BRG-BPO-040', 10, 16000.00),
(1, 'BRG-BPO-041', 10, 24000.00),
(1, 'BRG-BPO-042', 10, 28000.00),
(1, 'BRG-BPO-043', 10, 4000.00),
(1, 'BRG-BPO-044', 10, 6500.00),
(1, 'BRG-BPO-045', 10, 16000.00),
(1, 'BRG-BPO-046', 10, 15500.00),
(1, 'BRG-BPO-047', 10, 15000.00),
(1, 'BRG-BPO-048', 10, 9000.00),
(1, 'BRG-BPO-049', 10, 14000.00),
(1, 'BRG-BPO-050', 10, 13500.00),
(1, 'BRG-BPO-051', 10, 16500.00),
(1, 'BRG-BPO-052', 10, 12000.00),
(1, 'BRG-BPO-053', 10, 9500.00),
(1, 'BRG-BPO-054', 10, 9200.00),
(1, 'BRG-BPO-055', 10, 22000.00),
(1, 'BRG-BPO-056', 10, 11000.00),
(1, 'BRG-BPO-057', 10, 10800.00),
(1, 'BRG-BPO-058', 20, 2000.00),
(1, 'BRG-BPO-059', 20, 1800.00),
(1, 'BRG-BPO-060', 10, 9500.00),
(1, 'BRG-BPO-061', 10, 9800.00),
(1, 'BRG-BPO-062', 10, 4500.00),
(1, 'BRG-BPO-063', 10, 27000.00),
(1, 'BRG-BPO-064', 10, 25000.00),
(1, 'BRG-BPO-065', 10, 26000.00),
(1, 'BRG-AGG-001', 10, 16000.00),
(1, 'BRG-AGG-002', 10, 12000.00),
(1, 'BRG-DRY-001', 20, 15500.00),
(1, 'BRG-DRY-002', 20, 4800.00),
(1, 'BRG-DRY-003', 20, 4200.00),
(1, 'BRG-DRY-004', 10, 8500.00),
(1, 'BRG-DRY-005', 10, 7500.00),
(1, 'BRG-DRY-006', 10, 82000.00),
(1, 'BRG-DRY-007', 10, 18000.00),
(1, 'BRG-DRY-008', 10, 38000.00),
(1, 'BRG-DRY-009', 10, 35000.00),
(1, 'BRG-DRY-010', 10, 7300.00),
(1, 'BRG-SNK-001', 30, 9000.00),
(1, 'BRG-SNK-002', 30, 9000.00),
(1, 'BRG-SNK-003', 15, 13000.00),
(1, 'BRG-SNK-004', 15, 21000.00),
(1, 'BRG-SNK-005', 15, 14000.00),
(1, 'BRG-SNK-006', 15, 11000.00),
(1, 'BRG-SNK-007', 40, 2800.00),
(1, 'BRG-SNK-008', 24, 7500.00),
(1, 'BRG-SNK-009', 24, 6800.00),
(1, 'BRG-SNK-010', 10, 11500.00),
(1, 'BRG-PST-001', 20, 11000.00),
(1, 'BRG-PST-002', 20, 12500.00),
(1, 'BRG-PST-003', 10, 22000.00),
(1, 'BRG-PST-004', 10, 27000.00),
(1, 'BRG-PST-005', 10, 24000.00),
(1, 'BRG-PST-006', 10, 36000.00),
(1, 'BRG-PST-007', 10, 28000.00),
(1, 'BRG-PST-008', 10, 17000.00),
(1, 'BRG-PST-009', 10, 29000.00),
(1, 'BRG-PST-010', 10, 23500.00),
(1, 'BRG-MED-001', 10, 10500.00),
(1, 'BRG-MED-002', 10, 8000.00),
(1, 'BRG-MED-003', 10, 18500.00),
(1, 'BRG-MED-004', 10, 42000.00),
(1, 'BRG-MED-005', 10, 6000.00),
(1, 'BRG-ROK-001', 20, 28000.00),
(1, 'BRG-ROK-002', 20, 22000.00),
(1, 'BRG-ROK-003', 10, 27500.00),
(1, 'BRG-ROK-004', 10, 38000.00),
(1, 'BRG-ROK-005', 20, 14500.00),
(1, 'BRG-HMC-001', 10, 17000.00),
(1, 'BRG-HMC-002', 10, 16500.00),
(1, 'BRG-HMC-003', 10, 13500.00),
(1, 'BRG-HMC-004', 10, 12000.00),
(1, 'BRG-HMC-005', 10, 14000.00),
(1, 'BRG-HMC-006', 10, 11000.00),
(1, 'BRG-HMC-007', 10, 39000.00),
(1, 'BRG-HMC-008', 10, 24000.00),
(1, 'BRG-HMC-009', 10, 26000.00),
(1, 'BRG-HMC-010', 10, 12500.00),
(1, 'BRG-DPR-001', 10, 12000.00),
(1, 'BRG-DPR-002', 10, 11500.00),
(1, 'BRG-DPR-003', 10, 8000.00),
(1, 'BRG-DPR-004', 10, 3500.00),
(1, 'BRG-DPR-005', 10, 18000.00);

INSERT INTO penerimaan_barang_dc (id_penerimaan, id_supplier, tgl_terima, total_nilai_pembelian, status_pembayaran, id_petugas_dc) 
VALUES (2, 1, '2026-06-17 05:00:00', 915000.00, 'Cash Direct', 'PEG-DC-002');

INSERT INTO detail_penerimaan_dc (id_penerimaan, id_barang, jumlah_masuk, harga_modal_saat_ini) VALUES
(2, 'BRG-AGG-003', 15, 18000.00),
(2, 'BRG-AGG-004', 8, 68000.00),
(2, 'BRG-AGG-005', 10, 16500.00);

-- Pembuatan harga jual
INSERT INTO master_harga_pusat (id_barang, harga_modal_beli, harga_jual_express, harga_jual_reguler, status_disetujui, id_manager_pusat) VALUES
('BRG-BPO-001', 13500.00, 16500.00, 15500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-002', 13800.00, 16800.00, 15700.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-003', 26000.00, 31000.00, 29500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-004', 27000.00, 32000.00, 30500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-005', 27500.00, 32500.00, 31000.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-006', 26500.00, 31500.00, 29900.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-007', 25500.00, 30000.00, 28900.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-008', 26000.00, 31000.00, 29500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-009', 25000.00, 29500.00, 28500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-010', 24800.00, 29000.00, 27900.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-011', 6500.00,  8500.00,  7800.00,  'Approved', 'PEG-HQ-001'),
('BRG-BPO-012', 41000.00, 48000.00, 45500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-013', 64000.00, 75000.00, 71000.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-014', 42000.00, 49000.00, 46000.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-015', 65000.00, 76000.00, 72000.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-016', 85000.00, 99000.00, 93000.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-017', 68000.00, 80000.00, 75000.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-018', 66000.00, 78000.00, 73500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-019', 63000.00, 74000.00, 69900.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-020', 14500.00, 18000.00, 16800.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-021', 14000.00, 17500.00, 16200.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-022', 13800.00, 17000.00, 15900.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-023', 14200.00, 17800.00, 16500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-024', 13500.00, 16500.00, 15500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-025', 11000.00, 14000.00, 12800.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-026', 11500.00, 14500.00, 13200.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-027', 12000.00, 15000.00, 13800.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-028', 10800.00, 13500.00, 12500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-029', 7000.00,  9500.00,  8500.00,  'Approved', 'PEG-HQ-001'),
('BRG-BPO-030', 7500.00,  10000.00, 9000.00,  'Approved', 'PEG-HQ-001'),
('BRG-BPO-031', 5000.00,  7000.00,  6200.00,  'Approved', 'PEG-HQ-001'),
('BRG-BPO-032', 4800.00,  6800.00,  5900.00,  'Approved', 'PEG-HQ-001'),
('BRG-BPO-033', 3100.00,  4000.00,  3600.00,  'Approved', 'PEG-HQ-001'),
('BRG-BPO-034', 3000.00,  3900.00,  3500.00,  'Approved', 'PEG-HQ-001'),
('BRG-BPO-035', 2800.00,  3700.00,  3300.00,  'Approved', 'PEG-HQ-001'),
('BRG-BPO-036', 4200.00,  5500.00,  4900.00,  'Approved', 'PEG-HQ-001'),
('BRG-BPO-037', 7200.00,  9500.00,  8800.00,  'Approved', 'PEG-HQ-001'),
('BRG-BPO-038', 19000.00, 24000.00, 22000.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-039', 5000.00,  7000.00,  6300.00,  'Approved', 'PEG-HQ-001'),
('BRG-BPO-040', 16000.00, 21000.00, 19200.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-041', 24000.00, 30000.00, 27500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-042', 28000.00, 35000.00, 32000.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-043', 4000.00,  6000.00,  5200.00,  'Approved', 'PEG-HQ-001'),
('BRG-BPO-044', 6500.00,  9000.00,  7900.00,  'Approved', 'PEG-HQ-001'),
('BRG-BPO-045', 16000.00, 20000.00, 18500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-046', 15500.00, 19500.00, 17900.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-047', 15000.00, 19000.00, 17500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-048', 9000.00,  12000.00, 10800.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-049', 14000.00, 18000.00, 16500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-050', 13500.00, 17500.00, 15900.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-051', 16500.00, 21000.00, 19500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-052', 12000.00, 16000.00, 14500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-053', 9500.00,  13000.00, 11500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-054', 9200.00,  12500.00, 11200.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-055', 22000.00, 28000.00, 25500.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-056', 11000.00, 15000.00, 13200.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-057', 10800.00, 14800.00, 13000.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-058', 2000.00,  3000.00,  2500.00,  'Approved', 'PEG-HQ-001'),
('BRG-BPO-059', 1800.00,  2800.00,  2300.00,  'Approved', 'PEG-HQ-001'),
('BRG-BPO-060', 9500.00,  13000.00, 11800.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-061', 9800.00,  13500.00, 12000.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-062', 4500.00,  6500.00,  5800.00,  'Approved', 'PEG-HQ-001'),
('BRG-BPO-063', 27000.00, 34000.00, 31000.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-064', 25000.00, 32000.00, 29000.00, 'Approved', 'PEG-HQ-001'),
('BRG-BPO-065', 26000.00, 33000.00, 29900.00, 'Approved', 'PEG-HQ-001'),
('BRG-AGG-001', 16000.00, 22000.00, 20000.00, 'Approved', 'PEG-HQ-001'),
('BRG-AGG-002', 12000.00, 17000.00, 15000.00, 'Approved', 'PEG-HQ-001'),
('BRG-AGG-003', 18000.00, 23000.00, 21000.00, 'Approved', 'PEG-HQ-001'),
('BRG-AGG-004', 68000.00, 85000.00, 78000.00, 'Approved', 'PEG-HQ-001'),
('BRG-AGG-005', 16500.00, 19500.00, 18200.00, 'Approved', 'PEG-HQ-001'),
('BRG-DRY-001', 15500.00, 20000.00, 18500.00, 'Approved', 'PEG-HQ-001'),
('BRG-DRY-002', 4800.00,  6500.00,  5800.00,  'Approved', 'PEG-HQ-001'),
('BRG-DRY-003', 4200.00,  6000.00,  5300.00,  'Approved', 'PEG-HQ-001'),
('BRG-DRY-004', 8500.00,  12000.00, 10800.00, 'Approved', 'PEG-HQ-001'),
('BRG-DRY-005', 7500.00,  10500.00, 9500.00,  'Approved', 'PEG-HQ-001'),
('BRG-DRY-006', 82000.00, 98000.00, 92000.00, 'Approved', 'PEG-HQ-001'),
('BRG-DRY-007', 18000.00, 24000.00, 21500.00, 'Approved', 'PEG-HQ-001'),
('BRG-DRY-008', 38000.00, 48000.00, 44000.00, 'Approved', 'PEG-HQ-001'),
('BRG-DRY-009', 35000.00, 44000.00, 41000.00, 'Approved', 'PEG-HQ-001'),
('BRG-DRY-010', 7300.00,  9500.00,  8800.00,  'Approved', 'PEG-HQ-001'),
('BRG-SNK-001', 9000.00,  12500.00, 11500.00, 'Approved', 'PEG-HQ-001'),
('BRG-SNK-002', 9000.00,  12500.00, 11500.00, 'Approved', 'PEG-HQ-001'),
('BRG-SNK-003', 13000.00, 17500.00, 16000.00, 'Approved', 'PEG-HQ-001'),
('BRG-SNK-004', 21000.00, 28000.00, 25500.00, 'Approved', 'PEG-HQ-001'),
('BRG-SNK-005', 14000.00, 19000.00, 17000.00, 'Approved', 'PEG-HQ-001'),
('BRG-SNK-006', 11000.00, 15000.00, 13800.00, 'Approved', 'PEG-HQ-001'),
('BRG-SNK-007', 2800.00,  4000.00,  3500.00,  'Approved', 'PEG-HQ-001'),
('BRG-SNK-008', 7500.00,  10500.00, 9500.00,  'Approved', 'PEG-HQ-001'),
('BRG-SNK-009', 6800.00,  9500.00,  8800.00,  'Approved', 'PEG-HQ-001'),
('BRG-SNK-010', 11500.00, 15500.00, 14000.00, 'Approved', 'PEG-HQ-001'),
('BRG-PST-001', 11000.00, 15000.00, 13900.00, 'Approved', 'PEG-HQ-001'),
('BRG-PST-002', 12500.00, 16500.00, 15200.00, 'Approved', 'PEG-HQ-001'),
('BRG-PST-003', 22000.00, 29000.00, 26800.00, 'Approved', 'PEG-HQ-001'),
('BRG-PST-004', 27000.00, 36000.00, 32500.00, 'Approved', 'PEG-HQ-001'),
('BRG-PST-005', 24000.00, 32000.00, 29500.00, 'Approved', 'PEG-HQ-001'),
('BRG-PST-006', 36000.00, 48000.00, 43000.00, 'Approved', 'PEG-HQ-001'),
('BRG-PST-007', 28000.00, 38000.00, 34500.00, 'Approved', 'PEG-HQ-001'),
('BRG-PST-008', 17000.00, 23000.00, 20500.00, 'Approved', 'PEG-HQ-001'),
('BRG-PST-009', 29000.00, 39500.00, 36000.00, 'Approved', 'PEG-HQ-001'),
('BRG-PST-010', 23500.00, 31000.00, 28500.00, 'Approved', 'PEG-HQ-001'),
('BRG-MED-001', 10500.00, 14000.00, 12800.00, 'Approved', 'PEG-HQ-001'),
('BRG-MED-002', 8000.00,  11500.00, 10200.00, 'Approved', 'PEG-HQ-001'),
('BRG-MED-003', 18500.00, 24000.00, 22000.00, 'Approved', 'PEG-HQ-001'),
('BRG-MED-004', 42000.00, 54000.00, 49500.00, 'Approved', 'PEG-HQ-001'),
('BRG-MED-005', 6000.00,  9000.00,  8000.00,  'Approved', 'PEG-HQ-001'),
('BRG-ROK-001', 28000.00, 34000.00, 32500.00, 'Approved', 'PEG-HQ-001'),
('BRG-ROK-002', 22000.00, 27500.00, 25800.00, 'Approved', 'PEG-HQ-001'),
('BRG-ROK-003', 27500.00, 33500.00, 31800.00, 'Approved', 'PEG-HQ-001'),
('BRG-ROK-004', 38000.00, 45000.00, 42500.00, 'Approved', 'PEG-HQ-001'),
('BRG-ROK-005', 14500.00, 19000.00, 17500.00, 'Approved', 'PEG-HQ-001'),
('BRG-HMC-001', 17000.00, 22000.00, 20500.00, 'Approved', 'PEG-HQ-001'),
('BRG-HMC-002', 16500.00, 21500.00, 19800.00, 'Approved', 'PEG-HQ-001'),
('BRG-HMC-003', 13500.00, 18000.00, 16500.00, 'Approved', 'PEG-HQ-001'),
('BRG-HMC-004', 12000.00, 16000.00, 14800.00, 'Approved', 'PEG-HQ-001'),
('BRG-HMC-005', 14000.00, 19000.00, 17500.00, 'Approved', 'PEG-HQ-001'),
('BRG-HMC-006', 11000.00, 15000.00, 13900.00, 'Approved', 'PEG-HQ-001'),
('BRG-HMC-007', 39000.00, 49000.00, 45500.00, 'Approved', 'PEG-HQ-001'),
('BRG-HMC-008', 24000.00, 31000.00, 28900.00, 'Approved', 'PEG-HQ-001'),
('BRG-HMC-009', 26000.00, 34000.00, 31500.00, 'Approved', 'PEG-HQ-001'),
('BRG-HMC-010', 12500.00, 17000.00, 15500.00, 'Approved', 'PEG-HQ-001'),
('BRG-DPR-001', 12000.00, 17000.00, 15500.00, 'Approved', 'PEG-HQ-001'),
('BRG-DPR-002', 11500.00, 16000.00, 14800.00, 'Approved', 'PEG-HQ-001'),
('BRG-DPR-003', 8000.00,  11500.00, 10500.00, 'Approved', 'PEG-HQ-001'),
('BRG-DPR-004', 3500.00,  5500.00,  4800.00,  'Approved', 'PEG-HQ-001'),
('BRG-DPR-005', 18000.00, 24000.00, 22000.00, 'Approved', 'PEG-HQ-001'),
-- Harga roti, setelah membuat kontrak dengan suplier nya
('BRG-ROT-001', 12000.00, 16000.00, 14800.00, 'Approved', 'PEG-HQ-001'),
('BRG-ROT-002', 8500.00,  12000.00, 11000.00, 'Approved', 'PEG-HQ-001'),
('BRG-ROT-003', 4500.00,  6500.00,  5800.00,  'Approved', 'PEG-HQ-001'),
('BRG-ROT-004', 13000.00, 17500.00, 16000.00, 'Approved', 'PEG-HQ-001'),
('BRG-ROT-005', 9500.00,  13500.00, 12500.00, 'Approved', 'PEG-HQ-001');

INSERT INTO mutasi_barang (id_toko_asal, id_toko_tujuan, id_barang, jumlah_mutasi) VALUES
-- Toko 2
(1, 2, 'BRG-BPO-001', 5), (1, 2, 'BRG-BPO-002', 5), (1, 2, 'BRG-BPO-011', 5), 
(1, 2, 'BRG-BPO-020', 5), (1, 2, 'BRG-BPO-021', 5), (1, 2, 'BRG-BPO-028', 5), 
(1, 2, 'BRG-BPO-029', 5), (1, 2, 'BRG-BPO-030', 5), (1, 2, 'BRG-BPO-058', 5), 
(1, 2, 'BRG-BPO-059', 5), (1, 2, 'BRG-AGG-001', 2), (1, 2, 'BRG-AGG-002', 2),
(1, 2, 'BRG-DRY-001', 5), (1, 2, 'BRG-DRY-002', 5), (1, 2, 'BRG-DRY-003', 5),
(1, 2, 'BRG-SNK-001', 7), (1, 2, 'BRG-SNK-002', 7), (1, 2, 'BRG-SNK-007', 12), 
(1, 2, 'BRG-PST-001', 5), (1, 2, 'BRG-PST-002', 5), (1, 2, 'BRG-ROK-001', 5), 
(1, 2, 'BRG-ROK-002', 5), (1, 2, 'BRG-ROK-005', 5), (1, 2, 'BRG-AGG-003', 3), 
(1, 2, 'BRG-AGG-005', 2),
-- Toko 3
(1, 3, 'BRG-BPO-001', 5), (1, 3, 'BRG-BPO-002', 5), (1, 3, 'BRG-BPO-011', 5), 
(1, 3, 'BRG-BPO-020', 5), (1, 3, 'BRG-BPO-021', 5), (1, 3, 'BRG-BPO-028', 5), 
(1, 3, 'BRG-BPO-029', 5), (1, 3, 'BRG-BPO-030', 5), (1, 3, 'BRG-BPO-058', 5), 
(1, 3, 'BRG-BPO-059', 5), (1, 3, 'BRG-AGG-001', 2), (1, 3, 'BRG-AGG-002', 2),
(1, 3, 'BRG-DRY-001', 5), (1, 3, 'BRG-DRY-002', 5), (1, 3, 'BRG-DRY-003', 5),
(1, 3, 'BRG-SNK-001', 7), (1, 3, 'BRG-SNK-002', 7), (1, 3, 'BRG-SNK-007', 12), 
(1, 3, 'BRG-PST-001', 5), (1, 3, 'BRG-PST-002', 5), (1, 3, 'BRG-ROK-001', 5), 
(1, 3, 'BRG-ROK-002', 5), (1, 3, 'BRG-ROK-005', 5), (1, 3, 'BRG-AGG-003', 3), 
(1, 3, 'BRG-AGG-005', 2);
-- toko 4
INSERT INTO mutasi_barang (id_toko_asal, id_toko_tujuan, id_barang, jumlah_mutasi) VALUES
(1, 4, 'BRG-BPO-001', 3), (1, 4, 'BRG-BPO-002', 3), (1, 4, 'BRG-BPO-003', 3), (1, 4, 'BRG-BPO-004', 3), (1, 4, 'BRG-BPO-005', 3),
(1, 4, 'BRG-BPO-006', 3), (1, 4, 'BRG-BPO-007', 3), (1, 4, 'BRG-BPO-008', 3), (1, 4, 'BRG-BPO-009', 3), (1, 4, 'BRG-BPO-010', 3),
(1, 4, 'BRG-BPO-011', 3), (1, 4, 'BRG-BPO-012', 3), (1, 4, 'BRG-BPO-013', 3), (1, 4, 'BRG-BPO-014', 3), (1, 4, 'BRG-BPO-015', 3),
(1, 4, 'BRG-BPO-016', 3), (1, 4, 'BRG-BPO-017', 3), (1, 4, 'BRG-BPO-018', 3), (1, 4, 'BRG-BPO-019', 3), (1, 4, 'BRG-BPO-020', 3),
(1, 4, 'BRG-BPO-021', 3), (1, 4, 'BRG-BPO-022', 3), (1, 4, 'BRG-BPO-023', 3), (1, 4, 'BRG-BPO-024', 3), (1, 4, 'BRG-BPO-025', 3),
(1, 4, 'BRG-BPO-026', 3), (1, 4, 'BRG-BPO-027', 3), (1, 4, 'BRG-BPO-028', 3), (1, 4, 'BRG-BPO-029', 3), (1, 4, 'BRG-BPO-030', 3),
(1, 4, 'BRG-BPO-031', 3), (1, 4, 'BRG-BPO-032', 3), (1, 4, 'BRG-BPO-033', 3), (1, 4, 'BRG-BPO-034', 3), (1, 4, 'BRG-BPO-035', 3),
(1, 4, 'BRG-BPO-036', 3), (1, 4, 'BRG-BPO-037', 3), (1, 4, 'BRG-BPO-038', 3), (1, 4, 'BRG-BPO-039', 3), (1, 4, 'BRG-BPO-040', 3),
(1, 4, 'BRG-BPO-041', 3), (1, 4, 'BRG-BPO-042', 3), (1, 4, 'BRG-BPO-043', 3), (1, 4, 'BRG-BPO-044', 3), (1, 4, 'BRG-BPO-045', 3),
(1, 4, 'BRG-BPO-046', 3), (1, 4, 'BRG-BPO-047', 3), (1, 4, 'BRG-BPO-048', 3), (1, 4, 'BRG-BPO-049', 3), (1, 4, 'BRG-BPO-050', 3),
(1, 4, 'BRG-BPO-051', 3), (1, 4, 'BRG-BPO-052', 3), (1, 4, 'BRG-BPO-053', 3), (1, 4, 'BRG-BPO-054', 3), (1, 4, 'BRG-BPO-055', 3),
(1, 4, 'BRG-BPO-056', 3), (1, 4, 'BRG-BPO-057', 3), (1, 4, 'BRG-BPO-058', 3), (1, 4, 'BRG-BPO-059', 3), (1, 4, 'BRG-BPO-060', 3),
(1, 4, 'BRG-BPO-061', 3), (1, 4, 'BRG-BPO-062', 3), (1, 4, 'BRG-BPO-063', 3), (1, 4, 'BRG-BPO-064', 3), (1, 4, 'BRG-BPO-065', 3),
(1, 4, 'BRG-AGG-001', 1), (1, 4, 'BRG-AGG-002', 1),
(1, 4, 'BRG-DRY-001', 3), (1, 4, 'BRG-DRY-002', 3), (1, 4, 'BRG-DRY-003', 3), (1, 4, 'BRG-DRY-004', 3), (1, 4, 'BRG-DRY-005', 3),
(1, 4, 'BRG-DRY-006', 3), (1, 4, 'BRG-DRY-007', 3), (1, 4, 'BRG-DRY-008', 3), (1, 4, 'BRG-DRY-009', 3), (1, 4, 'BRG-DRY-010', 3),
(1, 4, 'BRG-SNK-001', 4), (1, 4, 'BRG-SNK-002', 4), (1, 4, 'BRG-SNK-003', 4), (1, 4, 'BRG-SNK-004', 4), (1, 4, 'BRG-SNK-005', 4),
(1, 4, 'BRG-SNK-006', 4), (1, 4, 'BRG-SNK-007', 6), (1, 4, 'BRG-SNK-008', 6), (1, 4, 'BRG-SNK-009', 6), (1, 4, 'BRG-SNK-010', 3),
(1, 4, 'BRG-PST-001', 3), (1, 4, 'BRG-PST-002', 3), (1, 4, 'BRG-PST-003', 3), (1, 4, 'BRG-PST-004', 3), (1, 4, 'BRG-PST-005', 3),
(1, 4, 'BRG-PST-006', 3), (1, 4, 'BRG-PST-007', 3), (1, 4, 'BRG-PST-008', 3), (1, 4, 'BRG-PST-009', 3), (1, 4, 'BRG-PST-010', 3),
(1, 4, 'BRG-MED-001', 2), (1, 4, 'BRG-MED-002', 2), (1, 4, 'BRG-MED-003', 2), (1, 4, 'BRG-MED-004', 2), (1, 4, 'BRG-MED-005', 2),
(1, 4, 'BRG-ROK-001', 3), (1, 4, 'BRG-ROK-002', 3), (1, 4, 'BRG-ROK-003', 3), (1, 4, 'BRG-ROK-004', 3), (1, 4, 'BRG-ROK-005', 3),
(1, 4, 'BRG-HMC-001', 3), (1, 4, 'BRG-HMC-002', 3), (1, 4, 'BRG-HMC-003', 3), (1, 4, 'BRG-HMC-004', 3), (1, 4, 'BRG-HMC-005', 3),
(1, 4, 'BRG-HMC-006', 3), (1, 4, 'BRG-HMC-007', 2), (1, 4, 'BRG-HMC-008', 2), (1, 4, 'BRG-HMC-009', 2), (1, 4, 'BRG-HMC-010', 2),
(1, 4, 'BRG-DPR-001', 2), (1, 4, 'BRG-DPR-002', 2), (1, 4, 'BRG-DPR-003', 3), (1, 4, 'BRG-DPR-004', 3), (1, 4, 'BRG-DPR-005', 3),
(1, 4, 'BRG-AGG-003', 2), (1, 4, 'BRG-AGG-004', 2), (1, 4, 'BRG-AGG-005', 2);
-- Toko5
INSERT INTO mutasi_barang (id_toko_asal, id_toko_tujuan, id_barang, jumlah_mutasi) VALUES
(1, 5, 'BRG-BPO-001', 3), (1, 5, 'BRG-BPO-002', 3), (1, 5, 'BRG-BPO-003', 3), (1, 5, 'BRG-BPO-004', 3), (1, 5, 'BRG-BPO-005', 3),
(1, 5, 'BRG-BPO-006', 3), (1, 5, 'BRG-BPO-007', 3), (1, 5, 'BRG-BPO-008', 3), (1, 5, 'BRG-BPO-009', 3), (1, 5, 'BRG-BPO-010', 3),
(1, 5, 'BRG-BPO-011', 3), (1, 5, 'BRG-BPO-012', 3), (1, 5, 'BRG-BPO-013', 3), (1, 5, 'BRG-BPO-014', 3), (1, 5, 'BRG-BPO-015', 3),
(1, 5, 'BRG-BPO-016', 3), (1, 5, 'BRG-BPO-017', 3), (1, 5, 'BRG-BPO-018', 3), (1, 5, 'BRG-BPO-019', 3), (1, 5, 'BRG-BPO-020', 3),
(1, 5, 'BRG-BPO-021', 3), (1, 5, 'BRG-BPO-022', 3), (1, 5, 'BRG-BPO-023', 3), (1, 5, 'BRG-BPO-024', 3), (1, 5, 'BRG-BPO-025', 3),
(1, 5, 'BRG-BPO-026', 3), (1, 5, 'BRG-BPO-027', 3), (1, 5, 'BRG-BPO-028', 3), (1, 5, 'BRG-BPO-029', 3), (1, 5, 'BRG-BPO-030', 3),
(1, 5, 'BRG-BPO-031', 3), (1, 5, 'BRG-BPO-032', 3), (1, 5, 'BRG-BPO-033', 3), (1, 5, 'BRG-BPO-034', 3), (1, 5, 'BRG-BPO-035', 3),
(1, 5, 'BRG-BPO-036', 3), (1, 5, 'BRG-BPO-037', 3), (1, 5, 'BRG-BPO-038', 3), (1, 5, 'BRG-BPO-039', 3), (1, 5, 'BRG-BPO-040', 3),
(1, 5, 'BRG-BPO-041', 3), (1, 5, 'BRG-BPO-042', 3), (1, 5, 'BRG-BPO-043', 3), (1, 5, 'BRG-BPO-044', 3), (1, 5, 'BRG-BPO-045', 3),
(1, 5, 'BRG-BPO-046', 3), (1, 5, 'BRG-BPO-047', 3), (1, 5, 'BRG-BPO-048', 3), (1, 5, 'BRG-BPO-049', 3), (1, 5, 'BRG-BPO-050', 3),
(1, 5, 'BRG-BPO-051', 3), (1, 5, 'BRG-BPO-052', 3), (1, 5, 'BRG-BPO-053', 3), (1, 5, 'BRG-BPO-054', 3), (1, 5, 'BRG-BPO-055', 3),
(1, 5, 'BRG-BPO-056', 3), (1, 5, 'BRG-BPO-057', 3), (1, 5, 'BRG-BPO-058', 3), (1, 5, 'BRG-BPO-059', 3), (1, 5, 'BRG-BPO-060', 3),
(1, 5, 'BRG-BPO-061', 3), (1, 5, 'BRG-BPO-062', 3), (1, 5, 'BRG-BPO-063', 3), (1, 5, 'BRG-BPO-064', 3), (1, 5, 'BRG-BPO-065', 3),
(1, 5, 'BRG-AGG-001', 1), (1, 5, 'BRG-AGG-002', 1),
(1, 5, 'BRG-DRY-001', 3), (1, 5, 'BRG-DRY-002', 3), (1, 5, 'BRG-DRY-003', 3), (1, 5, 'BRG-DRY-004', 3), (1, 5, 'BRG-DRY-005', 3),
(1, 5, 'BRG-DRY-006', 3), (1, 5, 'BRG-DRY-007', 3), (1, 5, 'BRG-DRY-008', 3), (1, 5, 'BRG-DRY-009', 3), (1, 5, 'BRG-DRY-010', 3),
(1, 5, 'BRG-SNK-001', 4), (1, 5, 'BRG-SNK-002', 4), (1, 5, 'BRG-SNK-003', 4), (1, 5, 'BRG-SNK-004', 4), (1, 5, 'BRG-SNK-005', 4),
(1, 5, 'BRG-SNK-006', 4), (1, 5, 'BRG-SNK-007', 6), (1, 5, 'BRG-SNK-008', 6), (1, 5, 'BRG-SNK-009', 6), (1, 5, 'BRG-SNK-010', 3),
(1, 5, 'BRG-PST-001', 3), (1, 5, 'BRG-PST-002', 3), (1, 5, 'BRG-PST-003', 3), (1, 5, 'BRG-PST-004', 3), (1, 5, 'BRG-PST-005', 3),
(1, 5, 'BRG-PST-006', 3), (1, 5, 'BRG-PST-007', 3), (1, 5, 'BRG-PST-008', 3), (1, 5, 'BRG-PST-009', 3), (1, 5, 'BRG-PST-010', 3),
(1, 5, 'BRG-MED-001', 2), (1, 5, 'BRG-MED-002', 2), (1, 5, 'BRG-MED-003', 2), (1, 5, 'BRG-MED-004', 2), (1, 5, 'BRG-MED-005', 2),
(1, 5, 'BRG-ROK-001', 3), (1, 5, 'BRG-ROK-002', 3), (1, 5, 'BRG-ROK-003', 3), (1, 5, 'BRG-ROK-004', 3), (1, 5, 'BRG-ROK-005', 3),
(1, 5, 'BRG-HMC-001', 3), (1, 5, 'BRG-HMC-002', 3), (1, 5, 'BRG-HMC-003', 3), (1, 5, 'BRG-HMC-004', 3), (1, 5, 'BRG-HMC-005', 3),
(1, 5, 'BRG-HMC-006', 3), (1, 5, 'BRG-HMC-007', 2), (1, 5, 'BRG-HMC-008', 2), (1, 5, 'BRG-HMC-009', 2), (1, 5, 'BRG-HMC-010', 2),
(1, 5, 'BRG-DPR-001', 2), (1, 5, 'BRG-DPR-002', 2), (1, 5, 'BRG-DPR-003', 3), (1, 5, 'BRG-DPR-004', 3), (1, 5, 'BRG-DPR-005', 3),
(1, 5, 'BRG-AGG-003', 2), (1, 5, 'BRG-AGG-004', 2), (1, 5, 'BRG-AGG-005', 2);

INSERT INTO absensi_pegawai (id_pegawai, tanggal, jam_masuk, jam_keluar, status_kehadiran, keterangan) VALUES 
-- Manager (full day)
('PEG-SM1-01', '2026-06-17', '06:30:00', '22:00:00', 'Hadir', 'Manager Toko 2 (Budi Santoso)'),
('PEG-SM2-01', '2026-06-17', '06:30:00', '22:00:00', 'Hadir', 'Manager Toko 3 (Dimas Prasetyo)'),
('PEG-SS1-01', '2026-06-17', '06:00:00', '22:00:00', 'Hadir', 'Manager Toko 4 (Andi Wijaya)'),
('PEG-SS2-01', '2026-06-17', '06:00:00', '22:30:00', 'Hadir', 'Manager Toko 5 (M. Faisal)'),
('PEG-DC-001', '2026-06-17', '07:00:00', '19:00:00', 'Hadir', 'Manager Gudang (Rian Hidayat)'),
-- shift pagi
('PEG-SM1-02', '2026-06-17', '06:45:00', '14:00:00', 'Hadir', 'Kasir Toko 2 Pagi (Siti Rahma)'),
('PEG-SM2-02', '2026-06-17', '06:45:00', '14:00:00', 'Hadir', 'Kasir Toko 3 Pagi (Eko Wahyudi)'),
('PEG-SS1-02', '2026-06-17', '06:15:00', '14:00:00', 'Hadir', 'Kasir Toko 4 Pagi (Dewi Lestari)'),
('PEG-SS2-02', '2026-06-17', '06:15:00', '14:00:00', 'Hadir', 'Kasir Toko 5 Pagi (Nita Amelia)'),
-- Sfift malam
('PEG-SM1-03', '2026-06-17', '13:45:00', '22:00:00', 'Hadir', 'Kasir Toko 2 Malam (Agus Prayitno)'),
('PEG-SM2-03', '2026-06-17', '13:45:00', '22:00:00', 'Hadir', 'Kasir Toko 3 Malam (Fitriani)'),
('PEG-SS1-03', '2026-06-17', '13:45:00', '22:00:00', 'Hadir', 'Kasir Toko 4 Malam (Iwan Setiawan)'),
('PEG-SS2-03', '2026-06-17', '13:45:00', '22:00:00', 'Hadir', 'Kasir Toko 5 Malam (Oki Lukman)');

-- Setoran roti dari suplier langsung ke toko
UPDATE stok_lokasi 
SET stok_display_rak = stok_display_rak + 10
WHERE id_toko = 2 AND id_barang = 'BRG-ROT-001';

UPDATE stok_lokasi 
SET stok_display_rak = stok_display_rak + 15
WHERE id_toko = 2 AND id_barang = 'BRG-ROT-002';

-- 2. Toko 3 
UPDATE stok_lokasi 
SET stok_display_rak = stok_display_rak + 10
WHERE id_toko = 3 AND id_barang = 'BRG-ROT-001';

UPDATE stok_lokasi 
SET stok_display_rak = stok_display_rak + 15
WHERE id_toko = 3 AND id_barang = 'BRG-ROT-002';

-- 3. Toko 4 
UPDATE stok_lokasi 
SET stok_display_rak = stok_display_rak + 25
WHERE id_toko = 4 AND id_barang = 'BRG-ROT-001';

UPDATE stok_lokasi 
SET stok_display_rak = stok_display_rak + 30
WHERE id_toko = 4 AND id_barang = 'BRG-ROT-002';

-- 4. Toko 5 
UPDATE stok_lokasi 
SET stok_display_rak = stok_display_rak + 40
WHERE id_toko = 5 AND id_barang = 'BRG-ROT-001';

UPDATE stok_lokasi 
SET stok_display_rak = stok_display_rak + 50
WHERE id_toko = 5 AND id_barang = 'BRG-ROT-002';

-- Diskon hari pertama buka toko
INSERT INTO kupon_promo (id_kupon, nama_promo, tipe_potongan, potongan_harga, minimal_pembelian, tanggal_kadaluarsa) VALUES
('PROMO-UNTUNG', 'Diskon Perdana 5 Persen', 'PERSENTASE', 5.00, 75000.00, '2026-06-30');

INSERT INTO pelanggan (id_pelanggan, nama_pelanggan, no_hp, total_poin_tersimpan) VALUES 
('PLG-001', 'Budi Hartono', '081234567890', 0),
('PLG-002', 'Siti Aminah', '081298765432', 0),
('PLG-003', 'Andi Pratama', '085711223344', 0);

INSERT INTO penjualan (id_penjualan, id_toko, id_kasir, id_pelanggan, tgl_transaksi, id_metode, total_belanja_kotor, total_potongan_diskon, total_bayar_bersih, poin_didapat) VALUES 
('PJ02-260617-001', 2, 'PEG-SM1-02', 'PLG-001', '2026-06-17 10:00:00', 1, 73000.00, 3650.00, 69350.00, 0),
('PJ02-260617-002', 2, 'PEG-SM1-02', 'PLG-001', '2026-06-17 13:00:00', 2, 95000.00, 4750.00, 90250.00, 0),
('PJ02-260617-003', 2, 'PEG-SM1-03', NULL,      '2026-06-17 15:15:00', 3, 34000.00, 0.00, 34000.00, 0),
('PJ02-260617-004', 2, 'PEG-SM1-03', NULL,      '2026-06-17 15:45:00', 1, 45000.00, 0.00, 45000.00, 0),

('PJ03-260617-001', 3, 'PEG-SM2-02', 'PLG-002', '2026-06-17 11:00:00', 1, 79000.00, 3950.00, 75050.00, 0),
('PJ03-260617-002', 3, 'PEG-SM2-03', NULL,      '2026-06-17 16:20:00', 3, 34000.00, 0.00, 34000.00, 0),

('PJ04-260617-001', 4, 'PEG-SS1-02', 'PLG-003', '2026-06-17 12:15:00', 2, 118000.00, 5900.00, 112100.00, 0),
('PJ04-260617-002', 4, 'PEG-SS1-03', NULL,      '2026-06-17 18:30:00', 1, 70000.00, 3500.00, 66500.00, 0),

('PJ05-260617-001', 5, 'PEG-SS2-02', NULL,      '2026-06-17 14:10:00', 3, 118000.00, 5900.00, 112100.00, 0),
('PJ05-260617-002', 5, 'PEG-SS2-03', NULL,      '2026-06-17 19:15:00', 1, 45000.00, 0.00, 45000.00, 0);

INSERT INTO detail_penjualan (id_penjualan, id_barang, jumlah_beli, harga_satuan_jual) VALUES
-- Detail toko 2 
('PJ02-260617-001', 'BRG-BPO-001', 1, 28000.00), 
('PJ02-260617-001', 'BRG-SNK-007', 2, 17000.00),
('PJ02-260617-002', 'BRG-BPO-001', 1, 28000.00), 
('PJ02-260617-002', 'BRG-SNK-007', 2, 17000.00), 
('PJ02-260617-002', 'BRG-BPO-011', 1, 33000.00),
('PJ02-260617-003', 'BRG-SNK-007', 2, 17000.00),
('PJ02-260617-004', 'BRG-BPO-002', 1, 45000.00),

-- Detail toko 3 
('PJ03-260617-001', 'BRG-BPO-001', 1, 28000.00), 
('PJ03-260617-001', 'BRG-BPO-002', 1, 51000.00), 
('PJ03-260617-002', 'BRG-SNK-007', 2, 17000.00),

-- Detail toko 4 
('PJ04-260617-001', 'BRG-BPO-001', 1, 28000.00), 
('PJ04-260617-001', 'BRG-DRY-001', 1, 45000.00), 
('PJ04-260617-001', 'BRG-HMC-001', 1, 25000.00), 
('PJ04-260617-001', 'BRG-DPR-001', 1, 20000.00),
('PJ04-260617-002', 'BRG-DRY-001', 1, 45000.00), 
('PJ04-260617-002', 'BRG-HMC-001', 1, 25000.00),

-- Detail toko 5 
('PJ05-260617-001', 'BRG-BPO-001', 1, 28000.00), 
('PJ05-260617-001', 'BRG-DRY-001', 1, 45000.00), 
('PJ05-260617-001', 'BRG-HMC-001', 1, 25000.00), 
('PJ05-260617-001', 'BRG-DPR-001', 1, 20000.00),
('PJ05-260617-002', 'BRG-DRY-001', 1, 45000.00);

-- Setoran uang ke pusat
INSERT INTO setoran_toko_ke_pusat (id_toko, jumlah_setoran, metode_setoran, status_verifikasi) VALUES 
(2, 238600.00, 'Cash', 'Pending'), 
(3, 109050.00, 'Cash', 'Pending'), 
(4, 178600.00, 'Transfer Bank', 'Pending'), 
(5, 157100.00, 'Cash', 'Pending');

-- Persetujuan setoran oleh manager pusat
UPDATE setoran_toko_ke_pusat 
SET status_verifikasi = 'Approved', 
    id_manager_pusat = 'PEG-HQ-001', 
    catatan = 'Audit harian: Total setoran sesuai dengan rekap transaksi POS.'
WHERE id_setoran IN (1, 2, 3, 4);

INSERT INTO log_barang_bermasalah (id_toko, id_barang, jumlah_rusak, kategori_masalah, penanggung_jawab, catatan) 
VALUES (5, 'BRG-DRY-001', 1, 'Kelalaian Toko', 'Toko', 'Pecah disenggol troli konsumen di koridor 2. PJ Shift Malam: Oki Lukman (PEG-SS2-03)'
);

-- Ada kenaikan harga pasar untuk garam, jadi toko juga ikut menaikkan harga jual nya
UPDATE master_harga_pusat 
SET harga_modal_beli = 5000.00, 
    harga_jual_express = 7500.00,
    harga_jual_reguler = 6700.00,
    status_disetujui = 'Approved',
    id_manager_pusat = 'PEG-HQ-001'
WHERE id_barang = 'BRG-BPO-031';

UPDATE master_harga_pusat 
SET harga_modal_beli = 4800.00, 
    harga_jual_express = 7300.00,
    harga_jual_reguler = 6400.00,
    status_disetujui = 'Approved',
    id_manager_pusat = 'PEG-HQ-001'
WHERE id_barang = 'BRG-BPO-032';

-- Query

-- Menampilkan barang di toko mana saja yang stoknya di bawah batas minimal
SELECT 
    t.nama_toko, 
    b.nama_brand_produk, 
    s.stok_display_rak AS stok_saat_ini, 
    s.batas_stok_minimal
FROM stok_lokasi s
JOIN toko t ON s.id_toko = t.id_toko
JOIN barang b ON s.id_barang = b.id_barang
WHERE s.stok_display_rak <= s.batas_stok_minimal;

-- Total nilai penjualan berdasarkan metode pembayaran
SELECT 
    m.nama_metode, 
    COUNT(p.id_penjualan) AS jumlah_transaksi,
    SUM(p.total_bayar_bersih) AS total_pendapatan
FROM penjualan p
JOIN metode_pembayaran m ON p.id_metode = m.id_metode
GROUP BY m.nama_metode;

-- Melihat kupon yang masih berlaku hari ini
SELECT * FROM kupon_promo 
WHERE tanggal_kadaluarsa >= CURDATE();

-- Melihat riwayat barang rusak/bermasalah di semua toko
SELECT 
    t.nama_toko, 
    b.nama_brand_produk, 
    l.jumlah_rusak, 
    l.kategori_masalah, 
    l.tanggal_ditemukan
FROM log_barang_bermasalah l
JOIN toko t ON l.id_toko = t.id_toko
JOIN barang b ON l.id_barang = b.id_barang
ORDER BY l.tanggal_ditemukan DESC;

-- Melihat daftar pegawai per toko beserta jabatan dan status aktifnya
SELECT 
    p.nama_pegawai, 
    p.status_jabatan, 
    t.nama_toko,
    p.status_aktif
FROM pegawai p
JOIN toko t ON p.id_toko = t.id_toko
WHERE p.status_aktif = 1;


