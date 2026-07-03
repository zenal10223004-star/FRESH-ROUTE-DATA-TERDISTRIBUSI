# ============================================
# SEED DATA DUMMY - FreshRoute (PowerShell)
# ============================================
$env:PGPASSWORD = "admin123"

function ExecSQL($hostname, $db, $sql) {
    $r = docker exec -e PGPASSWORD=admin123 $hostname psql -U admin -d $db -c $sql 2>&1
    if ($LASTEXITCODE -ne 0) { Write-Warning "Gagal: $hostname $db" }
}

Write-Host ">>> [Pusat] Menambahkan stok_replika..." -ForegroundColor Green
ExecSQL postgres-pusat freshroute_pusat @"
INSERT INTO stok_replika (komoditas_id, wilayah_id, jumlah) VALUES
    (1,1,250000.00),(2,1,85000.00),(4,1,12500.00),(5,1,8700.00),
    (6,1,22000.00),(8,1,18000.00),(9,1,15000.00),(10,1,5500.00),(15,1,180000.00),
    (1,2,95000.00),(2,2,45000.00),(3,2,12000.00),(7,2,8000.00),
    (10,2,3500.00),(11,2,12000.00),(13,2,450000.00),(14,2,82000.00),
    (1,3,35000.00),(2,3,28000.00),(12,3,15000.00),(13,3,350000.00),(14,3,45000.00),
    (1,4,45000.00),(2,4,38000.00),(4,4,5500.00),(5,4,4200.00),
    (10,4,6500.00),(11,4,8000.00),(12,4,22000.00),(13,4,85000.00),
    (1,5,12000.00),(2,5,15000.00),(5,5,1800.00),
    (10,5,8500.00),(12,5,12000.00),(13,5,45000.00)
ON CONFLICT (komoditas_id, wilayah_id) DO UPDATE SET jumlah = EXCLUDED.jumlah, timestamp_update = now();
"@

Write-Host ">>> [Pusat] Menambahkan transfer_log historis..." -ForegroundColor Green
ExecSQL postgres-pusat freshroute_pusat @"
INSERT INTO transfer_log (komoditas_id, asal_wilayah, tujuan_wilayah, jumlah, status, timestamp_request, timestamp_selesai) VALUES
    (1,1,2,15000.00,'selesai','2026-06-01 08:00:00','2026-06-02 10:30:00'),
    (1,1,4,10000.00,'selesai','2026-06-05 09:15:00','2026-06-06 14:00:00'),
    (6,1,3,5000.00,'selesai','2026-06-10 07:45:00','2026-06-11 11:20:00'),
    (13,2,3,25000.00,'selesai','2026-06-12 10:00:00','2026-06-13 16:30:00'),
    (11,2,1,5000.00,'selesai','2026-06-15 08:30:00','2026-06-15 15:45:00'),
    (13,3,4,15000.00,'selesai','2026-06-18 11:00:00','2026-06-19 09:30:00'),
    (12,3,1,5000.00,'selesai','2026-06-20 13:20:00','2026-06-21 10:00:00'),
    (12,4,1,8000.00,'selesai','2026-06-22 09:00:00','2026-06-23 14:15:00'),
    (10,4,1,2000.00,'dikirim','2026-06-25 10:30:00',NULL),
    (1,1,5,5000.00,'direncanakan','2026-07-01 08:00:00',NULL),
    (10,5,1,2000.00,'direncanakan','2026-07-02 09:00:00',NULL),
    (12,5,4,3000.00,'direncanakan','2026-07-03 10:00:00',NULL),
    (8,1,5,3000.00,'pending','2026-07-03 14:00:00',NULL),
    (7,2,1,2000.00,'selesai','2026-06-28 07:00:00','2026-06-28 18:30:00'),
    (14,2,3,10000.00,'dikirim','2026-06-30 08:00:00',NULL);
"@

Write-Host ">>> [Pusat] Menambahkan harga regional..." -ForegroundColor Green
ExecSQL postgres-pusat freshroute_pusat @"
INSERT INTO harga_patokan (komoditas_id, harga, tanggal_berlaku, wilayah_id) VALUES
    (1,15500,'2026-07-01',5),(1,14800,'2026-07-01',2),
    (4,48000,'2026-07-01',1),(5,58000,'2026-07-01',1),
    (6,40000,'2026-07-01',1),(13,3000,'2026-07-01',2),
    (13,2600,'2026-07-01',3),(10,90000,'2026-07-01',4),(10,95000,'2026-07-01',5);
