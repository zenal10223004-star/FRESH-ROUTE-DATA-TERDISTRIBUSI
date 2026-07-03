#!/bin/bash
# Menyalakan kembali Server Pusat dan menunggu sampai siap menerima koneksi
echo "=== Menyalakan Server Pusat ==="
docker start postgres-pusat

echo "Menunggu Server Pusat siap..."
until docker exec postgres-pusat pg_isready -U admin -d freshroute_pusat > /dev/null 2>&1; do
    sleep 1
done
echo "-> Server Pusat sudah aktif kembali."
