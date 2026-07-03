-- ============================================
-- SETUP FDW (Foreign Data Wrapper) di Server Pusat
-- AMAN dijalankan berulang kali (idempotent)
-- Jalankan SETELAH semua container up & seed selesai:
--   docker exec -i postgres-pusat psql -U admin -d freshroute_pusat < sql/fdw/setup_fdw.sql
-- ============================================

CREATE EXTENSION IF NOT EXISTS postgres_fdw;

-- Hapus semua foreign object yang ada (biar idempotent)
DROP VIEW IF EXISTS panen_all_wilayah CASCADE;
DROP VIEW IF EXISTS petani_all_wilayah CASCADE;
DROP VIEW IF EXISTS stok_all_wilayah CASCADE;

DO $$ BEGIN
    DROP SERVER IF EXISTS papua_server CASCADE;
    DROP SERVER IF EXISTS sulawesi_server CASCADE;
    DROP SERVER IF EXISTS kalimantan_server CASCADE;
    DROP SERVER IF EXISTS sumatera_server CASCADE;
    DROP SERVER IF EXISTS jawa_server CASCADE;
EXCEPTION WHEN OTHERS THEN END;
$$;

-- ---------- Koneksi ke Server Jawa ----------
CREATE SERVER jawa_server
    FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (host 'postgres-jawa', port '5432', dbname 'freshroute_jawa');

CREATE USER MAPPING FOR admin
    SERVER jawa_server
    OPTIONS (user 'admin', password 'admin123');

CREATE SCHEMA IF NOT EXISTS fdw_jawa;
IMPORT FOREIGN SCHEMA public
    LIMIT TO (stok, petani, panen, pengiriman)
    FROM SERVER jawa_server INTO fdw_jawa;

-- ---------- Koneksi ke Server Sumatera ----------
CREATE SERVER sumatera_server
    FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (host 'postgres-sumatera', port '5432', dbname 'freshroute_sumatera');

CREATE USER MAPPING FOR admin
    SERVER sumatera_server
    OPTIONS (user 'admin', password 'admin123');

CREATE SCHEMA IF NOT EXISTS fdw_sumatera;
IMPORT FOREIGN SCHEMA public
    LIMIT TO (stok, petani, panen, pengiriman)
    FROM SERVER sumatera_server INTO fdw_sumatera;

-- ---------- Koneksi ke Server Kalimantan ----------
CREATE SERVER kalimantan_server
    FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (host 'postgres-kalimantan', port '5432', dbname 'freshroute_kalimantan');

CREATE USER MAPPING FOR admin
    SERVER kalimantan_server
    OPTIONS (user 'admin', password 'admin123');

CREATE SCHEMA IF NOT EXISTS fdw_kalimantan;
IMPORT FOREIGN SCHEMA public
    LIMIT TO (stok, petani, panen, pengiriman)
    FROM SERVER kalimantan_server INTO fdw_kalimantan;

-- ---------- Koneksi ke Server Sulawesi ----------
CREATE SERVER sulawesi_server
    FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (host 'postgres-sulawesi', port '5432', dbname 'freshroute_sulawesi');

CREATE USER MAPPING FOR admin
    SERVER sulawesi_server
    OPTIONS (user 'admin', password 'admin123');

CREATE SCHEMA IF NOT EXISTS fdw_sulawesi;
IMPORT FOREIGN SCHEMA public
    LIMIT TO (stok, petani, panen, pengiriman)
    FROM SERVER sulawesi_server INTO fdw_sulawesi;

-- ---------- Koneksi ke Server Papua ----------
CREATE SERVER papua_server
    FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (host 'postgres-papua', port '5432', dbname 'freshroute_papua');

CREATE USER MAPPING FOR admin
    SERVER papua_server
    OPTIONS (user 'admin', password 'admin123');

CREATE SCHEMA IF NOT EXISTS fdw_papua;
IMPORT FOREIGN SCHEMA public
    LIMIT TO (stok, petani, panen, pengiriman)
    FROM SERVER papua_server INTO fdw_papua;

-- ---------- View gabungan untuk Dashboard Analitik ----------
CREATE OR REPLACE VIEW stok_all_wilayah AS
    SELECT 'Jawa' AS asal_wilayah, * FROM fdw_jawa.stok
    UNION ALL
    SELECT 'Sumatera' AS asal_wilayah, * FROM fdw_sumatera.stok
    UNION ALL
    SELECT 'Kalimantan' AS asal_wilayah, * FROM fdw_kalimantan.stok
    UNION ALL
    SELECT 'Sulawesi' AS asal_wilayah, * FROM fdw_sulawesi.stok
    UNION ALL
    SELECT 'Papua' AS asal_wilayah, * FROM fdw_papua.stok;

CREATE OR REPLACE VIEW petani_all_wilayah AS
    SELECT 'Jawa' AS asal_wilayah, * FROM fdw_jawa.petani
    UNION ALL
    SELECT 'Sumatera' AS asal_wilayah, * FROM fdw_sumatera.petani
    UNION ALL
    SELECT 'Kalimantan' AS asal_wilayah, * FROM fdw_kalimantan.petani
    UNION ALL
    SELECT 'Sulawesi' AS asal_wilayah, * FROM fdw_sulawesi.petani
    UNION ALL
    SELECT 'Papua' AS asal_wilayah, * FROM fdw_papua.petani;

CREATE OR REPLACE VIEW panen_all_wilayah AS
    SELECT 'Jawa' AS asal_wilayah, * FROM fdw_jawa.panen
    UNION ALL
    SELECT 'Sumatera' AS asal_wilayah, * FROM fdw_sumatera.panen
    UNION ALL
    SELECT 'Kalimantan' AS asal_wilayah, * FROM fdw_kalimantan.panen
    UNION ALL
    SELECT 'Sulawesi' AS asal_wilayah, * FROM fdw_sulawesi.panen
    UNION ALL
    SELECT 'Papua' AS asal_wilayah, * FROM fdw_papua.panen;

SELECT 'FDW setup selesai. Coba: SELECT asal_wilayah, COUNT(*) FROM stok_all_wilayah GROUP BY asal_wilayah;' AS info;
