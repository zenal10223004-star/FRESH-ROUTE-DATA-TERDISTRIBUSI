-- ============================================
-- SEED DATA: Server Wilayah Sulawesi
-- Pusat produksi: Kakao, Kopi, Jagung, Kelapa
-- ============================================

INSERT INTO komoditas (id, nama_komoditas, kategori, satuan) VALUES
    (1,  'Beras',        'Pangan Pokok', 'kg'),
    (2,  'Jagung',       'Pangan Pokok', 'kg'),
    (4,  'Cabai Merah',  'Sayuran',      'kg'),
    (5,  'Cabai Rawit',  'Sayuran',      'kg'),
    (10, 'Kopi Arabika', 'Perkebunan',   'kg'),
    (11, 'Kopi Robusta', 'Perkebunan',   'kg'),
    (12, 'Kakao',        'Perkebunan',   'kg'),
    (13, 'Kelapa Sawit', 'Perkebunan',   'kg');

INSERT INTO petani (id_petani, nama, alamat, luas_lahan, no_telepon, wilayah_id) VALUES
    ('SLW001', 'Hasanuddin',     'Ds. Toraja Utara',                4.0, '081234570001', 4),
    ('SLW002', 'Sitti Rahma',    'Ds. Luwu Timur',                  3.5, '081234570002', 4),
    ('SLW003', 'Ibrahim',        'Ds. Gowa, Sulsel',                5.0, '081234570003', 4),
    ('SLW004', 'Mega Sari',      'Ds. Kendari, Sultra',             6.0, '081234570004', 4);

INSERT INTO stok (komoditas_id, jumlah, is_replicated) VALUES
    (1,   45000.00, true),
    (2,   38000.00, true),
    (4,    5500.00, true),
    (5,    4200.00, true),
    (10,   6500.00, true),
    (11,   8000.00, true),
    (12,  22000.00, true),
    (13,  85000.00, true);

INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas) VALUES
    ('SLW001', 10, 1200.00, '2026-06-08', 'premium'),
    ('SLW001', 11, 800.00,  '2026-06-10', 'standar'),
    ('SLW002', 12, 2500.00, '2026-06-14', 'premium'),
    ('SLW003', 2,  4000.00, '2026-06-18', 'standar'),
    ('SLW004', 13, 6000.00, '2026-06-22', 'standar');

INSERT INTO pengiriman (komoditas_id, tujuan_wilayah, jumlah, status) VALUES
    (12, 1, 8000.00, 'dikirim'),
    (10, 1, 2000.00, 'direncanakan');
