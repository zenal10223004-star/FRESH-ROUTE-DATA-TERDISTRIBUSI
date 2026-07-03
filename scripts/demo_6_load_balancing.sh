#!/bin/bash
# ============================================
# DEMO TAMBAHAN - Nginx Load Balancing
# Jawaban untuk pertanyaan: "gimana kalau satu server aplikasi kebanjiran
# request atau down, apa sistem langsung lumpuh?"
# ============================================

echo "=== Mengirim 6 request berturut-turut ke Nginx Load Balancer ==="
echo ""
for i in 1 2 3 4 5 6; do
    echo "Request #$i:"
    curl -s http://localhost:8080 | grep -o "APP INSTANCE [0-9]"
    echo ""
done

echo "-> Request bergantian ditangani APP INSTANCE 1 dan 2 (round-robin)."
echo "-> Beban terbagi otomatis, satu instance tidak menanggung semua trafik sendirian."
echo ""
echo "=== Sekarang coba matikan salah satu instance (app2) ==="
docker stop app2

echo ""
echo "=== Kirim ulang 4 request ==="
for i in 1 2 3 4; do
    echo "Request #$i:"
    curl -s http://localhost:8080 | grep -o "APP INSTANCE [0-9]"
    echo ""
done
echo "-> Semua request otomatis dialihkan ke APP INSTANCE 1 yang masih hidup."
echo "-> Sistem tetap jalan meski satu instance mati (high availability)."

echo ""
echo "=== Menyalakan lagi app2 ==="
docker start app2
