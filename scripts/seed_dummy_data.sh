#!/bin/bash
# ============================================
# SEED DATA DUMMY - FreshRoute
# Menambahkan data dummy dalam jumlah besar
# untuk simulasi dan demo yang lebih realistis
# ============================================
export PGPASSWORD=admin123

echo "╔══════════════════════════════════════════════╗"
echo "║   FRESHROUTE - SEED DATA DUMMY              ║"
echo "╚══════════════════════════════════════════════╝"

# ─── HELPER ────────────────────────────────────────────────
exec_sql() {
    local host=$1 db=$2 sql=$3
    docker exec -e PGPASSWORD=admin123 $host psql -U admin -d $db -c "$sql" > /dev/null 2>&1
}

# ─── 1. PUSAT: stok_replika + transfer_log + harga regional ──
echo ""
echo ">>> [Pusat] Menambahkan stok_replika..."

exec_sql postgres-pusat freshroute_pusat "
INSERT INTO stok_replika (komoditas_id, wilayah_id, jumlah) VALUES
    (1, 1, 250000.00), (2, 1, 85000.00), (4, 1, 12500.00), (5, 1, 8700.00),
    (6, 1, 22000.00), (8, 1, 18000.00), (9, 1, 15000.00), (10, 1, 5500.00), (15, 1, 180000.00),
    (1, 2, 95000.00), (2, 2, 45000.00), (3, 2, 12000.00), (7, 2, 8000.00),
    (10, 2, 3500.00), (11, 2, 12000.00), (13, 2, 450000.00), (14, 2, 82000.00),
    (1, 3, 35000.00), (2, 3, 28000.00), (12, 3, 15000.00), (13, 3, 350000.00), (14, 3, 45000.00),
    (1, 4, 45000.00), (2, 4, 38000.00), (4, 4, 5500.00), (5, 4, 4200.00),
    (10, 4, 6500.00), (11, 4, 8000.00), (12, 4, 22000.00), (13, 4, 85000.00),
    (1, 5, 12000.00), (2, 5, 15000.00), (5, 5, 1800.00),
    (10, 5, 8500.00), (12, 5, 12000.00), (13, 5, 45000.00)
ON CONFLICT (komoditas_id, wilayah_id) DO UPDATE SET jumlah = EXCLUDED.jumlah, timestamp_update = now();
"

echo ">>> [Pusat] Menambahkan transfer_log historis..."

exec_sql postgres-pusat freshroute_pusat "
INSERT INTO transfer_log (komoditas_id, asal_wilayah, tujuan_wilayah, jumlah, status, timestamp_request, timestamp_selesai) VALUES
    (1, 1, 2, 15000.00, 'selesai', '2026-06-01 08:00:00', '2026-06-02 10:30:00'),
    (1, 1, 4, 10000.00, 'selesai', '2026-06-05 09:15:00', '2026-06-06 14:00:00'),
    (6, 1, 3, 5000.00,  'selesai', '2026-06-10 07:45:00', '2026-06-11 11:20:00'),
    (13, 2, 3, 25000.00, 'selesai', '2026-06-12 10:00:00', '2026-06-13 16:30:00'),
    (11, 2, 1, 5000.00,  'selesai', '2026-06-15 08:30:00', '2026-06-15 15:45:00'),
    (13, 3, 4, 15000.00, 'selesai', '2026-06-18 11:00:00', '2026-06-19 09:30:00'),
    (12, 3, 1, 5000.00,  'selesai', '2026-06-20 13:20:00', '2026-06-21 10:00:00'),
    (12, 4, 1, 8000.00,  'selesai', '2026-06-22 09:00:00', '2026-06-23 14:15:00'),
    (10, 4, 1, 2000.00,  'dikirim', '2026-06-25 10:30:00', NULL),
    (1, 1, 5, 5000.00,   'direncanakan', '2026-07-01 08:00:00', NULL),
    (10, 5, 1, 2000.00,  'direncanakan', '2026-07-02 09:00:00', NULL),
    (12, 5, 4, 3000.00,  'direncanakan', '2026-07-03 10:00:00', NULL),
    (8, 1, 5, 3000.00,   'pending', '2026-07-03 14:00:00', NULL),
    (7, 2, 1, 2000.00,   'selesai', '2026-06-28 07:00:00', '2026-06-28 18:30:00'),
    (14, 2, 3, 10000.00, 'dikirim', '2026-06-30 08:00:00', NULL);
