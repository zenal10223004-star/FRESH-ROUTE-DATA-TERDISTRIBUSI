# FreshRoute

**Sistem Informasi Terdistribusi untuk Manajemen Stok Komoditas Pertanian**

FreshRoute adalah sistem database terdistribusi yang mengelola data stok komoditas pertanian di 5 wilayah Indonesia (Jawa, Sumatera, Kalimantan, Sulawesi, Papua). Setiap wilayah memiliki server PostgreSQL otonom, dengan Server Pusat sebagai koordinator untuk query lintas wilayah dan transfer antar wilayah.

---

## Arsitektur Sistem

```
                        ┌─────────────┐
                        │  Redis Cache │
                        └──────┬──────┘
                               │
  ┌──────────┐   ┌────────────┼────────────┐   ┌──────────┐
  │ Nginx LB  │   │  postgres- │             │   │  App 2   │
  │ (:8080)   │   │   pusat    │             │   │          │
  └────┬─────┘   │  (:5433)   │             │   └──────────┘
       │         └─────┬──────┘             │
  ┌────┴─────┐         │                    │
  │  App 1   │    ┌────┴────────────────┐   │
  └──────────┘    │   freshroute-net    │   │
                  └────┬───────────┬────┘   │
                       │           │        │
              ┌────────┴───┐ ┌─────┴───────┐
              │ postgres-  │ │ postgres-    │
              │ jawa(:5434)│ │ sumatera     │
              └────────────┘ │ (:5435)      │
                             └──────────────┘
              ┌────────────┐ ┌────────────┐ ┌────────────┐
              │ postgres-  │ │ postgres-  │ │ postgres-  │
              │ kalimantan │ │ sulawesi   │ │ papua      │
              │ (:5436)    │ │ (:5437)    │ │ (:5438)    │
              └────────────┘ └────────────┘ └────────────┘
```

| Node | Hostname | Port | Database |
|------|----------|------|----------|
| Pusat (Koordinator) | `postgres-pusat` | 5433 | `freshroute_pusat` |
| Jawa | `postgres-jawa` | 5434 | `freshroute_jawa` |
| Sumatera | `postgres-sumatera` | 5435 | `freshroute_sumatera` |
| Kalimantan | `postgres-kalimantan` | 5436 | `freshroute_kalimantan` |
| Sulawesi | `postgres-sulawesi` | 5437 | `freshroute_sulawesi` |
| Papua | `postgres-papua` | 5438 | `freshroute_papua` |
| Redis Cache | `redis-cache` | 6379 | - |
| Nginx LB | `nginx-lb` | 8080 | - |

---

## Prasyarat

- **Docker Desktop** (versi 20.10+) atau Docker Engine
- **Docker Compose** (versi 2.x+)
- **Git Bash** (untuk menjalankan script `.sh` di Windows)

---

## Langkah Pengujian

### 1. Setup Lingkungan

```bash
# 1. Clone repositori
cd freshroute

# 2. Jalankan semua container
docker compose up -d

# 3. Tunggu semua PostgreSQL siap (30-60 detik)
docker compose ps
# Semua container harus berstatus "healthy"

# 4. Setup FDW untuk distributed query
docker exec -i postgres-pusat psql -U admin -d freshroute_pusat < sql/fdw/setup_fdw.sql

# 5. (Opsional) Isi data dummy tambahan
#   (Windows - PowerShell) :
        powershell -File scripts\seed_dummy_data.ps1
#   (Linux/Mac - bash) :
        bash scripts/seed_dummy_data.sh
```

### 2. Jalankan Test Suite

```bash
# (Windows - PowerShell) :
powershell -File tests\run_all.ps1

# (Linux/Mac - bash) :
bash tests/run_all.sh
```

### 3. Test Per-Skenario

---

#### Test A: Infrastruktur

**Tujuan:** Memastikan semua container berjalan dan database dapat diakses.

```bash
bash tests/test_infrastructure.sh
```

