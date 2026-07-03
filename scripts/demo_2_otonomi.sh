#!/bin/bash
# ============================================
# DEMO 2 - Otonomi Lokal: Catat panen tetap jalan walau Pusat mati
# CATATAN: Script ini akan MEMATIKAN container postgres-pusat
# dan sengaja MEMBIARKANNYA MATI untuk lanjut ke Demo 3 (kontras 2PC gagal)
# ============================================
export PGPASSWORD=admin123

echo "=== Mematikan Server Pusat ==="
docker stop postgres-pusat

echo ""
echo "=== Mencatat panen baru di Server Jawa (Pusat sedang mati) ==="
docker exec -e PGPASSWORD=admin123 postgres-jawa psql -U admin -d freshroute_jawa -c \
    "INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas) VALUES ('JWA003', 1, 2500.00, CURRENT_DATE, 'standar');"

echo ""
echo "=== Update stok lokal di Server Jawa ==="
docker exec -e PGPASSWORD=admin123 postgres-jawa psql -U admin -d freshroute_jawa -c \
    "UPDATE stok SET jumlah = jumlah + 2500.00, timestamp_update = now() WHERE komoditas_id = 1;"

echo ""
echo "=== Cek data panen yang baru masuk ==="
docker exec -e PGPASSWORD=admin123 postgres-jawa psql -U admin -d freshroute_jawa -c \
    "SELECT p.id, pt.nama AS petani, k.nama_komoditas, p.jumlah, p.tanggal_panen, p.kualitas FROM panen p JOIN petani pt ON pt.id_petani = p.id_petani JOIN komoditas k ON k.id = p.komoditas_id ORDER BY p.id DESC LIMIT 3;"

echo ""
echo "-> Panen tercatat sukses meski Server Pusat mati (REQ 2.5 Otonomi Lokal)."
echo "-> Server Pusat SENGAJA dibiarkan mati untuk lanjut ke Demo 3 (Distributed Transaction akan gagal)."