"

echo ">>> [Pusat] Menambahkan harga regional spesifik..."

exec_sql postgres-pusat freshroute_pusat "
INSERT INTO harga_patokan (komoditas_id, harga, tanggal_berlaku, wilayah_id) VALUES
    (1,  15500, '2026-07-01', 5),
    (1,  14800, '2026-07-01', 2),
    (4,  48000, '2026-07-01', 1),
    (5,  58000, '2026-07-01', 1),
    (6,  40000, '2026-07-01', 1),
    (13,  3000, '2026-07-01', 2),
    (13,  2600, '2026-07-01', 3),
    (10, 90000, '2026-07-01', 4),
    (10, 95000, '2026-07-01', 5);
"

# ─── 2. JAWA ────────────────────────────────────────────────
echo ">>> [Jawa] Menambahkan petani..."

exec_sql postgres-jawa freshroute_jawa "
INSERT INTO petani (id_petani, nama, alamat, luas_lahan, no_telepon, wilayah_id) VALUES
    ('JWA006', 'Puji Lestari',    'Ds. Kaligung, Banyuwangi',        2.5, '081234567006', 1),
    ('JWA007', 'Haryono',         'Ds. Sukorejo, Blitar',            3.0, '081234567007', 1),
    ('JWA008', 'Sumiati',         'Ds. Tempursari, Lumajang',        1.8, '081234567008', 1),
    ('JWA009', 'Bambang Sutejo',  'Ds. Puncu, Kediri',               4.5, '081234567009', 1),
    ('JWA010', 'Ratna Dewi',      'Ds. Pacet, Mojokerto',            2.2, '081234567010', 1);

INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas) VALUES
    ('JWA002', 4,  800.00,  '2026-05-10', 'premium'),
    ('JWA002', 5,  500.00,  '2026-05-12', 'standar'),
    ('JWA003', 2,  2500.00, '2026-05-15', 'standar'),
    ('JWA004', 6,  1200.00, '2026-05-18', 'premium'),
    ('JWA005', 1,  3500.00, '2026-05-20', 'premium'),
    ('JWA006', 8,  2000.00, '2026-05-22', 'standar'),
    ('JWA006', 9,  1800.00, '2026-05-25', 'standar'),
    ('JWA007', 15, 4500.00, '2026-05-28', 'premium'),
    ('JWA007', 1,  2800.00, '2026-06-02', 'standar'),
    ('JWA008', 4,  600.00,  '2026-06-05', 'premium'),
    ('JWA008', 5,  400.00,  '2026-06-08', 'standar'),
    ('JWA009', 15, 5500.00, '2026-06-10', 'standar'),
    ('JWA009', 2,  3000.00, '2026-06-12', 'premium'),
    ('JWA010', 1,  2200.00, '2026-06-15', 'premium'),
    ('JWA010', 10, 800.00,  '2026-06-18', 'standar');

INSERT INTO pengiriman (komoditas_id, tujuan_wilayah, jumlah, status) VALUES
    (2,  3, 8000.00,  'dikirim'),
    (4,  2, 3000.00,  'dikirim'),
    (5,  2, 2000.00,  'direncanakan'),
    (8,  5, 3000.00,  'direncanakan'),
    (15, 2, 20000.00, 'selesai'),
    (15, 4, 15000.00, 'selesai');
"

# ─── 3. SUMATERA ────────────────────────────────────────────
echo ">>> [Sumatera] Menambahkan petani..."

exec_sql postgres-sumatera freshroute_sumatera "
INSERT INTO petani (id_petani, nama, alamat, luas_lahan, no_telepon, wilayah_id) VALUES
    ('SMT006', 'Zainal Arifin',  'Ds. Deli Serdang, Sumut',          9.0, '081234568006', 2),
    ('SMT007', 'Rosmawati',      'Ds. Ogan Ilir, Sumsel',            4.5, '081234568007', 2),
    ('SMT008', 'Taufik Hidayat', 'Ds. Kampar, Riau',                 15.0,'081234568008', 2),
    ('SMT009', 'Sari Bulan',     'Ds. Kerinci, Jambi',               3.0, '081234568009', 2),
    ('SMT010', 'Edi Susanto',    'Ds. Way Kanan, Lampung',           5.5, '081234568010', 2);

INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas) VALUES
    ('SMT002', 13, 6000.00, '2026-05-08', 'standar'),
    ('SMT003', 13, 10000.00,'2026-05-12', 'standar'),
    ('SMT003', 14, 3000.00, '2026-05-15', 'premium'),
    ('SMT004', 11, 2000.00, '2026-05-18', 'premium'),
    ('SMT005', 14, 2500.00, '2026-05-20', 'standar'),
    ('SMT006', 13, 12000.00,'2026-05-25', 'standar'),
    ('SMT006', 14, 4000.00, '2026-05-28', 'premium'),
    ('SMT007', 11, 1800.00, '2026-06-01', 'standar'),
    ('SMT007', 1,  2500.00, '2026-06-03', 'standar'),
    ('SMT008', 13, 20000.00,'2026-06-08', 'standar'),
    ('SMT008', 2,  5000.00, '2026-06-10', 'standar'),
    ('SMT009', 10, 1200.00, '2026-06-12', 'premium'),
    ('SMT009', 3,  2000.00, '2026-06-15', 'standar'),
    ('SMT010', 7,  2500.00, '2026-06-18', 'premium'),
    ('SMT010', 14, 3500.00, '2026-06-22', 'standar');

INSERT INTO pengiriman (komoditas_id, tujuan_wilayah, jumlah, status) VALUES
    (13, 4, 20000.00, 'dikirim'),
    (13, 5, 15000.00, 'direncanakan'),
    (7,  1, 2000.00,  'selesai'),
    (14, 3, 10000.00, 'dikirim'),
    (3,  1, 5000.00,  'direncanakan');
"

# ─── 4. KALIMANTAN ──────────────────────────────────────────
echo ">>> [Kalimantan] Menambahkan petani..."

exec_sql postgres-kalimantan freshroute_kalimantan "
INSERT INTO petani (id_petani, nama, alamat, luas_lahan, no_telepon, wilayah_id) VALUES
    ('KLM005', 'Jainudin',       'Ds. Banjar, Kalsel',               8.0, '081234569005', 3),
    ('KLM006', 'Halimah',        'Ds. Ketapang, Kalbar',             5.5, '081234569006', 3),
    ('KLM007', 'Rahmat Hidayat', 'Ds. Kutai Kartanegara, Kaltim',    11.0,'081234569007', 3),
    ('KLM008', 'Fitriani',       'Ds. Barito Utara, Kalteng',        7.0, '081234569008', 3),
    ('KLM009', 'Akhmad Fauzi',   'Ds. Bulungan, Kaltara',            6.0, '081234569009', 3),
    ('KLM010', 'Norhayati',      'Ds. Tanah Bumbu, Kalsel',          4.5, '081234569010', 3);

INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas) VALUES
    ('KLM002', 14, 3000.00, '2026-05-05', 'premium'),
    ('KLM003', 13, 10000.00,'2026-05-10', 'standar'),
    ('KLM004', 12, 2500.00, '2026-05-15', 'premium'),
    ('KLM005', 13, 15000.00,'2026-05-20', 'standar'),
    ('KLM005', 2,  3000.00, '2026-05-22', 'standar'),
    ('KLM006', 14, 3500.00, '2026-05-25', 'premium'),
    ('KLM006', 1,  2000.00, '2026-05-28', 'standar'),
    ('KLM007', 13, 18000.00,'2026-06-02', 'standar'),
    ('KLM007', 12, 3000.00, '2026-06-05', 'premium'),
    ('KLM008', 13, 8000.00, '2026-06-08', 'standar'),
    ('KLM008', 14, 2000.00, '2026-06-10', 'standar'),
    ('KLM009', 13, 12000.00,'2026-06-15', 'standar'),
    ('KLM009', 1,  2500.00, '2026-06-18', 'standar'),
    ('KLM010', 12, 2000.00, '2026-06-20', 'premium'),
    ('KLM010', 2,  4000.00, '2026-06-22', 'standar');

INSERT INTO pengiriman (komoditas_id, tujuan_wilayah, jumlah, status) VALUES
    (13, 2, 30000.00, 'dikirim'),
    (13, 5, 10000.00, 'direncanakan'),
    (14, 2, 8000.00,  'dikirim'),
    (12, 1, 5000.00,  'selesai'),
    (1,  5, 5000.00,  'direncanakan');
"

