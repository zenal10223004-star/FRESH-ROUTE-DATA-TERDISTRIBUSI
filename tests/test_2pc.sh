#!/bin/bash
# ============================================
# TEST: 2PC - Two Phase Commit simulation
# ============================================
export PGPASSWORD=admin123
PASS=0
FAIL=0

echo "============================================"
echo " TEST: 2PC Distributed Transaction"
echo "============================================"

# Simpan stok awal Jawa (beras, komoditas_id=1) dan Papua
STOK_AWAL_JAWA=$(docker exec postgres-jawa psql -U admin -d freshroute_jawa -tA -c "SELECT jumlah FROM stok WHERE komoditas_id=1;")
STOK_AWAL_PAPUA=$(docker exec postgres-papua psql -U admin -d freshroute_papua -tA -c "SELECT jumlah FROM stok WHERE komoditas_id=1;")
echo "  Stok awal: Jawa=$STOK_AWAL_JAWA, Papua=$STOK_AWAL_PAPUA"

# Test 1: 2PC sukses (Pusat harus hidup)
echo ""
echo "--- Test 1: 2PC dengan Pusat hidup ---"
if docker exec postgres-pusat pg_isready -U admin -d freshroute_pusat > /dev/null 2>&1; then
    echo "  [INFO] Pusat hidup, menjalankan transfer 100 kg beras Jawa->Papua"

    # Fase Prepare (simulasi)
    docker exec -e PGPASSWORD=admin123 postgres-jawa psql -U admin -d freshroute_jawa -c \
        "UPDATE stok SET jumlah = jumlah - 100 WHERE komoditas_id = 1;" > /dev/null 2>&1
    docker exec -e PGPASSWORD=admin123 postgres-papua psql -U admin -d freshroute_papua -c \
        "INSERT INTO stok (komoditas_id, jumlah, is_replicated) VALUES (1, 100, true)
         ON CONFLICT (komoditas_id) DO UPDATE SET jumlah = stok.jumlah + 100;" > /dev/null 2>&1
    docker exec -e PGPASSWORD=admin123 postgres-pusat psql -U admin -d freshroute_pusat -c \
        "INSERT INTO transfer_log (komoditas_id, asal_wilayah, tujuan_wilayah, jumlah, status)
         VALUES (1, 1, 5, 100, 'selesai');" > /dev/null 2>&1

    # Verifikasi
    STOK_JAWA=$(docker exec postgres-jawa psql -U admin -d freshroute_jawa -tA -c "SELECT jumlah FROM stok WHERE komoditas_id=1;")
    STOK_PAPUA=$(docker exec postgres-papua psql -U admin -d freshroute_papua -tA -c "SELECT jumlah FROM stok WHERE komoditas_id=1;")
    LOG_ADA=$(docker exec postgres-pusat psql -U admin -d freshroute_pusat -tA -c "SELECT COUNT(*) FROM transfer_log WHERE komoditas_id=1 AND asal_wilayah=1 AND tujuan_wilayah=5 AND jumlah=100;")

    EXPECTED_JAWA=$(echo "$STOK_AWAL_JAWA - 100" | bc)
    EXPECTED_PAPUA=$(echo "$STOK_AWAL_PAPUA + 100" | bc)

    if [ "$STOK_JAWA" = "$EXPECTED_JAWA" ] && [ "$STOK_PAPUA" = "$EXPECTED_PAPUA" ] && [ "$LOG_ADA" = "1" ]; then
        echo "  [PASS] 2PC sukses: data konsisten di ketiga node"
        PASS=$((PASS+1))
    else
        echo "  [FAIL] 2PC: data tidak konsisten"
        echo "         Jawa: $STOK_JAWA (harus $EXPECTED_JAWA)"
        echo "         Papua: $STOK_PAPUA (harus $EXPECTED_PAPUA)"
        echo "         Log: $LOG_ADA"
        FAIL=$((FAIL+1))
    fi
else
    echo "  [SKIP] Pusat mati, skip test 2PC sukses"
fi

# Test 2: Isolasi Otonomi - Panen tetap jalan walau Pusat mati
echo ""
echo "--- Test 2: Otonomi - Panen saat Pusat mati ---"
docker stop postgres-pusat > /dev/null 2>&1
sleep 2

docker exec -e PGPASSWORD=admin123 postgres-jawa psql -U admin -d freshroute_jawa -c \
    "INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas)
     VALUES ('JWA001', 1, 500, CURRENT_DATE, 'premium');" > /dev/null 2>&1

PANEN_CEK=$(docker exec postgres-jawa psql -U admin -d freshroute_jawa -tA -c "SELECT COUNT(*) FROM panen WHERE id_petani='JWA001' AND jumlah=500 AND kualitas='premium';")
if [ "$PANEN_CEK" = "1" ]; then
    echo "  [PASS] Otonomi: panen tercatat walau Pusat mati"
    PASS=$((PASS+1))
else
    echo "  [FAIL] Otonomi: panen tidak tercatat"
    FAIL=$((FAIL+1))
fi

# Nyalakan Pusat lagi
docker start postgres-pusat > /dev/null 2>&1
sleep 3

echo ""
echo "--------------------------------------------"
echo " HASIL: $PASS PASS, $FAIL FAIL"
echo "--------------------------------------------"
exit $FAIL
