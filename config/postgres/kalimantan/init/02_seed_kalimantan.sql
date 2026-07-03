-- ============================================
-- SEED DATA: Server Wilayah Kalimantan
-- Pusat produksi: Kelapa Sawit, Karet, Kakao
-- ============================================

INSERT INTO komoditas (id, nama_komoditas, kategori, satuan) VALUES
    (1,  'Beras',        'Pangan Pokok', 'kg'),
    (2,  'Jagung',       'Pangan Pokok', 'kg'),
    (12, 'Kakao',        'Perkebunan',   'kg'),
    (13, 'Kelapa Sawit', 'Perkebunan',   'kg'),
    (14, 'Karet',        'Perkebunan',   'kg');

INSERT INTO petani (id_petani, nama, alamat, luas_lahan, no_telepon, wilayah_id) VALUES
    ('KLM001', 'M. Yusuf',       'Ds. Kuala Kapuas',                10.0, '081234569001', 3),
    ('KLM002', 'Aminah',         'Ds. Sintang, Kalbar',             7.5, '081234569002', 3),
    ('KLM003', 'Surya Dharma',   'Ds. Balikpapan, Kaltim',          9.0, '081234569003', 3),
    ('KLM004', 'Rina Marlina',   'Ds. Palangkaraya, Kalteng',       6.0, '081234569004', 3);

INSERT INTO stok (komoditas_id, jumlah, is_replicated) VALUES
    (1,   35000.00, true),
    (2,   28000.00, true),
    (12,  15000.00, true),
    (13, 350000.00, true),
    (14,  45000.00, true);

INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas) VALUES
    ('KLM001', 13, 10000.00, '2026-06-10', 'standar'),
    ('KLM002', 14, 2500.00,  '2026-06-15', 'premium'),
    ('KLM003', 13, 8000.00,  '2026-06-18', 'standar'),
    ('KLM004', 12, 2000.00,  '2026-06-22', 'premium');

INSERT INTO pengiriman (komoditas_id, tujuan_wilayah, jumlah, status) VALUES
    (13, 4, 15000.00, 'dikirim'),
    (12, 1,  5000.00, 'direncanakan');
