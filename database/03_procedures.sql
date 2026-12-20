-- ============================================================
-- MBP 203 - Drone Teslimat Filosu
-- Dosya   : 03_procedures.sql (21 stored procedure)
-- İçerik  : INNER JOIN / LEFT JOIN, GROUP BY + HAVING,
--           alt sorgu (subquery), INSERT / UPDATE / DELETE,
--           transaction (START TRANSACTION - COMMIT - ROLLBACK)
-- Kural   : Arayüz veri tabanına doğrudan SQL göndermez,
--           yalnızca CALL ile prosedür çağırır.
-- ============================================================

USE drone_teslimat;

DELIMITER $$

-- ============================================================
-- 1) sp_dron_durum_ozeti (parametresiz)
--    Filoyu durumlara göre GROUP BY ile sayar. (GROUP BY örneği)
-- ============================================================
CREATE PROCEDURE sp_dron_durum_ozeti()
BEGIN
    SELECT durum AS filo_durumu,
           COUNT(*)            AS dron_sayisi,
           ROUND(AVG(batarya_yuzdesi), 1) AS ortalama_batarya
    FROM dronlar
    GROUP BY durum
    ORDER BY dron_sayisi DESC;
END$$

-- ============================================================
-- 2) sp_musait_dronlari_listele (parametresiz)
--    Göreve hazır dronları model bilgisiyle listeler.
--    (INNER JOIN örneği)
-- ============================================================
CREATE PROCEDURE sp_musait_dronlari_listele()
BEGIN
    SELECT d.dron_id, d.seri_no, m.model_adi, m.maks_yuk_kg,
           d.batarya_yuzdesi, i.istasyon_adi
    FROM dronlar d
    INNER JOIN drone_modelleri m ON m.model_id = d.model_id
    INNER JOIN istasyonlar i     ON i.istasyon_id = d.istasyon_id
    WHERE d.durum = 'Musait'
      AND d.batarya_yuzdesi >= 20
    ORDER BY d.batarya_yuzdesi DESC;
END$$

-- ============================================================
-- 3) sp_bekleyen_teslimatlar (parametresiz)
--    Henüz dron atanmamış (atanamamış) teslimatlar.
--    (LEFT JOIN örneği: dron ataması olmayanlar NULL döner)
-- ============================================================
CREATE PROCEDURE sp_bekleyen_teslimatlar()
BEGIN
    SELECT t.teslimat_id, t.takip_kodu,
           CONCAT(m.ad, ' ', m.soyad) AS musteri,
           m.telefon,
           r.rota_adi,
           t.paket_turu,
           t.paket_agirligi_kg,
           t.ucret,
           t.talep_zamani,
           d.seri_no AS atanan_dron
    FROM teslimatlar t
    INNER JOIN musteriler m ON m.musteri_id = t.musteri_id
    INNER JOIN rotalar r    ON r.rota_id    = t.rota_id
    LEFT  JOIN dronlar d    ON d.dron_id    = t.dron_id
    WHERE t.teslimat_durumu = 'Beklemede'
    ORDER BY t.talep_zamani;
END$$

-- ============================================================
-- 4) sp_istasyon_performansi (parametresiz)
--    İstasyon bazında teslimat ve gelir özeti.
--    (INNER JOIN + GROUP BY + HAVING örneği)
-- ============================================================
CREATE PROCEDURE sp_istasyon_performansi()
BEGIN
    SELECT i.istasyon_adi,
           COUNT(t.teslimat_id)              AS teslimat_sayisi,
           SUM(CASE WHEN t.teslimat_durumu = 'Teslim_Edildi'
                    THEN 1 ELSE 0 END)       AS tamamlanan,
           ROUND(SUM(t.ucret), 2)            AS toplam_gelir,
           ROUND(AVG(t.ucret), 2)            AS ortalama_ucret
    FROM istasyonlar i
    INNER JOIN rotalar r      ON r.kalkis_istasyon_id = i.istasyon_id
    INNER JOIN teslimatlar t  ON t.rota_id = r.rota_id
    GROUP BY i.istasyon_id, i.istasyon_adi
    HAVING COUNT(t.teslimat_id) >= 1
    ORDER BY toplam_gelir DESC;
