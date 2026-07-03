-- ============================================
-- SEED DATA: Server Wilayah Sumatera
-- Pusat produksi: Kelapa Sawit, Karet, Kopi Robusta
-- ============================================

INSERT INTO komoditas (id, nama_komoditas, kategori, satuan) VALUES
    (1,  'Beras',        'Pangan Pokok', 'kg'),
    (2,  'Jagung',       'Pangan Pokok', 'kg'),
    (3,  'Kedelai',      'Palawija',     'kg'),
    (7,  'Bawang Putih', 'Sayuran',      'kg'),
    (10, 'Kopi Arabika', 'Perkebunan',   'kg'),
    (11, 'Kopi Robusta', 'Perkebunan',   'kg'),
    (13, 'Kelapa Sawit', 'Perkebunan',   'kg'),
    (14, 'Karet',        'Perkebunan',   'kg');

INSERT INTO petani (id_petani, nama, alamat, luas_lahan, no_telepon, wilayah_id) VALUES
    ('SMT001', 'M. Syahputra',   'Ds. Pematang Siantar',           8.0, '081234568001', 2),
    ('SMT002', 'Fatimah Zahra',  'Ds. Lahat, Sumatera Selatan',    5.0, '081234568002', 2),
    ('SMT003', 'Ahmad Dahlan',   'Ds. Rantau, Aceh Tamiang',       12.0,'081234568003', 2),
    ('SMT004', 'Nurhayati',      'Ds. Lampung Tengah',             6.5, '081234568004', 2),
    ('SMT005', 'Bambang Irawan', 'Ds. Jambi, Muaro Jambi',         7.0, '081234568005', 2);

INSERT INTO stok (komoditas_id, jumlah, is_replicated) VALUES
    (1,   95000.00, true),
    (2,   45000.00, true),
    (3,   12000.00, true),
    (7,    8000.00, true),
    (10,   3500.00, true),
    (11,  12000.00, true),
    (13, 450000.00, true),
    (14,  82000.00, true);

INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas) VALUES
    ('SMT001', 13, 8000.00, '2026-06-12', 'standar'),
    ('SMT001', 14, 2000.00, '2026-06-14', 'premium'),
    ('SMT002', 13, 5000.00, '2026-06-16', 'standar'),
    ('SMT003', 13, 12000.00,'2026-06-20', 'standar'),
    ('SMT004', 11, 1500.00, '2026-06-22', 'premium'),
    ('SMT005', 14, 3000.00, '2026-06-25', 'premium');

INSERT INTO pengiriman (komoditas_id, tujuan_wilayah, jumlah, status) VALUES
    (13, 3, 25000.00, 'dikirim'),
    (11, 1,  5000.00, 'direncanakan');
