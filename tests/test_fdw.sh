#!/bin/bash
# ============================================
# TEST: FDW - Foreign Data Wrapper
# ============================================
export PGPASSWORD=admin123
PASS=0
FAIL=0

echo "============================================"
echo " TEST: FDW Distributed Queries"
echo "============================================"

# 1. Cek FDW extensions dan server
for server in jawa_server sumatera_server kalimantan_server sulawesi_server papua_server; do
    exists=$(docker exec postgres-pusat psql -U admin -d freshroute_pusat -tA -c "SELECT COUNT(*) FROM pg_foreign_server WHERE srvname='$server';")
    if [ "$exists" = "1" ]; then
        PASS=$((PASS+1))
    else
        echo "  [FAIL] FDW server $server tidak ditemukan"
        FAIL=$((FAIL+1))
    fi
done

# 2. Cek view stok_all_wilayah
total=$(docker exec postgres-pusat psql -U admin -d freshroute_pusat -tA -c "SELECT COUNT(*) FROM stok_all_wilayah;")
if [ "$total" -gt "0" ]; then
    echo "  [PASS] stok_all_wilayah: $total baris (lintas wilayah)"
    PASS=$((PASS+1))
else
    echo "  [FAIL] stok_all_wilayah kosong"
    FAIL=$((FAIL+1))
fi

# 3. Cek view petani_all_wilayah
total=$(docker exec postgres-pusat psql -U admin -d freshroute_pusat -tA -c "SELECT COUNT(*) FROM petani_all_wilayah;")
if [ "$total" = "22" ]; then
    echo "  [PASS] petani_all_wilayah: 22 petani (semua wilayah)"
    PASS=$((PASS+1))
else
    echo "  [FAIL] petani_all_wilayah = $total (harus 22)"
    FAIL=$((FAIL+1))
fi

# 4. Cek view panen_all_wilayah
total=$(docker exec postgres-pusat psql -U admin -d freshroute_pusat -tA -c "SELECT COUNT(*) FROM panen_all_wilayah;")
if [ "$total" -gt "0" ]; then
    echo "  [PASS] panen_all_wilayah: $total baris"
    PASS=$((PASS+1))
else
    echo "  [FAIL] panen_all_wilayah kosong"
    FAIL=$((FAIL+1))
fi

# 5. Cek aggregate query lintas wilayah
rows=$(docker exec postgres-pusat psql -U admin -d freshroute_pusat -tA -c "SELECT asal_wilayah, COUNT(*) FROM stok_all_wilayah GROUP BY asal_wilayah ORDER BY asal_wilayah;" | wc -l)
if [ "$rows" = "5" ]; then
    echo "  [PASS] Aggregate: 5 wilayah muncul di GROUP BY"
    PASS=$((PASS+1))
else
    echo "  [FAIL] Aggregate: hanya $rows wilayah (harus 5)"
    FAIL=$((FAIL+1))
fi

# 6. Cek query specific komoditas di semua wilayah
beras=$(docker exec postgres-pusat psql -U admin -d freshroute_pusat -tA -c "SELECT COUNT(*) FROM stok_all_wilayah WHERE komoditas_id=1;")
if [ "$beras" -gt "0" ]; then
    echo "  [PASS] Query beras: ditemukan di $beras wilayah"
    PASS=$((PASS+1))
else
    echo "  [FAIL] Query beras: tidak ditemukan"
    FAIL=$((FAIL+1))
fi

echo ""
echo "--------------------------------------------"
echo " HASIL: $PASS PASS, $FAIL FAIL"
echo "--------------------------------------------"
exit $FAIL