END$$

-- ============================================================
-- 5) sp_pilot_performansi (parametresiz)
--    Pilot bazında görev sayısı ve başarı oranı.
--    (LEFT JOIN + GROUP BY + HAVING örneği: hiç görev yapmamış
--     pilotlar da listeye dahil olur)
-- ============================================================
CREATE PROCEDURE sp_pilot_performansi()
BEGIN
    SELECT p.pilot_id,
           CONCAT(p.ad, ' ', p.soyad)            AS pilot,
           COUNT(t.teslimat_id)                  AS gorev_sayisi,
           SUM(CASE WHEN t.teslimat_durumu = 'Teslim_Edildi'
                    THEN 1 ELSE 0 END)           AS basarili_gorev,
           ROUND(SUM(t.ucret), 2)                AS getirdigi_gelir,
           ROUND(COALESCE(AVG(NULLIF(DATEDIFF(t.teslim_zamani, t.talep_zamani), 0)), 0), 1) AS ort_teslim_gunu
    FROM pilotlar p
    LEFT JOIN teslimatlar t ON t.pilot_id = p.pilot_id
    GROUP BY p.pilot_id, p.ad, p.soyad
    HAVING COUNT(t.teslimat_id) >= 0
    ORDER BY basarili_gorev DESC, gorev_sayisi DESC;
END$$

-- ============================================================
-- 6) sp_ortalama_alti_batarya (parametresiz)
--    Bataryası filo ortalamasının altında olan dronlar.
--    (Alt sorgu / subquery örneği)
-- ============================================================
CREATE PROCEDURE sp_ortalama_alti_batarya()
BEGIN
    SELECT d.dron_id, d.seri_no, m.model_adi,
           d.batarya_yuzdesi, d.durum
    FROM dronlar d
    INNER JOIN drone_modelleri m ON m.model_id = d.model_id
    WHERE d.batarya_yuzdesi < (SELECT ROUND(AVG(batarya_yuzdesi), 0)
                               FROM dronlar)
    ORDER BY d.batarya_yuzdesi ASC;
END$$

-- ============================================================
-- 7) sp_musterileri_listele (parametresiz)
--    Müşterileri teslimat sayılarıyla listeler.
-- ============================================================
CREATE PROCEDURE sp_musterileri_listele()
BEGIN
    SELECT m.musteri_id,
           CONCAT(m.ad, ' ', m.soyad) AS musteri,
           m.telefon,
           m.eposta,
           (SELECT COUNT(*) FROM teslimatlar t
             WHERE t.musteri_id = m.musteri_id) AS teslimat_sayisi
    FROM musteriler m
    ORDER BY m.musteri_id;
END$$

-- ============================================================
-- 8) sp_rotalari_listele (parametresiz)
-- ============================================================
CREATE PROCEDURE sp_rotalari_listele()
BEGIN
    SELECT r.rota_id, r.rota_adi, i.istasyon_adi AS kalkis_istasyonu,
           r.mesafe_km, r.tahmini_sure_dk, r.risk_seviyesi
    FROM rotalar r
    INNER JOIN istasyonlar i ON i.istasyon_id = r.kalkis_istasyon_id
    ORDER BY r.rota_id;
END$$

-- ============================================================
-- 9) sp_pilotlari_listele (parametresiz)
-- ============================================================
CREATE PROCEDURE sp_pilotlari_listele()
BEGIN
    SELECT p.pilot_id,
           CONCAT(p.ad, ' ', p.soyad) AS pilot,
           p.telefon,
           GROUP_CONCAT(m.model_adi SEPARATOR ', ') AS yetkin_modeller
    FROM pilotlar p
    LEFT JOIN pilot_yetkinlik py ON py.pilot_id = p.pilot_id
    LEFT JOIN drone_modelleri m  ON m.model_id  = py.model_id
    WHERE p.aktif_mi = 1
    GROUP BY p.pilot_id, p.ad, p.soyad, p.telefon
    ORDER BY p.pilot_id;
END$$

