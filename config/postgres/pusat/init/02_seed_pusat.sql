-- ============================================
-- SEED DATA: Server Pusat
-- ============================================

-- Master komoditas pertanian
INSERT INTO komoditas (id, nama_komoditas, kategori, satuan, deskripsi) VALUES
    (1, 'Beras',           'Pangan Pokok',  'kg', 'Beras putih kualitas premium'),
    (2, 'Jagung',          'Pangan Pokok',  'kg', 'Jagung pipil kering'),
    (3, 'Kedelai',         'Palawija',      'kg', 'Kedelai lokal varietas unggul'),
    (4, 'Cabai Merah',     'Sayuran',       'kg', 'Cabai merah keriting segar'),
    (5, 'Cabai Rawit',     'Sayuran',       'kg', 'Cabai rawit hijau/merah'),
    (6, 'Bawang Merah',    'Sayuran',       'kg', 'Bawang merah brebes'),
    (7, 'Bawang Putih',    'Sayuran',       'kg', 'Bawang putih kating'),
    (8, 'Kentang',         'Sayuran',       'kg', 'Kentang granola'),
    (9, 'Wortel',          'Sayuran',       'kg', 'Wortel lokal segar'),
    (10, 'Kopi Arabika',   'Perkebunan',    'kg', 'Kopi arabika specialty grade'),
    (11, 'Kopi Robusta',   'Perkebunan',    'kg', 'Kopi robusta fermentasi'),
    (12, 'Kakao',          'Perkebunan',    'kg', 'Biji kakao fermentasi kering'),
    (13, 'Kelapa Sawit',   'Perkebunan',    'kg', 'Tandan buah segar kelapa sawit'),
    (14, 'Karet',          'Perkebunan',    'kg', 'Karet alam SIR 20'),
    (15, 'Tebu',           'Perkebunan',    'kg', 'Tebu varietas unggul');

-- Master wilayah
INSERT INTO wilayah (id, nama_wilayah, kode_wilayah, ibukota) VALUES
    (1, 'Jawa',      'JWA', 'Surabaya'),
    (2, 'Sumatera',  'SMT', 'Palembang'),
    (3, 'Kalimantan','KLM', 'Banjarmasin'),
    (4, 'Sulawesi',  'SLW', 'Makassar'),
    (5, 'Papua',     'PPA', 'Jayapura');

-- Harga patokan nasional (per tanggal 1 Juli 2026)
INSERT INTO harga_patokan (komoditas_id, harga, tanggal_berlaku, wilayah_id) VALUES
    (1,  15000, '2026-07-01', NULL),
    (2,   8500, '2026-07-01', NULL),
    (3,  12000, '2026-07-01', NULL),
    (4,  45000, '2026-07-01', NULL),
    (5,  55000, '2026-07-01', NULL),
    (6,  38000, '2026-07-01', NULL),
    (7,  42000, '2026-07-01', NULL),
    (8,  18000, '2026-07-01', NULL),
    (9,  14000, '2026-07-01', NULL),
    (10, 85000, '2026-07-01', NULL),
    (11, 65000, '2026-07-01', NULL),
    (12, 35000, '2026-07-01', NULL),
    (13,  2800, '2026-07-01', NULL),
    (14, 22000, '2026-07-01', NULL),
    (15,  1500, '2026-07-01', NULL);

SELECT setval('komoditas_id_seq', 15);
SELECT setval('wilayah_id_seq', 5);
