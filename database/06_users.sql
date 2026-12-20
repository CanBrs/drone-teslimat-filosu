-- ============================================================
-- MBP 203 - Drone Teslimat Filosu
-- Dosya : 06_users.sql
-- Amaç  : Arayüzün kullandığı, sinirli yetkili veri tabanı
--         kullanıcısı oluşturmak.
-- Not   : Kullanıcı yalnızca prosedür ÇAĞIRABİLİR (EXECUTE)
--         ve rapor view'lerinden OKUYABİLİR (SELECT).
--         Tablolara doğrudan erişimi yoktur.
-- ============================================================

USE drone_teslimat;

-- Arayüz uygulaması için kullanıcı (localhost TCP ve socket)
CREATE USER IF NOT EXISTS 'drone_app'@'localhost'
    IDENTIFIED BY 'Drone123!';
CREATE USER IF NOT EXISTS 'drone_app'@'127.0.0.1'
    IDENTIFIED BY 'Drone123!';

-- 1) Stored procedure'ları çağırma yetkisi (EXECUTE)
GRANT EXECUTE ON drone_teslimat.*
    TO 'drone_app'@'localhost';
GRANT EXECUTE ON drone_teslimat.*
    TO 'drone_app'@'127.0.0.1';

-- 2) Yalnızca rapor view'lerinden okuma yetkisi (SELECT)
GRANT SELECT ON drone_teslimat.vw_aktif_teslimatlar
    TO 'drone_app'@'localhost';
GRANT SELECT ON drone_teslimat.vw_aktif_teslimatlar
    TO 'drone_app'@'127.0.0.1';

GRANT SELECT ON drone_teslimat.vw_dron_saglik
    TO 'drone_app'@'localhost';
GRANT SELECT ON drone_teslimat.vw_dron_saglik
    TO 'drone_app'@'127.0.0.1';

GRANT SELECT ON drone_teslimat.vw_istasyon_ozet
    TO 'drone_app'@'localhost';
GRANT SELECT ON drone_teslimat.vw_istasyon_ozet
    TO 'drone_app'@'127.0.0.1';

FLUSH PRIVILEGES;