-- ============================================================
-- 10) sp_acik_bakimlar (parametresiz)
--     Devam eden bakımları listeler.
-- ============================================================
CREATE PROCEDURE sp_acik_bakimlar()
BEGIN
    SELECT b.bakim_id, d.seri_no, m.model_adi,
           b.bakim_turu, b.bakim_tarihi, b.aciklama, b.maliyet
    FROM bakim_kayitlari b
    INNER JOIN dronlar d        ON d.dron_id   = b.dron_id
    INNER JOIN drone_modelleri m ON m.model_id = d.model_id
    WHERE d.durum = 'Bakimda'
    ORDER BY b.bakim_tarihi;
END$$

-- ============================================================
-- 11) sp_teslimat_ara (parametreli)
--     Takip koduyla tek teslimatı detaylı getirir.
-- ============================================================
CREATE PROCEDURE sp_teslimat_ara(IN p_takip_kodu VARCHAR(15))
BEGIN
    SELECT t.teslimat_id, t.takip_kodu,
           CONCAT(m.ad, ' ', m.soyad) AS musteri,
           m.telefon, m.adres,
           r.rota_adi, r.mesafe_km,
           d.seri_no AS dron_serino,
           dm.model_adi,
           CONCAT(p.ad, ' ', p.soyad) AS pilot,
           t.paket_turu, t.paket_agirligi_kg,
           t.teslimat_durumu, t.ucret,
           t.talep_zamani, t.teslim_zamani
    FROM teslimatlar t
    INNER JOIN musteriler m        ON m.musteri_id = t.musteri_id
    INNER JOIN rotalar r           ON r.rota_id = t.rota_id
    LEFT  JOIN dronlar d           ON d.dron_id = t.dron_id
    LEFT  JOIN drone_modelleri dm  ON dm.model_id = d.model_id
    LEFT  JOIN pilotlar p          ON p.pilot_id = t.pilot_id
    WHERE t.takip_kodu = p_takip_kodu;
END$$

-- ============================================================
-- 12) sp_musteri_gecmisi (parametreli)
-- ============================================================
CREATE PROCEDURE sp_musteri_gecmisi(IN p_musteri_id INT UNSIGNED)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM musteriler WHERE musteri_id = p_musteri_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Musteri bulunamadi';
    END IF;

    SELECT t.takip_kodu, r.rota_adi, t.paket_turu,
           t.paket_agirligi_kg, t.teslimat_durumu, t.ucret,
           t.talep_zamani, t.teslim_zamani,
           d.seri_no AS dron_serino
    FROM teslimatlar t
    INNER JOIN rotalar r  ON r.rota_id = t.rota_id
    LEFT  JOIN dronlar d  ON d.dron_id = t.dron_id
    WHERE t.musteri_id = p_musteri_id
    ORDER BY t.talep_zamani DESC;
END$$

-- ============================================================
-- 13) sp_aylik_gelir (parametreli)
--     Seçilen ayın tamamlanan teslimat geliri.
-- ============================================================
CREATE PROCEDURE sp_aylik_gelir(IN p_yil INT, IN p_ay INT)
BEGIN
    SELECT COUNT(*)                AS teslimat_sayisi,
           ROUND(SUM(ucret), 2)    AS toplam_gelir,
           ROUND(AVG(ucret), 2)    AS ortalama_ucret
    FROM teslimatlar
    WHERE teslimat_durumu = 'Teslim_Edildi'
      AND YEAR(talep_zamani)  = p_yil
      AND MONTH(talep_zamani) = p_ay;

    SELECT paket_turu,
           COUNT(*)             AS adet,
           ROUND(SUM(ucret), 2) AS tur_geliri
    FROM teslimatlar
    WHERE teslimat_durumu = 'Teslim_Edildi'
      AND YEAR(talep_zamani)  = p_yil
      AND MONTH(talep_zamani) = p_ay
    GROUP BY paket_turu
    ORDER BY tur_geliri DESC;
END$$

