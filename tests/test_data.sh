#!/bin/bash
# ============================================
# TEST: Verifikasi Data dan Schema
# ============================================
export PGPASSWORD=admin123
PASS=0
FAIL=0

echo "============================================"
echo " TEST: Data & Schema Integrity"
echo "============================================"

# 1. Cek jumlah komoditas di Pusat
count=$(docker exec postgres-pusat psql -U admin -d freshroute_pusat -tA -c "SELECT COUNT(*) FROM komoditas;")
if [ "$count" = "15" ]; then
    echo "  [PASS] Pusat: 15 komoditas terdaftar"
    PASS=$((PASS+1))
else
    echo "  [FAIL] Pusat: komoditas = $count (harus 15)"
    FAIL=$((FAIL+1))
fi

# 2. Cek jumlah wilayah
count=$(docker exec postgres-pusat psql -U admin -d freshroute_pusat -tA -c "SELECT COUNT(*) FROM wilayah;")
if [ "$count" = "5" ]; then
    echo "  [PASS] Pusat: 5 wilayah terdaftar"
    PASS=$((PASS+1))
else
    echo "  [FAIL] Pusat: wilayah = $count (harus 5)"
    FAIL=$((FAIL+1))
fi

# 3. Cek harga patokan
count=$(docker exec postgres-pusat psql -U admin -d freshroute_pusat -tA -c "SELECT COUNT(*) FROM harga_patokan;")
if [ "$count" = "15" ]; then
    echo "  [PASS] Pusat: 15 harga patokan"
    PASS=$((PASS+1))
else
    echo "  [FAIL] Pusat: harga_patokan = $count (harus 15)"
    FAIL=$((FAIL+1))
fi

# 4. Cek data petani per wilayah
for wilayah in jawa sumatera kalimantan sulawesi papua; do
    # Kapitalisasi pertama
    name=$(echo $wilayah | sed 's/.*/\u&/')
    count=$(docker exec postgres-$wilayah psql -U admin -d freshroute_$wilayah -tA -c "SELECT COUNT(*) FROM petani;")
    expected=0
    case $wilayah in
        jawa) expected=5 ;;
        sumatera) expected=5 ;;
        kalimantan) expected=4 ;;
        sulawesi) expected=4 ;;
        papua) expected=4 ;;
    esac
    if [ "$count" = "$expected" ]; then
        echo "  [PASS] $name: $expected petani"
        PASS=$((PASS+1))
    else
        echo "  [FAIL] $name: petani = $count (harus $expected)"
        FAIL=$((FAIL+1))
    fi
done

# 5. Cek data stok per wilayah
for wilayah in jawa sumatera kalimantan sulawesi papua; do
    name=$(echo $wilayah | sed 's/.*/\u&/')
    count=$(docker exec postgres-$wilayah psql -U admin -d freshroute_$wilayah -tA -c "SELECT COUNT(*) FROM stok;")
    if [ "$count" -gt "0" ]; then
        echo "  [PASS] $name: $count stok tercatat"
        PASS=$((PASS+1))
    else
        echo "  [FAIL] $name: stok kosong"
        FAIL=$((FAIL+1))
    fi
done

# 6. Cek fragmentasi: komoditas berbeda tiap wilayah
jawa_komoditas=$(docker exec postgres-jawa psql -U admin -d freshroute_jawa -tA -c "SELECT COUNT(*) FROM komoditas;")
sumatera_komoditas=$(docker exec postgres-sumatera psql -U admin -d freshroute_sumatera -tA -c "SELECT COUNT(*) FROM komoditas;")
if [ "$jawa_komoditas" != "$sumatera_komoditas" ]; then
    echo "  [PASS] Fragmentasi: Jawa ($jawa_komoditas) != Sumatera ($sumatera_komoditas) komoditas"
    PASS=$((PASS+1))
else
    echo "  [FAIL] Fragmentasi: jumlah komoditas sama antar wilayah"
    FAIL=$((FAIL+1))
fi

# 7. Cek isolasi: data Jawa tidak bisa diakses dari Sumatera
found=$(docker exec postgres-sumatera psql -U admin -d freshroute_sumatera -tA -c "SELECT COUNT(*) FROM petani WHERE id_petani='JWA001';" 2>/dev/null)
if [ "$found" = "0" ]; then
    echo "  [PASS] Isolasi: petani Jawa tidak terlihat dari Sumatera"
    PASS=$((PASS+1))
else
    echo "  [FAIL] Isolasi: data Jawa bocor ke Sumatera"
    FAIL=$((FAIL+1))
fi

# 8. Cek unique constraint stok
for wilayah in jawa sumatera kalimantan sulawesi papua; do
    name=$(echo $wilayah | sed 's/.*/\u&/')
    dup=$(docker exec postgres-$wilayah psql -U admin -d freshroute_$wilayah -tA -c "SELECT komoditas_id FROM stok GROUP BY komoditas_id HAVING COUNT(*) > 1;")
    if [ -z "$dup" ]; then
        PASS=$((PASS+1))
    else
        echo "  [FAIL] $name: ada duplikasi komoditas_id di stok"
        FAIL=$((FAIL+1))
    fi
done

echo ""
echo "--------------------------------------------"
echo " HASIL: $PASS PASS, $FAIL FAIL"
echo "--------------------------------------------"
exit $FAIL