"@

# ─── REGIONS ─────────────────────────────────────────────
$regions = @(
    @{host="postgres-jawa"; db="freshroute_jawa"; prefix="JWA"; phone="567"},
    @{host="postgres-sumatera"; db="freshroute_sumatera"; prefix="SMT"; phone="568"},
    @{host="postgres-kalimantan"; db="freshroute_kalimantan"; prefix="KLM"; phone="569"},
    @{host="postgres-sulawesi"; db="freshroute_sulawesi"; prefix="SLW"; phone="570"},
    @{host="postgres-papua"; db="freshroute_papua"; prefix="PPA"; phone="571"}
)

$petaniExtra = @{
    "JWA" = @(@("Puji Lestari","Ds. Kaligung, Banyuwangi",2.5),@("Haryono","Ds. Sukorejo, Blitar",3.0),@("Sumiati","Ds. Tempursari, Lumajang",1.8),@("Bambang Sutejo","Ds. Puncu, Kediri",4.5),@("Ratna Dewi","Ds. Pacet, Mojokerto",2.2))
    "SMT" = @(@("Zainal Arifin","Ds. Deli Serdang, Sumut",9.0),@("Rosmawati","Ds. Ogan Ilir, Sumsel",4.5),@("Taufik Hidayat","Ds. Kampar, Riau",15.0),@("Sari Bulan","Ds. Kerinci, Jambi",3.0),@("Edi Susanto","Ds. Way Kanan, Lampung",5.5))
    "KLM" = @(@("Jainudin","Ds. Banjar, Kalsel",8.0),@("Halimah","Ds. Ketapang, Kalbar",5.5),@("Rahmat Hidayat","Ds. Kutai Kartanegara, Kaltim",11.0),@("Fitriani","Ds. Barito Utara, Kalteng",7.0),@("Akhmad Fauzi","Ds. Bulungan, Kaltara",6.0),@("Norhayati","Ds. Tanah Bumbu, Kalsel",4.5))
    "SLW" = @(@("Hamsah","Ds. Bone, Sulsel",5.5),@("Nurul Fajriani","Ds. Mamuju, Sulbar",4.0),@("Abdul Rahman","Ds. Poso, Sulteng",7.0),@("Sri Wahyuni","Ds. Kolaka, Sultra",3.5),@("Mansyur","Ds. Gorontalo",6.0),@("Hasnawati","Ds. Majene, Sulbar",3.0))
    "PPA" = @(@("Elisa Kogoya","Ds. Lanny Jaya",2.0),@("Dominggus Rumbino","Ds. Biak Numfor",3.5),@("Magdalena Wonda","Ds. Puncak Jaya",4.0),@("Yohanes Mabel","Ds. Sorong, Papua Barat Daya",5.0),@("Beatrix Wanimbo","Ds. Tolikara",2.5),@("Stefanus Yoku","Ds. Yapen, Papua",3.0))
}

foreach ($r in $regions) {
    $name = $r.host.Replace("postgres-","")
    Write-Host ">>> [$name] Menambahkan petani..." -ForegroundColor Green

    $wilayahIdMap = @{ "JWA"=1; "SMT"=2; "KLM"=3; "SLW"=4; "PPA"=5 }
    $wid = $wilayahIdMap[$r.prefix]
    $vals = @()
    $i = 5
    foreach ($p in $petaniExtra[$r.prefix]) {
        $i++
        $id = "$($r.prefix)00$i"
        $vals += "('$id','$($p[0])','$($p[1])',$($p[2]),'081234$($r.phone)00$i',$($wid))"
    }
    ExecSQL $r.host $r.db "INSERT INTO petani (id_petani, nama, alamat, luas_lahan, no_telepon, wilayah_id) VALUES $($vals -join ',');"
}