-- ============================================================
-- 14) sp_teslimat_ekle (parametreli - INSERT + TRANSACTION)
--     Yeni teslimat oluşturur, ücreti hesaplar ve takip kodu
--     üretir. (OUT parametreli)
-- ============================================================
CREATE PROCEDURE sp_teslimat_ekle(
    IN  p_musteri_id   INT UNSIGNED,
    IN  p_rota_id      INT UNSIGNED,
    IN  p_agirlik      DECIMAL(5,2),
    IN  p_paket_turu   VARCHAR(12),
    OUT p_takip_kodu   VARCHAR(15)
)
BEGIN
    DECLARE v_rota_var   INT DEFAULT 0;
    DECLARE v_musteri_var INT DEFAULT 0;
    DECLARE v_mesafe     DECIMAL(6,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SELECT COUNT(*) INTO v_musteri_var FROM musteriler
      WHERE musteri_id = p_musteri_id;
    IF v_musteri_var = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Musteri bulunamadi';
    END IF;

    SELECT COUNT(*), MAX(mesafe_km) INTO v_rota_var, v_mesafe
      FROM rotalar WHERE rota_id = p_rota_id;
    IF v_rota_var = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rota bulunamadi';
    END IF;

    START TRANSACTION;

    -- takip_kodu UNIQUE ve NOT NULL olduğu için önce geçici
    -- benzersiz bir değer yazılır, ardından nihai kod atanır.
    INSERT INTO teslimatlar (takip_kodu, musteri_id, rota_id,
                             paket_agirligi_kg, paket_turu,
                             teslimat_durumu, ucret)
    VALUES (CONCAT('TMP', SUBSTRING(MD5(NOW(6)), 1, 12)),
            p_musteri_id, p_rota_id, p_agirlik, p_paket_turu,
            'Beklemede',
            ROUND(20 + p_agirlik * 5 + v_mesafe * 1.5, 2));

    SET p_takip_kodu = CONCAT('DKF-', LPAD(LAST_INSERT_ID(), 6, '0'));

    UPDATE teslimatlar
       SET takip_kodu = p_takip_kodu
     WHERE teslimat_id = LAST_INSERT_ID();

    COMMIT;
END$$

-- ============================================================
-- 15) sp_teslimat_atama (parametreli - UPDATE + TRANSACTION)
--     İş kuralları:
--     a) Teslimat 'Beklemede' olmalı.
--     b) Dron 'Musait' olmalı.
--     c) Bataryası %20'nin altındaki drona görev atanamaz.
--     d) Paket ağırlığı dronun maksimum yükünü aşamaz.
--     e) Pilot o drone modeli için yetkin olmalı (EXISTS alt sorgusu).
-- ============================================================
CREATE PROCEDURE sp_teslimat_atama(
    IN p_teslimat_id INT UNSIGNED,
    IN p_dron_id     INT UNSIGNED,
    IN p_pilot_id    INT UNSIGNED
)
BEGIN
    DECLARE v_teslimat_durum VARCHAR(15);
    DECLARE v_agirlik        DECIMAL(5,2);
    DECLARE v_batarya        TINYINT UNSIGNED;
    DECLARE v_dron_durum     VARCHAR(10);
    DECLARE v_model_id       INT UNSIGNED;
    DECLARE v_maks_yuk       DECIMAL(5,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT teslimat_durumu, paket_agirligi_kg
      INTO v_teslimat_durum, v_agirlik
    FROM teslimatlar
    WHERE teslimat_id = p_teslimat_id
    FOR UPDATE;

    IF v_teslimat_durum IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Teslimat bulunamadi';
    END IF;
    IF v_teslimat_durum <> 'Beklemede' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Atama yapilamaz: teslimat Beklemede durumunda degil';
    END IF;

    SELECT d.batarya_yuzdesi, d.durum, d.model_id, m.maks_yuk_kg
      INTO v_batarya, v_dron_durum, v_model_id, v_maks_yuk
    FROM dronlar d
    INNER JOIN drone_modelleri m ON m.model_id = d.model_id
    WHERE d.dron_id = p_dron_id
    FOR UPDATE;

    IF v_batarya IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Dron bulunamadi';
    END IF;
    IF v_dron_durum <> 'Musait' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Dron musait durumda degil';
    END IF;
    IF v_batarya < 20 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Gorev atama reddedildi: bataryasi %20''nin altindaki drona gorev atanamaz';
    END IF;
    IF v_agirlik > v_maks_yuk THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Paket agirligi dronun maksimum yuk kapasitesini asiyor';
    END IF;
    IF NOT EXISTS (SELECT 1
                   FROM pilot_yetkinlik
                   WHERE pilot_id = p_pilot_id
                     AND model_id = v_model_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Pilot bu drone modeli icin yetkin degil';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pilotlar
                   WHERE pilot_id = p_pilot_id AND aktif_mi = 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Pilot aktif degil';
    END IF;

    UPDATE teslimatlar
       SET dron_id = p_dron_id,
           pilot_id = p_pilot_id,
           teslimat_durumu = 'Atandi'
     WHERE teslimat_id = p_teslimat_id;

    UPDATE dronlar
       SET durum = 'Gorevde'
     WHERE dron_id = p_dron_id;

    COMMIT;
END$$

-- ============================================================
-- 16) sp_teslimat_tamamla (parametreli - UPDATE + TRANSACTION)
--     Teslimat 'Atandi' veya 'Yolda' ise tamamlanır; drone'un
--     bataryası rota mesafesine göre düşürülür, uçuş saati
--     artırılır, drone göreve göre serbest bırakılır.
-- ============================================================
CREATE PROCEDURE sp_teslimat_tamamla(IN p_teslimat_id INT UNSIGNED)
BEGIN
    DECLARE v_durum      VARCHAR(15);
    DECLARE v_dron_id    INT UNSIGNED;
    DECLARE v_batarya    TINYINT UNSIGNED;
    DECLARE v_mesafe     DECIMAL(6,2);
    DECLARE v_sure_dk    INT UNSIGNED;
    DECLARE v_yeni_batarya INT UNSIGNED;
    DECLARE v_dron_durum VARCHAR(10);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT t.teslimat_durumu, t.dron_id,
           d.batarya_yuzdesi, r.mesafe_km, r.tahmini_sure_dk
      INTO v_durum, v_dron_id, v_batarya, v_mesafe, v_sure_dk
    FROM teslimatlar t
    INNER JOIN dronlar d ON d.dron_id = t.dron_id
    INNER JOIN rotalar r ON r.rota_id = t.rota_id
    WHERE t.teslimat_id = p_teslimat_id
    FOR UPDATE;

    IF v_durum IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Teslimat bulunamadi veya dron atanmamis';
    END IF;
    IF v_durum NOT IN ('Atandi', 'Yolda') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Tamamlanamaz: teslimat Atandi veya Yolda durumunda degil';
    END IF;

    SET v_yeni_batarya = GREATEST(0, v_batarya - CEIL(v_mesafe * 1.2));
    SET v_dron_durum   = IF(v_yeni_batarya < 20, 'Sarjda', 'Musait');

    UPDATE teslimatlar
       SET teslimat_durumu = 'Teslim_Edildi',
           teslim_zamani = NOW()
     WHERE teslimat_id = p_teslimat_id;

    UPDATE dronlar
       SET batarya_yuzdesi = v_yeni_batarya,
           durum = v_dron_durum,
           toplam_ucus_saati = toplam_ucus_saati + ROUND(v_sure_dk / 60, 1)
     WHERE dron_id = v_dron_id;

    COMMIT;
END$$

-- ============================================================
-- 17) sp_teslimat_iptal (parametreli - UPDATE + TRANSACTION)
-- ============================================================
CREATE PROCEDURE sp_teslimat_iptal(IN p_teslimat_id INT UNSIGNED)
BEGIN
    DECLARE v_durum   VARCHAR(15);
    DECLARE v_dron_id INT UNSIGNED;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT teslimat_durumu, dron_id INTO v_durum, v_dron_id
    FROM teslimatlar
    WHERE teslimat_id = p_teslimat_id
    FOR UPDATE;

    IF v_durum IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Teslimat bulunamadi';
    END IF;
    IF v_durum IN ('Teslim_Edildi', 'Iptal') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Bu teslimat iptal edilemez';
    END IF;

    UPDATE teslimatlar
       SET teslimat_durumu = 'Iptal'
     WHERE teslimat_id = p_teslimat_id;

    IF v_dron_id IS NOT NULL THEN
        UPDATE dronlar
           SET durum = IF(batarya_yuzdesi < 20, 'Sarjda', 'Musait')
         WHERE dron_id = v_dron_id;
    END IF;

    COMMIT;
