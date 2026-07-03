-- ============================================
-- SEED DATA: Server Wilayah Papua
-- Pusat produksi: Kopi Arabika, Kakao, Kelapa
-- ============================================

INSERT INTO komoditas (id, nama_komoditas, kategori, satuan) VALUES
    (1,  'Beras',        'Pangan Pokok', 'kg'),
    (2,  'Jagung',       'Pangan Pokok', 'kg'),
    (5,  'Cabai Rawit',  'Sayuran',      'kg'),
    (10, 'Kopi Arabika', 'Perkebunan',   'kg'),
    (12, 'Kakao',        'Perkebunan',   'kg'),
    (13, 'Kelapa Sawit', 'Perkebunan',   'kg');

INSERT INTO petani (id_petani, nama, alamat, luas_lahan, no_telepon, wilayah_id) VALUES
    ('PPA001', 'Markus Wenda',    'Ds. Wamena, Lembah Baliem',      3.0, '081234571001', 5),
    ('PPA002', 'Yuliana Tabuni',  'Ds. Jayawijaya',                 2.5, '081234571002', 5),
    ('PPA003', 'Petrus Kogoya',   'Ds. Nabire, Papua Tengah',       4.0, '081234571003', 5),
    ('PPA004', 'Maria Yoku',      'Ds. Merauke, Papua Selatan',     5.0, '081234571004', 5);

INSERT INTO stok (komoditas_id, jumlah, is_replicated) VALUES
    (1,   12000.00, true),
    (2,   15000.00, true),
    (5,    1800.00, true),
    (10,   8500.00, true),
    (12,  12000.00, true),
    (13,  45000.00, true);

INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas) VALUES
    ('PPA001', 10,  800.00, '2026-06-05', 'premium'),
    ('PPA001', 5,   300.00, '2026-06-08', 'standar'),
    ('PPA002', 10,  600.00, '2026-06-12', 'premium'),
    ('PPA003', 12, 1500.00, '2026-06-18', 'standar'),
    ('PPA004', 13, 4000.00, '2026-06-22', 'standar');

INSERT INTO pengiriman (komoditas_id, tujuan_wilayah, jumlah, status) VALUES
    (10, 1, 2000.00, 'direncanakan'),
    (12, 4, 3000.00, 'direncanakan');
