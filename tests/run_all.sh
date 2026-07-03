#!/bin/bash
# ============================================
# TEST RUNNER: FreshRoute
# Jalankan semua test suite secara berurutan
# ============================================

set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
TOTAL_PASS=0
TOTAL_FAIL=0
START=$(date +%s)

echo ""
echo "╔══════════════════════════════════════════════╗"
echo "║      FRESHROUTE - TEST SUITE                ║"
echo "║  Sistem Informasi Terdistribusi Komoditas   ║"
echo "╚══════════════════════════════════════════════╝"
echo ""

# ─── Pre-check: Docker ───
if ! docker info > /dev/null 2>&1; then
    echo "  [ERROR] Docker tidak berjalan. Jalankan Docker Desktop dulu."
    exit 1
fi

# Cek container minimal sudah jalan
echo "  [INFO] Memeriksa container aktif..."
RUNNING=$(docker compose ps --services 2>/dev/null | wc -l)
if [ "$RUNNING" -eq 0 ]; then
    echo "  [WARN] Tidak ada container FreshRoute yang berjalan."
    echo "  [INFO] Jalankan 'docker compose up -d' dulu, lalu tunggu semua PG siap."
    echo "  [INFO] Setelah itu jalankan setup FDW:"
    echo "         docker exec -i postgres-pusat psql -U admin -d freshroute_pusat < sql/fdw/setup_fdw.sql"
    echo ""
fi

# ─── Run Tests ───
run_test() {
    local script=$1
    local name=$2
    echo ""
    echo "──────────────────────────────────────────────"
    echo "  RUNNING: $name"
    echo "──────────────────────────────────────────────"
    set +e
    bash "$DIR/$script"
    local rc=$?
    set -e
    TOTAL_PASS=$((TOTAL_PASS + PASS))
    TOTAL_FAIL=$((TOTAL_FAIL + FAIL))
    if [ $rc -eq 0 ]; then
        echo "  >>> $name: SELESAI ✅"
    else
        echo "  >>> $name: SELESAI ❌ ($rc test(s) gagal)"
    fi
    return $rc
}

# Reset global PASS/FAIL untuk tracking
PASS=0
FAIL=0
run_test "test_infrastructure.sh"   "1. Infrastructure & Container Health"

PASS=0
FAIL=0
run_test "test_data.sh"             "2. Data & Schema Integrity"

PASS=0
FAIL=0
run_test "test_fdw.sh"              "3. FDW Distributed Queries"

PASS=0
FAIL=0
run_test "test_2pc.sh"              "4. 2PC & Otonomi Lokal"

# ─── Summary ───
END=$(date +%s)
DURATION=$((END - START))

echo ""
echo "╔══════════════════════════════════════════════╗"
echo "║              TEST SUMMARY                   ║"
echo "╚══════════════════════════════════════════════╝"
echo ""
echo "  Waktu: ${DURATION}s"
echo "  Total PASS: $TOTAL_PASS"
echo "  Total FAIL: $TOTAL_FAIL"
echo ""

if [ "$TOTAL_FAIL" -eq 0 ]; then
    echo "  ✅ SEMUA TEST PASS"
    exit 0
else
    echo "  ❌ ADA $TOTAL_FAIL TEST GAGAL"
    exit 1
fi