END$$

-- ============================================================
-- 18) sp_teslimat_sil (parametreli - DELETE)
--     Yalnızca 'Iptal' veya 'Basarisiz' teslimatlar silinebilir.
--     Silme öncesi BEFORE DELETE trigger kaydı arşive alır.
-- ============================================================
CREATE PROCEDURE sp_teslimat_sil(IN p_teslimat_id INT UNSIGNED)
BEGIN
    DECLARE v_durum VARCHAR(15);

    SELECT teslimat_durumu INTO v_durum
    FROM teslimatlar
    WHERE teslimat_id = p_teslimat_id;

    IF v_durum IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Teslimat bulunamadi';
    END IF;
    IF v_durum NOT IN ('Iptal', 'Basarisiz') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Silme reddedildi: yalnizca Iptal veya Basarisiz teslimatlar silinebilir';
    END IF;

    DELETE FROM teslimatlar WHERE teslimat_id = p_teslimat_id;
END$$

-- ============================================================
-- 19) sp_bakim_kaydi_ekle (parametreli - INSERT)
--     Görevdeki (Gorevde) drona bakım kaydı açılamaz.
--     Kayıt açılınca AFTER INSERT trigger dronu 'Bakimda'
--     durumuna otomatik alır.
-- ============================================================
CREATE PROCEDURE sp_bakim_kaydi_ekle(
    IN p_dron_id             INT UNSIGNED,
    IN p_bakim_turu          VARCHAR(20),
    IN p_aciklama            VARCHAR(255),
    IN p_maliyet             DECIMAL(8,2),
    IN p_sonraki_bakim_tarihi DATE
)
BEGIN
    DECLARE v_dron_durum VARCHAR(10);

    SELECT durum INTO v_dron_durum FROM dronlar WHERE dron_id = p_dron_id;

    IF v_dron_durum IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Dron bulunamadi';
    END IF;
    IF v_dron_durum = 'Gorevde' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Gorevdeki drona bakim kaydi acilamaz';
    END IF;

    INSERT INTO bakim_kayitlari (dron_id, bakim_turu, aciklama,
                                 maliyet, sonraki_bakim_tarihi)
    VALUES (p_dron_id, p_bakim_turu, p_aciklama,
            COALESCE(p_maliyet, 0), p_sonraki_bakim_tarihi);