**Yang Diuji:**
| Item | Metode | Kriteria Sukses |
|------|--------|-----------------|
| postgres-pusat | `pg_isready` | Merespon |
| postgres-jawa | `pg_isready` | Merespon |
| postgres-sumatera | `pg_isready` | Merespon |
| postgres-kalimantan | `pg_isready` | Merespon |
| postgres-sulawesi | `pg_isready` | Merespon |
| postgres-papua | `pg_isready` | Merespon |
| redis-cache | `redis-cli PING` | PONG |
| Semua database | `SELECT 1` | Berhasil query |

**Hasil yang Diharapkan:** 14 PASS, 0 FAIL

---

#### Test B: Data dan Skema

**Tujuan:** Memvalidasi integritas data, jumlah record, fragmentasi, dan isolasi antar wilayah.

```bash
bash tests/test_data.sh
```

**Yang Diuji:**
| Item | Query | Ekspektasi |
|------|-------|------------|
| Jumlah komoditas | `SELECT COUNT(*) FROM komoditas` | 15 |
| Jumlah wilayah | `SELECT COUNT(*) FROM wilayah` | 5 |
| Harga patokan | `SELECT COUNT(*) FROM harga_patokan` | 15 |
| Petani Jawa | `SELECT COUNT(*) FROM petani WHERE wilayah_id=1` | 5 (seed) / 10 (+dummy) |
| Petani Sumatera | `SELECT COUNT(*) FROM petani WHERE wilayah_id=2` | 5 (seed) / 10 (+dummy) |
| Petani Kalimantan | `SELECT COUNT(*) FROM petani WHERE wilayah_id=3` | 4 (seed) / 10 (+dummy) |
| Petani Sulawesi | `SELECT COUNT(*) FROM petani WHERE wilayah_id=4` | 4 (seed) / 10 (+dummy) |
| Petani Papua | `SELECT COUNT(*) FROM petani WHERE wilayah_id=5` | 4 (seed) / 10 (+dummy) |
| Stok tiap wilayah | `SELECT COUNT(*) FROM stok` | > 0 |
| Fragmentasi | Jumlah komoditas berbeda antar wilayah | Jawa != Sumatera |
| Isolasi data | Cari petani Jawa dari Sumatera | 0 hasil |

**Hasil yang Diharapkan:** 18 PASS, 0 FAIL (seed) / 23 PASS, 0 FAIL (+dummy)

---

#### Test C: FDW (Foreign Data Wrapper)

**Tujuan:** Memastikan distributed query dari Server Pusat dapat menarik data live dari seluruh wilayah.

```bash
bash tests/test_fdw.sh
```

**Yang Diuji:**
| Item | Ekspektasi |
|------|------------|
| FDW server `jawa_server` ada | 1 |
| FDW server `sumatera_server` ada | 1 |
| FDW server `kalimantan_server` ada | 1 |
| FDW server `sulawesi_server` ada | 1 |
| FDW server `papua_server` ada | 1 |
| View `stok_all_wilayah` | Bisa query > 0 baris |
| View `petani_all_wilayah` | 22 baris (seed) / 50 baris (+dummy) |
| View `panen_all_wilayah` | Bisa query > 0 baris |
| GROUP BY wilayah | 5 wilayah muncul |
| Filter komoditas_id=1 (beras) | Ditemukan di > 0 wilayah |

**Hasil yang Diharapkan:** 10 PASS, 0 FAIL

**Verifikasi Manual:**

```bash
# Cek stok beras di semua wilayah
docker exec -e PGPASSWORD=admin123 postgres-pusat psql -U admin -d freshroute_pusat -c "
SELECT asal_wilayah, jumlah FROM stok_all_wilayah WHERE komoditas_id=1 ORDER BY asal_wilayah;
"

# Cek jumlah petani per wilayah
docker exec -e PGPASSWORD=admin123 postgres-pusat psql -U admin -d freshroute_pusat -c "
SELECT asal_wilayah, COUNT(*) AS jumlah FROM petani_all_wilayah GROUP BY asal_wilayah ORDER BY asal_wilayah;
"
```

---

#### Test D: Fragmentasi Horizontal (Demo 1)

