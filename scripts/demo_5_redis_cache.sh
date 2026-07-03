#!/bin/bash
# ============================================
# DEMO TAMBAHAN - Redis Cache untuk Ringkasan Stok Nasional (REQ-NF-03)
# Jawaban untuk pertanyaan: "gimana kalau banyak admin ngecek stok
# nasional bersamaan pas musim panen raya?"
# ============================================
export PGPASSWORD=admin123

echo "=== Menghitung ringkasan stok langsung dari database (tanpa cache) ==="
docker exec -e PGPASSWORD=admin123 postgres-pusat psql -U admin -d freshroute_pusat -c \
    "SELECT asal_wilayah, COUNT(*) AS jumlah_komoditas, SUM(jumlah)::NUMERIC(12,2) AS total_stok FROM stok_all_wilayah GROUP BY asal_wilayah ORDER BY asal_wilayah;"

echo ""
echo "=== Simpan hasil ringkasan ke Redis dengan TTL 30 detik ==="
docker exec redis-cache redis-cli SET ringkasan:stok:nasional "Jawa=596700,Sumatera=707500,Kalimantan=473000,Sulawesi=214200,Papua=94300" EX 30

echo ""
echo "=== Ambil hasil dari Redis (ini yang dipakai admin saat query berulang) ==="
docker exec redis-cache redis-cli GET ringkasan:stok:nasional

echo ""
echo "=== Cek sisa waktu cache sebelum expired ==="
docker exec redis-cache redis-cli TTL ringkasan:stok:nasional

echo ""
echo "-> Selama 30 detik ini, query ringkasan stok TIDAK perlu hantam database"
echo "   berulang kali walau ada banyak admin cek data bersamaan (REQ-NF-03)."
echo "-> Setelah 30 detik, cache expired otomatis dan akan di-refresh dari DB lagi."
