#!/bin/bash
# ============================================
# DEMO 4 - Dashboard Analitik via FDW (Foreign Data Wrapper)
# CATATAN: Jalankan sql/fdw/setup_fdw.sql dulu sebelum script ini (sekali saja)
# ============================================
export PGPASSWORD=admin123

echo "=== Distributed Query: jumlah stok komoditas per wilayah ==="
docker exec -e PGPASSWORD=admin123 postgres-pusat psql -U admin -d freshroute_pusat -c \
    "SELECT asal_wilayah, COUNT(*) AS jumlah_komoditas, SUM(jumlah)::NUMERIC(12,2) AS total_stok FROM stok_all_wilayah GROUP BY asal_wilayah ORDER BY asal_wilayah;"

echo ""
echo "=== Distributed Query: rekap stok beras (komoditas_id=1) di seluruh wilayah ==="
docker exec -e PGPASSWORD=admin123 postgres-pusat psql -U admin -d freshroute_pusat -c \
    "SELECT asal_wilayah, jumlah FROM stok_all_wilayah WHERE komoditas_id = 1 ORDER BY asal_wilayah;"

echo ""
echo "=== Distributed Query: jumlah petani per wilayah ==="
docker exec -e PGPASSWORD=admin123 postgres-pusat psql -U admin -d freshroute_pusat -c \
    "SELECT asal_wilayah, COUNT(*) AS jumlah_petani FROM petani_all_wilayah GROUP BY asal_wilayah ORDER BY asal_wilayah;"

echo ""
echo "=== Distributed Query: total panen per komoditas (lintas wilayah) ==="
docker exec -e PGPASSWORD=admin123 postgres-pusat psql -U admin -d freshroute_pusat -c \
    "SELECT k.nama_komoditas, SUM(p.jumlah)::NUMERIC(12,2) AS total_panen FROM panen_all_wilayah p JOIN komoditas k ON k.id = p.komoditas_id GROUP BY k.nama_komoditas ORDER BY total_panen DESC LIMIT 10;"

echo ""
echo "-> Admin Pusat bisa lihat gambaran seluruh wilayah tanpa query manual ke tiap server (REQ-F-26, B.4 FDW)."
