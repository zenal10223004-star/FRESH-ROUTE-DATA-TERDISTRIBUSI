-- ============================================
-- SCHEMA: Server Pusat (Node Koordinator)
-- FreshRoute - Manajemen Stok Komoditas Pertanian
-- ============================================

CREATE TABLE komoditas (
    id              SERIAL PRIMARY KEY,
    nama_komoditas  VARCHAR(150) NOT NULL,
    kategori        VARCHAR(50),
    satuan          VARCHAR(20) DEFAULT 'kg',
    deskripsi       TEXT
);

CREATE TABLE wilayah (
    id              SERIAL PRIMARY KEY,
    nama_wilayah    VARCHAR(100) NOT NULL,
    kode_wilayah    VARCHAR(10) UNIQUE NOT NULL,
    ibukota         VARCHAR(100)
);

-- Replika stok dari setiap wilayah via 2PC (REQ-F-15, REQ-NF-02)
CREATE TABLE stok_replika (
    id              SERIAL PRIMARY KEY,
    komoditas_id    INT NOT NULL REFERENCES komoditas(id),
    wilayah_id      INT NOT NULL REFERENCES wilayah(id),
    jumlah          NUMERIC(12,2) NOT NULL,
    satuan          VARCHAR(20) DEFAULT 'kg',
    checksum_hmac   VARCHAR(64),
    timestamp_update TIMESTAMP DEFAULT now(),
    UNIQUE (komoditas_id, wilayah_id)
);

-- Harga patokan nasional per komoditas
CREATE TABLE harga_patokan (
    id              SERIAL PRIMARY KEY,
    komoditas_id    INT NOT NULL REFERENCES komoditas(id),
    harga           NUMERIC(12,2) NOT NULL,
    tanggal_berlaku DATE NOT NULL,
    wilayah_id      INT REFERENCES wilayah(id)
);

-- Log transfer/distribusi antar wilayah (2PC)
CREATE TABLE transfer_log (
    id                SERIAL PRIMARY KEY,
    komoditas_id      INT NOT NULL REFERENCES komoditas(id),
    asal_wilayah      INT NOT NULL REFERENCES wilayah(id),
    tujuan_wilayah    INT NOT NULL REFERENCES wilayah(id),
    jumlah            NUMERIC(12,2) NOT NULL,
    status            VARCHAR(20) DEFAULT 'pending',
    timestamp_request TIMESTAMP DEFAULT now(),
    timestamp_selesai TIMESTAMP
);

COMMENT ON TABLE stok_replika IS 'Replika data stok dari seluruh Server Wilayah via 2PC';
COMMENT ON TABLE transfer_log IS 'Log distribusi komoditas antar wilayah (cross-region transfer)';