END$$

-- ============================================================
-- 20) sp_bakim_tamamla (parametreli - UPDATE + TRANSACTION)
--     Bakımı kapatır; dron 'Musait' duruma döner ve
--     son bakım tarihi güncellenir.
-- ============================================================
CREATE PROCEDURE sp_bakim_tamamla(IN p_bakim_id INT UNSIGNED)
BEGIN
    DECLARE v_dron_id INT UNSIGNED;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT dron_id INTO v_dron_id
    FROM bakim_kayitlari
    WHERE bakim_id = p_bakim_id
    FOR UPDATE;

    IF v_dron_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Bakim kaydi bulunamadi';
    END IF;

    UPDATE dronlar
       SET durum = 'Musait',
           son_bakim_tarihi = CURDATE()
     WHERE dron_id = v_dron_id;

    COMMIT;
END$$

-- ============================================================
-- 21) sp_sarj_et (parametreli - UPDATE)
--     Görevdeki dron şarj edilemez; şarj sonrası batarya %100,
--     durum 'Musait' olur.
-- ============================================================
CREATE PROCEDURE sp_sarj_et(IN p_dron_id INT UNSIGNED)
BEGIN
    DECLARE v_durum VARCHAR(10);

    SELECT durum INTO v_durum FROM dronlar WHERE dron_id = p_dron_id;

    IF v_durum IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Dron bulunamadi';
    END IF;
    IF v_durum = 'Gorevde' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Gorevdeki dron sarj edilemez';
    END IF;

    UPDATE dronlar
       SET batarya_yuzdesi = 100,
           durum = 'Musait'
     WHERE dron_id = p_dron_id;
END$$

DELIMITER ;
