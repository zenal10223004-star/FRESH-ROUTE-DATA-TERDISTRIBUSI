-- ============================================
-- SCHEMA: Server Wilayah (Node Lokal)
-- Digunakan oleh semua wilayah: Jawa, Sumatera, Kalimantan, Sulawesi, Papua
-- Isi seed-nya yang berbeda per wilayah
-- ============================================

CREATE TABLE petani (
    id_petani      VARCHAR(20) PRIMARY KEY,
    nama           VARCHAR(150) NOT NULL,
    alamat         TEXT,
    luas_lahan     NUMERIC(10,2),
    no_telepon     VARCHAR(15),
    wilayah_id     INT NOT NULL,
    tanggal_daftar TIMESTAMP DEFAULT now()
);

CREATE TABLE komoditas (
    id              INT PRIMARY KEY,
    nama_komoditas  VARCHAR(150) NOT NULL,
    kategori        VARCHAR(50),
    satuan          VARCHAR(20) DEFAULT 'kg'
);

-- Stok lokal komoditas di wilayah ini
CREATE TABLE stok (
    id              SERIAL PRIMARY KEY,
    komoditas_id    INT NOT NULL REFERENCES komoditas(id),
    jumlah          NUMERIC(12,2) NOT NULL,
    satuan          VARCHAR(20) DEFAULT 'kg',
    is_replicated   BOOLEAN DEFAULT false,
    timestamp_update TIMESTAMP DEFAULT now(),
    UNIQUE (komoditas_id)
);

-- Data panen dari petani
CREATE TABLE panen (
    id              SERIAL PRIMARY KEY,
    id_petani       VARCHAR(20) REFERENCES petani(id_petani),
    komoditas_id    INT NOT NULL REFERENCES komoditas(id),
    jumlah          NUMERIC(12,2) NOT NULL,
    tanggal_panen   DATE NOT NULL,
    kualitas        VARCHAR(20) DEFAULT 'standar',
    catatan         TEXT
);

-- Pengiriman komoditas ke luar wilayah
CREATE TABLE pengiriman (
    id              SERIAL PRIMARY KEY,
    komoditas_id    INT NOT NULL REFERENCES komoditas(id),
    tujuan_wilayah  INT,
    jumlah          NUMERIC(12,2) NOT NULL,
    status          VARCHAR(20) DEFAULT 'direncanakan',
    tanggal_kirim   TIMESTAMP,
    tanggal_sampai  TIMESTAMP,
    catatan         TEXT
);