# ─── PANEN & PENGIRIMAN ──────────────────
Write-Host ">>> [Jawa] Menambahkan panen & pengiriman..." -ForegroundColor Green
ExecSQL postgres-jawa freshroute_jawa @"
INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas) VALUES
    ('JWA002',4,800.00,'2026-05-10','premium'),('JWA002',5,500.00,'2026-05-12','standar'),
    ('JWA003',2,2500.00,'2026-05-15','standar'),('JWA004',6,1200.00,'2026-05-18','premium'),
    ('JWA005',1,3500.00,'2026-05-20','premium'),('JWA006',8,2000.00,'2026-05-22','standar'),
    ('JWA006',9,1800.00,'2026-05-25','standar'),('JWA007',15,4500.00,'2026-05-28','premium'),
    ('JWA007',1,2800.00,'2026-06-02','standar'),('JWA008',4,600.00,'2026-06-05','premium'),
    ('JWA008',5,400.00,'2026-06-08','standar'),('JWA009',15,5500.00,'2026-06-10','standar'),
    ('JWA009',2,3000.00,'2026-06-12','premium'),('JWA010',1,2200.00,'2026-06-15','premium'),
    ('JWA010',10,800.00,'2026-06-18','standar');
INSERT INTO pengiriman (komoditas_id, tujuan_wilayah, jumlah, status) VALUES
    (2,3,8000.00,'dikirim'),(4,2,3000.00,'dikirim'),(5,2,2000.00,'direncanakan'),
    (8,5,3000.00,'direncanakan'),(15,2,20000.00,'selesai'),(15,4,15000.00,'selesai');
"@

Write-Host ">>> [Sumatera] Menambahkan panen & pengiriman..." -ForegroundColor Green
ExecSQL postgres-sumatera freshroute_sumatera @"
INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas) VALUES
    ('SMT002',13,6000.00,'2026-05-08','standar'),('SMT003',13,10000.00,'2026-05-12','standar'),
    ('SMT003',14,3000.00,'2026-05-15','premium'),('SMT004',11,2000.00,'2026-05-18','premium'),
    ('SMT005',14,2500.00,'2026-05-20','standar'),('SMT006',13,12000.00,'2026-05-25','standar'),
    ('SMT006',14,4000.00,'2026-05-28','premium'),('SMT007',11,1800.00,'2026-06-01','standar'),
    ('SMT007',1,2500.00,'2026-06-03','standar'),('SMT008',13,20000.00,'2026-06-08','standar'),
    ('SMT008',2,5000.00,'2026-06-10','standar'),('SMT009',10,1200.00,'2026-06-12','premium'),
    ('SMT009',3,2000.00,'2026-06-15','standar'),('SMT010',7,2500.00,'2026-06-18','premium'),
    ('SMT010',14,3500.00,'2026-06-22','standar');
INSERT INTO pengiriman (komoditas_id, tujuan_wilayah, jumlah, status) VALUES
    (13,4,20000.00,'dikirim'),(13,5,15000.00,'direncanakan'),(7,1,2000.00,'selesai'),
    (14,3,10000.00,'dikirim'),(3,1,5000.00,'direncanakan');
"@

Write-Host ">>> [Kalimantan] Menambahkan panen & pengiriman..." -ForegroundColor Green
ExecSQL postgres-kalimantan freshroute_kalimantan @"
INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas) VALUES
    ('KLM002',14,3000.00,'2026-05-05','premium'),('KLM003',13,10000.00,'2026-05-10','standar'),
    ('KLM004',12,2500.00,'2026-05-15','premium'),('KLM005',13,15000.00,'2026-05-20','standar'),
    ('KLM005',2,3000.00,'2026-05-22','standar'),('KLM006',14,3500.00,'2026-05-25','premium'),
    ('KLM006',1,2000.00,'2026-05-28','standar'),('KLM007',13,18000.00,'2026-06-02','standar'),
    ('KLM007',12,3000.00,'2026-06-05','premium'),('KLM008',13,8000.00,'2026-06-08','standar'),
    ('KLM008',14,2000.00,'2026-06-10','standar'),('KLM009',13,12000.00,'2026-06-15','standar'),
    ('KLM009',1,2500.00,'2026-06-18','standar'),('KLM010',12,2000.00,'2026-06-20','premium'),
    ('KLM010',2,4000.00,'2026-06-22','standar');
INSERT INTO pengiriman (komoditas_id, tujuan_wilayah, jumlah, status) VALUES
    (13,2,30000.00,'dikirim'),(13,5,10000.00,'direncanakan'),(14,2,8000.00,'dikirim'),
    (12,1,5000.00,'selesai'),(1,5,5000.00,'direncanakan');
"@

