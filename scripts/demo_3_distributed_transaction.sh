#!/bin/bash
# ============================================
# DEMO 3 - Distributed Transaction (2PC) untuk Transfer Antar Wilayah
# Mensimulasikan transfer stok beras dari Jawa ke Papua
# Usage: ./demo_3_distributed_transaction.sh <komoditas_id> <jumlah> <asal> <tujuan>
# Contoh: ./demo_3_distributed_transaction.sh 1 5000.00 1 5
# ============================================

set -e

KOMODITAS_ID=${1:-1}
JUMLAH=${2:-5000.00}
ASAL=${3:-1}
TUJUAN=${4:-5}
export PGPASSWORD=admin123

# Mapping ID ke nama wilayah
declare -A WILAYAH
WILAYAH[1]="Jawa"
WILAYAH[2]="Sumatera"
WILAYAH[3]="Kalimantan"
WILAYAH[4]="Sulawesi"
WILAYAH[5]="Papua"

declare -A HOST
HOST[1]="postgres-jawa"
HOST[2]="postgres-sumatera"
HOST[3]="postgres-kalimantan"
HOST[4]="postgres-sulawesi"
HOST[5]="postgres-papua"

declare -A DB
DB[1]="freshroute_jawa"
DB[2]="freshroute_sumatera"
DB[3]="freshroute_kalimantan"
DB[4]="freshroute_sulawesi"
DB[5]="freshroute_papua"

ASAL_NAME=${WILAYAH[$ASAL]}
TUJUAN_NAME=${WILAYAH[$TUJUAN]}
ASAL_HOST=${HOST[$ASAL]}
TUJUAN_HOST=${HOST[$TUJUAN]}
ASAL_DB=${DB[$ASAL]}
TUJUAN_DB=${DB[$TUJUAN]}

echo "=================================================="
echo " SIMULASI 2PC - Transfer $JUMLAH kg komoditas #$KOMODITAS_ID"
echo " $ASAL_NAME -> $TUJUAN_NAME"
echo "=================================================="

echo ""
echo "[FASE 1 - PREPARE] Mengecek koneksi ke Server Pusat..."

if docker exec postgres-pusat pg_isready -U admin -d freshroute_pusat > /dev/null 2>&1; then
    echo "  -> Server Pusat TERJANGKAU. Melanjutkan ke commit di kedua node."
    echo ""

    echo "[FASE 2a - COMMIT @ $ASAL_NAME] Mengurangi stok di wilayah asal..."
    docker exec -e PGPASSWORD=admin123 $ASAL_HOST psql -U admin -d $ASAL_DB -c \
        "UPDATE stok SET jumlah = jumlah - $JUMLAH, is_replicated = true, timestamp_update = now() WHERE komoditas_id = $KOMODITAS_ID;"

    echo ""
    echo "[FASE 2b - COMMIT @ $TUJUAN_NAME] Menambah stok di wilayah tujuan..."
    # Insert jika belum ada, update jika sudah
    docker exec -e PGPASSWORD=admin123 $TUJUAN_HOST psql -U admin -d $TUJUAN_DB -c \
        "INSERT INTO stok (komoditas_id, jumlah, is_replicated)
         VALUES ($KOMODITAS_ID, $JUMLAH, true)
         ON CONFLICT (komoditas_id) DO UPDATE SET jumlah = stok.jumlah + $JUMLAH, is_replicated = true, timestamp_update = now();"

    echo ""
    echo "[FASE 2c - COMMIT @ Server Pusat] Mencatat log transfer..."
    docker exec -e PGPASSWORD=admin123 postgres-pusat psql -U admin -d freshroute_pusat -c \
        "INSERT INTO transfer_log (komoditas_id, asal_wilayah, tujuan_wilayah, jumlah, status) VALUES ($KOMODITAS_ID, $ASAL, $TUJUAN, $JUMLAH, 'selesai');"

    echo ""
    echo "[FASE 2d - COMMIT @ Server Pusat] Update stok replika..."
    docker exec -e PGPASSWORD=admin123 postgres-pusat psql -U admin -d freshroute_pusat -c \
        "INSERT INTO stok_replika (komoditas_id, wilayah_id, jumlah) VALUES ($KOMODITAS_ID, $ASAL, (SELECT jumlah FROM stok WHERE komoditas_id = $KOMODITAS_ID))
         ON CONFLICT (komoditas_id, wilayah_id) DO UPDATE SET jumlah = (SELECT jumlah FROM stok WHERE komoditas_id = $KOMODITAS_ID), timestamp_update = now();"

    echo ""
    echo "=================================================="
    echo " TRANSFER BERHASIL - Data konsisten di semua node (2PC sukses)"
    echo "=================================================="

    echo ""
    echo "=== Verifikasi stok $ASAL_NAME ==="
    docker exec -e PGPASSWORD=admin123 $ASAL_HOST psql -U admin -d $ASAL_DB -c \
        "SELECT k.nama_komoditas, s.jumlah FROM stok s JOIN komoditas k ON k.id = s.komoditas_id WHERE s.komoditas_id = $KOMODITAS_ID;"

    echo ""
    echo "=== Verifikasi stok $TUJUAN_NAME ==="
    docker exec -e PGPASSWORD=admin123 $TUJUAN_HOST psql -U admin -d $TUJUAN_DB -c \
        "SELECT k.nama_komoditas, s.jumlah FROM stok s JOIN komoditas k ON k.id = s.komoditas_id WHERE s.komoditas_id = $KOMODITAS_ID;"

else
    echo "  -> Server Pusat TIDAK TERJANGKAU (timeout)."
    echo ""
    echo "[ROLLBACK] Transaksi dibatalkan. Tidak ada perubahan data di wilayah asal maupun tujuan."
    echo "Pesan ke admin: 'Transfer stok gagal karena koneksi ke server pusat terputus. Silakan coba lagi.'"
    echo ""
    echo "=================================================="
    echo " TRANSFER GAGAL - Rollback atomik, tidak ada data setengah nyangkut (REQ-EH-01)"
    echo "=================================================="
    exit 1
fi