# ─── 5. SULAWESI ────────────────────────────────────────────
echo ">>> [Sulawesi] Menambahkan petani..."

exec_sql postgres-sulawesi freshroute_sulawesi "
INSERT INTO petani (id_petani, nama, alamat, luas_lahan, no_telepon, wilayah_id) VALUES
    ('SLW005', 'Hamsah',          'Ds. Bone, Sulsel',                5.5, '081234570005', 4),
    ('SLW006', 'Nurul Fajriani',  'Ds. Mamuju, Sulbar',              4.0, '081234570006', 4),
    ('SLW007', 'Abdul Rahman',    'Ds. Poso, Sulteng',               7.0, '081234570007', 4),
    ('SLW008', 'Sri Wahyuni',     'Ds. Kolaka, Sultra',              3.5, '081234570008', 4),
    ('SLW009', 'Mansyur',         'Ds. Gorontalo',                   6.0, '081234570009', 4),
    ('SLW010', 'Hasnawati',       'Ds. Majene, Sulbar',              3.0, '081234570010', 4);

INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas) VALUES
    ('SLW002', 12, 2000.00, '2026-05-05', 'premium'),
    ('SLW003', 2,  3500.00, '2026-05-10', 'standar'),
    ('SLW004', 13, 5000.00, '2026-05-15', 'standar'),
    ('SLW005', 10, 1500.00, '2026-05-20', 'premium'),
    ('SLW005', 11, 1000.00, '2026-05-22', 'standar'),
    ('SLW006', 12, 3000.00, '2026-05-25', 'premium'),
    ('SLW006', 4,  800.00,  '2026-05-28', 'standar'),
    ('SLW007', 13, 8000.00, '2026-06-02', 'standar'),
    ('SLW007', 11, 2000.00, '2026-06-05', 'premium'),
    ('SLW008', 12, 3500.00, '2026-06-08', 'standar'),
    ('SLW008', 5,  600.00,  '2026-06-10', 'standar'),
    ('SLW009', 13, 6000.00, '2026-06-15', 'standar'),
    ('SLW009', 2,  4500.00, '2026-06-18', 'premium'),
    ('SLW010', 10, 1200.00, '2026-06-20', 'premium'),
    ('SLW010', 5,  500.00,  '2026-06-22', 'standar');

INSERT INTO pengiriman (komoditas_id, tujuan_wilayah, jumlah, status) VALUES
    (12, 2, 5000.00,  'dikirim'),
    (10, 1, 2000.00,  'selesai'),
    (11, 1, 3000.00,  'dikirim'),
    (5,  3, 1500.00,  'direncanakan'),
    (13, 5, 8000.00,  'direncanakan');
"

# ─── 6. PAPUA ───────────────────────────────────────────────
echo ">>> [Papua] Menambahkan petani..."

exec_sql postgres-papua freshroute_papua "
INSERT INTO petani (id_petani, nama, alamat, luas_lahan, no_telepon, wilayah_id) VALUES
    ('PPA005', 'Elisa Kogoya',    'Ds. Lanny Jaya',                  2.0, '081234571005', 5),
    ('PPA006', 'Dominggus Rumbino','Ds. Biak Numfor',                3.5, '081234571006', 5),
    ('PPA007', 'Magdalena Wonda', 'Ds. Puncak Jaya',                 4.0, '081234571007', 5),
    ('PPA008', 'Yohanes Mabel',   'Ds. Sorong, Papua Barat Daya',    5.0, '081234571008', 5),
    ('PPA009', 'Beatrix Wanimbo', 'Ds. Tolikara',                    2.5, '081234571009', 5),
    ('PPA010', 'Stefanus Yoku',   'Ds. Yapen, Papua',                3.0, '081234571010', 5);

INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas) VALUES
    ('PPA002', 10, 500.00,  '2026-05-05', 'premium'),
    ('PPA003', 12, 2000.00, '2026-05-10', 'standar'),
    ('PPA004', 13, 5000.00, '2026-05-15', 'standar'),
    ('PPA005', 10, 1000.00, '2026-05-20', 'premium'),
    ('PPA005', 2,  2000.00, '2026-05-22', 'standar'),
    ('PPA006', 12, 1500.00, '2026-05-25', 'premium'),
    ('PPA006', 13, 3000.00, '2026-05-28', 'standar'),
    ('PPA007', 10, 1200.00, '2026-06-02', 'premium'),
    ('PPA007', 1,  1500.00, '2026-06-05', 'standar'),
    ('PPA008', 13, 6000.00, '2026-06-08', 'standar'),
    ('PPA008', 5,   400.00, '2026-06-10', 'standar'),
    ('PPA009', 12, 2000.00, '2026-06-15', 'premium'),
    ('PPA009', 2,  3000.00, '2026-06-18', 'standar'),
    ('PPA010', 10,  800.00, '2026-06-20', 'premium'),
    ('PPA010', 13, 4000.00, '2026-06-22', 'standar');