Write-Host ">>> [Sulawesi] Menambahkan panen & pengiriman..." -ForegroundColor Green
ExecSQL postgres-sulawesi freshroute_sulawesi @"
INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas) VALUES
    ('SLW002',12,2000.00,'2026-05-05','premium'),('SLW003',2,3500.00,'2026-05-10','standar'),
    ('SLW004',13,5000.00,'2026-05-15','standar'),('SLW005',10,1500.00,'2026-05-20','premium'),
    ('SLW005',11,1000.00,'2026-05-22','standar'),('SLW006',12,3000.00,'2026-05-25','premium'),
    ('SLW006',4,800.00,'2026-05-28','standar'),('SLW007',13,8000.00,'2026-06-02','standar'),
    ('SLW007',11,2000.00,'2026-06-05','premium'),('SLW008',12,3500.00,'2026-06-08','standar'),
    ('SLW008',5,600.00,'2026-06-10','standar'),('SLW009',13,6000.00,'2026-06-15','standar'),
    ('SLW009',2,4500.00,'2026-06-18','premium'),('SLW010',10,1200.00,'2026-06-20','premium'),
    ('SLW010',5,500.00,'2026-06-22','standar');
INSERT INTO pengiriman (komoditas_id, tujuan_wilayah, jumlah, status) VALUES
    (12,2,5000.00,'dikirim'),(10,1,2000.00,'selesai'),(11,1,3000.00,'dikirim'),
    (5,3,1500.00,'direncanakan'),(13,5,8000.00,'direncanakan');
"@

Write-Host ">>> [Papua] Menambahkan panen & pengiriman..." -ForegroundColor Green
ExecSQL postgres-papua freshroute_papua @"
INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas) VALUES
    ('PPA002',10,500.00,'2026-05-05','premium'),('PPA003',12,2000.00,'2026-05-10','standar'),
    ('PPA004',13,5000.00,'2026-05-15','standar'),('PPA005',10,1000.00,'2026-05-20','premium'),
    ('PPA005',2,2000.00,'2026-05-22','standar'),('PPA006',12,1500.00,'2026-05-25','premium'),
    ('PPA006',13,3000.00,'2026-05-28','standar'),('PPA007',10,1200.00,'2026-06-02','premium'),
    ('PPA007',1,1500.00,'2026-06-05','standar'),('PPA008',13,6000.00,'2026-06-08','standar'),
    ('PPA008',5,400.00,'2026-06-10','standar'),('PPA009',12,2000.00,'2026-06-15','premium'),
    ('PPA009',2,3000.00,'2026-06-18','standar'),('PPA010',10,800.00,'2026-06-20','premium'),
    ('PPA010',13,4000.00,'2026-06-22','standar');
INSERT INTO pengiriman (komoditas_id, tujuan_wilayah, jumlah, status) VALUES
    (10,1,2000.00,'selesai'),(12,4,3000.00,'selesai'),(13,2,5000.00,'direncanakan'),
    (10,4,1500.00,'direncanakan'),(1,2,3000.00,'direncanakan');
"@

Write-Host "`n=== VERIFIKASI ===" -ForegroundColor Yellow

function Verify($h, $d, $q, $l) {
    $res = docker exec -e PGPASSWORD=admin123 $h psql -U admin -d $d -tA -c $q 2>&1
    Write-Host "  $l : $res"
}

Verify postgres-pusat freshroute_pusat "SELECT COUNT(*) FROM komoditas;" "Komoditas"
Verify postgres-pusat freshroute_pusat "SELECT COUNT(*) FROM wilayah;" "Wilayah"
Verify postgres-pusat freshroute_pusat "SELECT COUNT(*) FROM harga_patokan;" "Harga Patokan"
Verify postgres-pusat freshroute_pusat "SELECT COUNT(*) FROM stok_replika;" "Stok Replika"
Verify postgres-pusat freshroute_pusat "SELECT COUNT(*) FROM transfer_log;" "Transfer Log"
Verify postgres-jawa freshroute_jawa "SELECT COUNT(*) FROM petani;" "Petani Jawa"
Verify postgres-sumatera freshroute_sumatera "SELECT COUNT(*) FROM petani;" "Petani Sumatera"
Verify postgres-kalimantan freshroute_kalimantan "SELECT COUNT(*) FROM petani;" "Petani Kalimantan"
Verify postgres-sulawesi freshroute_sulawesi "SELECT COUNT(*) FROM petani;" "Petani Sulawesi"
Verify postgres-papua freshroute_papua "SELECT COUNT(*) FROM petani;" "Petani Papua"
