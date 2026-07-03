-- ============================================
-- SEED DATA: Server Wilayah Jawa
-- Pusat produksi: Beras, Tebu, Bawang Merah, Tembakau
-- ============================================

INSERT INTO komoditas (id, nama_komoditas, kategori, satuan) VALUES
    (1,  'Beras',        'Pangan Pokok', 'kg'),
    (2,  'Jagung',       'Pangan Pokok', 'kg'),
    (4,  'Cabai Merah',  'Sayuran',      'kg'),
    (5,  'Cabai Rawit',  'Sayuran',      'kg'),
    (6,  'Bawang Merah', 'Sayuran',      'kg'),
    (8,  'Kentang',      'Sayuran',      'kg'),
    (9,  'Wortel',       'Sayuran',      'kg'),
    (10, 'Kopi Arabika', 'Perkebunan',   'kg'),
    (15, 'Tebu',         'Perkebunan',   'kg');

INSERT INTO petani (id_petani, nama, alamat, luas_lahan, no_telepon, wilayah_id) VALUES
    ('JWA001', 'Slamet Riyadi',    'Ds. Sumberejo, Kediri',         3.5, '081234567001', 1),
    ('JWA002', 'Kartini Wulandari','Ds. Cipanas, Cianjur',          2.0, '081234567002', 1),
    ('JWA003', 'Suparman Hadi',    'Ds. Tegalrejo, Magelang',       4.0, '081234567003', 1),
    ('JWA004', 'Dewi Sartika',     'Ds. Brebes, Brebes',            1.5, '081234567004', 1),
    ('JWA005', 'Sutrisno',         'Ds. Jatiroto, Lumajang',        5.0, '081234567005', 1);

INSERT INTO stok (komoditas_id, jumlah, is_replicated) VALUES
    (1,  250000.00, true),
    (2,   85000.00, true),
    (4,   12500.00, true),
    (5,    8700.00, true),
    (6,   22000.00, true),
    (8,   18000.00, true),
    (9,   15000.00, true),
    (10,   5500.00, true),
    (15, 180000.00, true);

INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas) VALUES
    ('JWA001', 1,  3000.00, '2026-06-15', 'premium'),
    ('JWA001', 15, 5000.00, '2026-06-20', 'standar'),
    ('JWA002', 1,  2000.00, '2026-06-18', 'premium'),
    ('JWA003', 1,  4000.00, '2026-06-22', 'standar'),
    ('JWA004', 6,  1500.00, '2026-06-25', 'premium'),
    ('JWA005', 15, 6000.00, '2026-06-28', 'standar');

INSERT INTO pengiriman (komoditas_id, tujuan_wilayah, jumlah, status) VALUES
    (1,  2, 15000.00, 'dikirim'),
    (1,  4, 10000.00, 'dikirim'),
    (6,  3,  5000.00, 'direncanakan');