INSERT INTO pengiriman (komoditas_id, tujuan_wilayah, jumlah, status) VALUES
    (10, 1, 2000.00,  'selesai'),
    (12, 4, 3000.00,  'selesai'),
    (13, 2, 5000.00,  'direncanakan'),
    (10, 4, 1500.00,  'direncanakan'),
    (1,  2, 3000.00,  'direncanakan');
"

# ─── VERIFIKASI ─────────────────────────────────────────────
echo ""
echo "╔══════════════════════════════════════════════╗"
echo "║   VERIFIKASI DATA                           ║"
echo "╚══════════════════════════════════════════════╝"
echo ""

verify() {
    local host=$1 db=$2 query=$3 label=$4
    local result=$(docker exec -e PGPASSWORD=admin123 $host psql -U admin -d $db -tA -c "$query")
    echo "  $label: $result"
}

verify postgres-pusat freshroute_pusat "SELECT COUNT(*) FROM komoditas;"                          "Komoditas"
verify postgres-pusat freshroute_pusat "SELECT COUNT(*) FROM wilayah;"                            "Wilayah"
verify postgres-pusat freshroute_pusat "SELECT COUNT(*) FROM harga_patokan;"                      "Harga Patokan"
verify postgres-pusat freshroute_pusat "SELECT COUNT(*) FROM stok_replika;"                       "Stok Replika"
verify postgres-pusat freshroute_pusat "SELECT COUNT(*) FROM transfer_log;"                       "Transfer Log"
echo ""
verify postgres-jawa freshroute_jawa   "SELECT COUNT(*) FROM petani;"                             "Petani Jawa"
verify postgres-jawa freshroute_jawa   "SELECT COUNT(*) FROM panen;"                              "Panen Jawa"
verify postgres-jawa freshroute_jawa   "SELECT COUNT(*) FROM pengiriman;"                         "Pengiriman Jawa"
echo ""
verify postgres-sumatera freshroute_sumatera "SELECT COUNT(*) FROM petani;"                       "Petani Sumatera"
verify postgres-sumatera freshroute_sumatera "SELECT COUNT(*) FROM panen;"                        "Panen Sumatera"
verify postgres-sumatera freshroute_sumatera "SELECT COUNT(*) FROM pengiriman;"                   "Pengiriman Sumatera"
echo ""
verify postgres-kalimantan freshroute_kalimantan "SELECT COUNT(*) FROM petani;"                   "Petani Kalimantan"
verify postgres-kalimantan freshroute_kalimantan "SELECT COUNT(*) FROM panen;"                    "Panen Kalimantan"
verify postgres-kalimantan freshroute_kalimantan "SELECT COUNT(*) FROM pengiriman;"               "Pengiriman Kalimantan"
echo ""
verify postgres-sulawesi freshroute_sulawesi "SELECT COUNT(*) FROM petani;"                       "Petani Sulawesi"
verify postgres-sulawesi freshroute_sulawesi "SELECT COUNT(*) FROM panen;"                        "Panen Sulawesi"
verify postgres-sulawesi freshroute_sulawesi "SELECT COUNT(*) FROM pengiriman;"                   "Pengiriman Sulawesi"
echo ""
verify postgres-papua freshroute_papua "SELECT COUNT(*) FROM petani;"                             "Petani Papua"
verify postgres-papua freshroute_papua "SELECT COUNT(*) FROM panen;"                              "Panen Papua"
verify postgres-papua freshroute_papua "SELECT COUNT(*) FROM pengiriman;"                         "Pengiriman Papua"
echo ""
echo "--------------------------------------------"
echo " SEED DATA DUMMY SELESAI!"
echo " Total: 50 petani, 75+ panen, 30+ pengiriman"
echo "        15 harga patokan, 15 transfer log"
echo "--------------------------------------------"