**Tujuan:** Membuktikan data stok komoditas terfragmentasi per wilayah dan tidak bisa diakses antar node.

```bash
bash scripts/demo_1_fragmentasi.sh
```

**Langkah Verifikasi:**

1. **Cek stok Jawa:**
   ```bash
   docker exec -e PGPASSWORD=admin123 postgres-jawa psql -U admin -d freshroute_jawa -c "
   SELECT k.nama_komoditas, s.jumlah FROM stok s JOIN komoditas k ON k.id=s.komoditas_id ORDER BY k.nama_komoditas;
   "
   ```
   → Beras, Jagung, Cabai Merah, Cabai Rawit, Bawang Merah, Kentang, Wortel, Kopi Arabika, Tebu

2. **Cek stok Sumatera:**
   ```bash
   docker exec -e PGPASSWORD=admin123 postgres-sumatera psql -U admin -d freshroute_sumatera -c "
   SELECT k.nama_komoditas, s.jumlah FROM stok s JOIN komoditas k ON k.id=s.komoditas_id ORDER BY k.nama_komoditas;
   "
   ```
   → Beras, Jagung, Kedelai, Bawang Putih, Kopi Arabika, Kopi Robusta, Kelapa Sawit, Karet

3. **Bukti isolasi — akses data Jawa dari Sumatera:**
   ```bash
   docker exec -e PGPASSWORD=admin123 postgres-sumatera psql -U admin -d freshroute_sumatera -c "
   SELECT * FROM petani WHERE id_petani='JWA001';
   "
   ```
   → **0 baris** (data Jawa tidak ada di Sumatera)

---

#### Test E: Otonomi Lokal (Demo 2)

**Tujuan:** Membuktikan pencatatan panen tetap berjalan meskipun Server Pusat mati.

```bash
bash scripts/demo_2_otonomi.sh
```

**Langkah Verifikasi:**

1. **Cek Server Pusat mati:**
   ```bash
   docker exec postgres-pusat pg_isready -U admin -d freshroute_pusat
   ```
   → `no response` (refused)

2. **Catat panen baru di Jawa:**
   ```bash
   docker exec -e PGPASSWORD=admin123 postgres-jawa psql -U admin -d freshroute_jawa -c "
   INSERT INTO panen (id_petani, komoditas_id, jumlah, tanggal_panen, kualitas)
   VALUES ('JWA001', 1, 500, CURRENT_DATE, 'premium');
   "
   ```
   → `INSERT 0 1`

3. **Verifikasi panen tersimpan:**
   ```bash
   docker exec -e PGPASSWORD=admin123 postgres-jawa psql -U admin -d freshroute_jawa -c "
   SELECT p.id, pt.nama, k.nama_komoditas, p.jumlah, p.tanggal_panen, p.kualitas
   FROM panen p
   JOIN petani pt ON pt.id_petani = p.id_petani
   JOIN komoditas k ON k.id = p.komoditas_id
   ORDER BY p.id DESC LIMIT 1;
   "
   ```
   → Record panen terbaru muncul (dengan kualitas premium)

---

#### Test F: 2PC Transfer Antar Wilayah (Demo 3)

**Tujuan:** Membuktikan distributed transaction (2PC) untuk transfer stok antar wilayah. Transfer hanya berhasil jika Server Pusat hidup; jika mati, rollback atomik.

```bash
# Pastikan Pusat masih mati dari Demo 2
bash scripts/demo_3_distributed_transaction.sh 1 5000 1 5
```

**Skenario Gagal (Pusat Mati):**
- Script akan timeout koneksi ke Pusat
- Tidak ada perubahan stok di Jawa maupun Papua
- Pesan error: "Transfer stok gagal karena koneksi ke server pusat terputus"

```bash
# Nyalakan Pusat
bash scripts/start_pusat.sh

# Coba lagi
bash scripts/demo_3_distributed_transaction.sh 1 5000 1 5
```

