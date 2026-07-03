#!/bin/bash
# ============================================
# DEMO 1 - Fragmentasi Horizontal / Isolasi Data antar Wilayah
# FreshRoute - Data stok komoditas terfragmentasi per wilayah
# ============================================
export PGPASSWORD=admin123

echo "=== Data stok komoditas di Server JAWA ==="
docker exec -e PGPASSWORD=admin123 postgres-jawa psql -U admin -d freshroute_jawa -c \
    "SELECT k.id, k.nama_komoditas, s.jumlah, s.satuan FROM stok s JOIN komoditas k ON k.id = s.komoditas_id ORDER BY k.nama_komoditas;"

echo ""
echo "=== Data stok komoditas di Server SUMATERA ==="
docker exec -e PGPASSWORD=admin123 postgres-sumatera psql -U admin -d freshroute_sumatera -c \
    "SELECT k.id, k.nama_komoditas, s.jumlah, s.satuan FROM stok s JOIN komoditas k ON k.id = s.komoditas_id ORDER BY k.nama_komoditas;"

echo ""
echo "=== Coba akses data petani Jawa (JWA001) dari Server Sumatera ==="
docker exec -e PGPASSWORD=admin123 postgres-sumatera psql -U admin -d freshroute_sumatera -c \
    "SELECT * FROM petani WHERE id_petani = 'JWA001';"
echo "-> Hasil kosong = terbukti data Jawa tidak bisa diakses dari Sumatera (isolasi di level database)."

echo ""
echo "=== Bandingkan komoditas yang tersedia di tiap wilayah ==="
echo "-> Setiap wilayah hanya memiliki data komoditas yang relevan dengan produksi lokalnya."
echo "-> Fragmentasi horizontal berdasarkan wilayah (REQ-F-05, REQ-NF-12)."
