#!/bin/bash
# Reset total environment - hapus semua data dan mulai dari awal
# Pakai ini sebelum gladi bersih / sebelum hari-H presentasi
echo "=== Menghentikan dan menghapus semua container + volume ==="
docker compose down -v

echo "=== Menyalakan ulang dari kondisi bersih ==="
docker compose up -d

echo "Menunggu semua node siap..."
until docker exec postgres-pusat pg_isready -U admin -d freshroute_pusat > /dev/null 2>&1 && \
      docker exec postgres-jawa pg_isready -U admin -d freshroute_jawa > /dev/null 2>&1 && \
      docker exec postgres-sumatera pg_isready -U admin -d freshroute_sumatera > /dev/null 2>&1 && \
      docker exec postgres-kalimantan pg_isready -U admin -d freshroute_kalimantan > /dev/null 2>&1 && \
      docker exec postgres-sulawesi pg_isready -U admin -d freshroute_sulawesi > /dev/null 2>&1 && \
      docker exec postgres-papua pg_isready -U admin -d freshroute_papua > /dev/null 2>&1; do
    sleep 1
done
echo "-> Semua node aktif dengan data awal (seed) yang fresh."
echo "-> JANGAN LUPA jalankan setup FDW lagi:"
echo "   docker exec -i postgres-pusat psql -U admin -d freshroute_pusat < sql/fdw/setup_fdw.sql"
echo ""
echo "Cek juga Redis & Nginx LB sudah hidup:"
echo "   docker exec redis-cache redis-cli PING"
echo "   curl http://localhost:8080"
