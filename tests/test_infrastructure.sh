#!/bin/bash
# ============================================
# TEST: Infrastructure - Cek semua container
# ============================================
export PGPASSWORD=admin123
PASS=0
FAIL=0

echo "============================================"
echo " TEST: Infrastructure - Container Health"
echo "============================================"

# Cek container PostgreSQL
for name in postgres-pusat postgres-jawa postgres-sumatera postgres-kalimantan postgres-sulawesi postgres-papua; do
    if docker exec $name pg_isready -U admin > /dev/null 2>&1; then
        echo "  [PASS] $name - sehat"
        PASS=$((PASS+1))
    else
        echo "  [FAIL] $name - tidak merespon"
        FAIL=$((FAIL+1))
    fi
done

# Cek Redis
if docker exec redis-cache redis-cli PING > /dev/null 2>&1; then
    echo "  [PASS] redis-cache - sehat"
    PASS=$((PASS+1))
else
    echo "  [FAIL] redis-cache - tidak merespon"
    FAIL=$((FAIL+1))
fi

# Cek database terdaftar
for db in freshroute_pusat freshroute_jawa freshroute_sumatera freshroute_kalimantan freshroute_sulawesi freshroute_papua; do
    # Ambil host dari nama db
    case $db in
        freshroute_pusat) host=postgres-pusat ;;
        freshroute_jawa) host=postgres-jawa ;;
        freshroute_sumatera) host=postgres-sumatera ;;
        freshroute_kalimantan) host=postgres-kalimantan ;;
        freshroute_sulawesi) host=postgres-sulawesi ;;
        freshroute_papua) host=postgres-papua ;;
    esac
    if docker exec $host psql -U admin -d $db -c "SELECT 1" > /dev/null 2>&1; then
        PASS=$((PASS+1))
    else
        echo "  [FAIL] Database $db tidak bisa diakses"
        FAIL=$((FAIL+1))
    fi
done

echo ""
echo "--------------------------------------------"
echo " HASIL: $PASS PASS, $FAIL FAIL"
echo "--------------------------------------------"
exit $FAIL