**Skenario Sukses (Pusat Hidup):**
1. **Cek stok Jawa berkurang:**
   ```bash
   docker exec -e PGPASSWORD=admin123 postgres-jawa psql -U admin -d freshroute_jawa -c "
   SELECT jumlah FROM stok WHERE komoditas_id=1;
   "
   ```
   → 250000 - 5000 = **245000** (seed) / **244900** (setelah dummy)

2. **Cek stok Papua bertambah:**
   ```bash
   docker exec -e PGPASSWORD=admin123 postgres-papua psql -U admin -d freshroute_papua -c "
   SELECT jumlah FROM stok WHERE komoditas_id=1;
   "
   ```
   → 12000 + 5000 = **17000** (seed) / **16900** (setelah dummy)

3. **Cek log transfer di Pusat:**
   ```bash
   docker exec -e PGPASSWORD=admin123 postgres-pusat psql -U admin -d freshroute_pusat -c "
   SELECT * FROM transfer_log ORDER BY id DESC LIMIT 1;
   "
   ```
   → Status = `selesai`

---

#### Test G: Distributed Query via FDW (Demo 4)

**Tujuan:** Mendemonstrasikan dashboard analitik menggunakan Foreign Data Wrapper.

```bash
bash scripts/demo_4_fdw.sh
```

**Verifikasi Manual:**

1. **Rekap stok per wilayah:**
   ```bash
   docker exec -e PGPASSWORD=admin123 postgres-pusat psql -U admin -d freshroute_pusat -c "
   SELECT asal_wilayah, COUNT(*) AS jumlah_komoditas, SUM(jumlah)::NUMERIC(12,2) AS total_stok
   FROM stok_all_wilayah GROUP BY asal_wilayah ORDER BY asal_wilayah;
   "
   ```

2. **Rekap petani per wilayah:**
   ```bash
   docker exec -e PGPASSWORD=admin123 postgres-pusat psql -U admin -d freshroute_pusat -c "
   SELECT asal_wilayah, COUNT(*) AS jumlah_petani
   FROM petani_all_wilayah GROUP BY asal_wilayah ORDER BY asal_wilayah;
   "
   ```

3. **Top 10 komoditas berdasarkan total panen:**
   ```bash
   docker exec -e PGPASSWORD=admin123 postgres-pusat psql -U admin -d freshroute_pusat -c "
   SELECT k.nama_komoditas, SUM(p.jumlah)::NUMERIC(12,2) AS total_panen
   FROM panen_all_wilayah p JOIN komoditas k ON k.id = p.komoditas_id
   GROUP BY k.nama_komoditas ORDER BY total_panen DESC LIMIT 10;
   "
   ```

---

#### Test H: Redis Cache (Demo 5)

**Tujuan:** Menunjukkan caching ringkasan stok untuk mengurangi beban database.

```bash
bash scripts/demo_5_redis_cache.sh
```

**Verifikasi Manual:**

```bash
# Simpan cache
docker exec redis-cache redis-cli SET ringkasan:stok:nasional "Jawa=596700,Sumatera=707500" EX 30

# Baca cache
docker exec redis-cache redis-cli GET ringkasan:stok:nasional

# Cek TTL
docker exec redis-cache redis-cli TTL ringkasan:stok:nasional
# → 30, 29, 28, ... (countdown)
```

---

#### Test I: Load Balancing (Demo 6)

**Tujuan:** Menunjukkan Nginx round-robin dan failover otomatis.

```bash
bash scripts/demo_6_load_balancing.sh
```

**Verifikasi Manual:**

```bash
# Kirim 6 request, lihat round-robin
for i in 1 2 3 4 5 6; do curl -s http://localhost:8080 | grep "INSTANCE"; done

# Matikan satu instance
docker stop app2

# Kirim ulang (semua ke instance yang hidup)
for i in 1 2 3 4; do curl -s http://localhost:8080 | grep "INSTANCE"; done

# Nyalakan lagi
docker start app2
```

---

### 4. Test Isolasi Data (Manual)

Membuktikan data antar wilayah benar-benar terisolasi di level database:

```bash
# Test 1: Cari petani Sumatera dari Jawa → 0 hasil
docker exec -e PGPASSWORD=admin123 postgres-jawa psql -U admin -d freshroute_jawa -c "
SELECT * FROM petani WHERE id_petani='SMT001';
"

# Test 2: Cari panen Kalimantan dari Sulawesi → 0 hasil
docker exec -e PGPASSWORD=admin123 postgres-sulawesi psql -U admin -d freshroute_sulawesi -c "
SELECT * FROM panen WHERE id_petani='KLM001';
"

# Test 3: Cari stok Papua dari Sumatera → 0 hasil
docker exec -e PGPASSWORD=admin123 postgres-sumatera psql -U admin -d freshroute_sumatera -c "
SELECT * FROM stok WHERE komoditas_id NOT IN (SELECT id FROM komoditas);
"
```

---

### 5. Membersihkan Lingkungan

```bash
# Reset total (hapus semua data dan mulai dari awal)
bash scripts/reset_env.sh

# Setup ulang setelah reset
docker exec -i postgres-pusat psql -U admin -d freshroute_pusat < sql/fdw/setup_fdw.sql
bash scripts/seed_dummy_data.sh

# Hentikan semua container (tanpa hapus data)
docker compose stop

# Hentikan dan hapus semua (termasuk volume)
docker compose down -v
```

---

## Kredensial

| Parameter | Nilai |
|-----------|-------|
| User | `admin` |
| Password | `admin123` |
| Pusat | `localhost:5433` / `freshroute_pusat` |
| Jawa | `localhost:5434` / `freshroute_jawa` |
| Sumatera | `localhost:5435` / `freshroute_sumatera` |
| Kalimantan | `localhost:5436` / `freshroute_kalimantan` |
| Sulawesi | `localhost:5437` / `freshroute_sulawesi` |
| Papua | `localhost:5438` / `freshroute_papua` |
| Redis | `localhost:6379` (no password) |
| Nginx LB | `localhost:8080` |
| Network | `freshroute-net` (bridge) |

---

## Struktur Database

### Server Pusat (`freshroute_pusat`)

| Tabel | Deskripsi |
|-------|-----------|
| `komoditas` | Master data komoditas pertanian (15 jenis) |
| `wilayah` | Master data wilayah (5 region) |
| `stok_replika` | Replika stok dari seluruh wilayah via 2PC |
| `harga_patokan` | Harga patokan nasional dan regional |
| `transfer_log` | Log distribusi/transfer antar wilayah |

### Server Wilayah (`freshroute_jawa`, `freshroute_sumatera`, dll)

| Tabel | Deskripsi |
|-------|-----------|
| `petani` | Data petani di wilayah tersebut |
| `komoditas` | Mirror komoditas yang relevan dengan wilayah |
| `stok` | Stok lokal komoditas (dengan flag `is_replicated`) |
| `panen` | Catatan hasil panen |
| `pengiriman` | Pengiriman komoditas ke luar wilayah |

---

## Skenario Demo (Urutan Presentasi)

| Demo | Nama | Durasi | Konsep |
|------|------|--------|--------|
| 1 | Fragmentasi Horizontal | 3 menit | Isolasi data antar wilayah |
| 2 | Otonomi Lokal | 3 menit | Operasi lokal tanpa koordinator |
| 3 | 2PC Transfer | 5 menit | Distributed transaction (gagal + sukses) |
| 4 | FDW Dashboard | 3 menit | Distributed query lintas wilayah |
| 5 | Redis Cache | 2 menit | Caching untuk performa (bonus) |
| 6 | Load Balancing | 2 menit | High availability (bonus) |

---

## Troubleshooting

| Masalah | Solusi |
|---------|--------|
| `connection refused` ke node | Cek `docker compose ps`, pastikan container hidup |
| FDW query error | Jalankan ulang `sql/fdw/setup_fdw.sql` |
| Demo 3 gagal terus | Cek `docker exec postgres-pusat pg_isready` |
| Mau reset di tengah demo | `bash scripts/reset_env.sh` + setup FDW ulang |
| Port sudah dipakai | Ubah port mapping di `docker-compose.yml` |
