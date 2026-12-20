-- ============================================================
-- MBP 203 - Drone Teslimat Filosu
-- Dosya : 04_triggers.sql (8 trigger)
-- Kapsam: BEFORE (3) + AFTER (5) / INSERT (4) + UPDATE (2) +
--         DELETE (2) olay çeşitliliği
-- ============================================================

USE drone_teslimat;

DELIMITER $$

-- ============================================================
-- TR-1) tr_dron_gorev_batarya  (BEFORE UPDATE ON dronlar)
-- İş kuralı: Bataryası %20'nin altındaki drona görev atanamaz.
-- (Dron 'Gorevde' durumuna alınırken batarya kontrol edilir.)
-- ============================================================
CREATE TRIGGER tr_dron_gorev_batarya
BEFORE UPDATE ON dronlar
FOR EACH ROW
BEGIN
    IF NEW.durum = 'Gorevde' AND OLD.durum <> 'Gorevde'
       AND NEW.batarya_yuzdesi < 20 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Gorev atama reddedildi: bataryasi %20''nin altindaki drona gorev atanamaz';
    END IF;
END$$

-- ============================================================
-- TR-2) tr_dron_ekleme_log  (AFTER INSERT ON dronlar)
-- Flodaki her yeni dron log tablosuna kaydedilir.
-- ============================================================
CREATE TRIGGER tr_dron_ekleme_log
AFTER INSERT ON dronlar
FOR EACH ROW
BEGIN
    INSERT INTO dron_log (dron_id, islem, yeni_durum)
    VALUES (NEW.dron_id, 'INSERT', NEW.durum);
END$$

-- ============================================================
-- TR-3) tr_teslimat_ekleme_log  (AFTER INSERT ON teslimatlar)
-- Yeni oluşturulan her teslimat log tablosuna yazılır.
-- ============================================================
CREATE TRIGGER tr_teslimat_ekleme_log
AFTER INSERT ON teslimatlar
FOR EACH ROW
BEGIN
    INSERT INTO teslimat_log (teslimat_id, islem,
                              eski_durum, yeni_durum)
    VALUES (NEW.teslimat_id, 'INSERT', NULL, NEW.teslimat_durumu);
END$$

-- ============================================================
-- TR-4) tr_teslimat_durum_log  (AFTER UPDATE ON teslimatlar)
-- Teslimat durumu değiştiğinde eski/yeni durum loglanır.
-- ============================================================
CREATE TRIGGER tr_teslimat_durum_log
AFTER UPDATE ON teslimatlar
FOR EACH ROW
BEGIN
    IF OLD.teslimat_durumu <> NEW.teslimat_durumu THEN
        INSERT INTO teslimat_log (teslimat_id, islem,
                                  eski_durum, yeni_durum)
        VALUES (NEW.teslimat_id, 'UPDATE',
                OLD.teslimat_durumu, NEW.teslimat_durumu);
    END IF;
END$$

-- ============================================================
-- TR-5) tr_teslimat_arsivle  (BEFORE DELETE ON teslimatlar)
-- Silinen teslimat kalıcı olarak kaybolmadan arşive alınır.
-- ============================================================
CREATE TRIGGER tr_teslimat_arsivle
BEFORE DELETE ON teslimatlar
FOR EACH ROW
BEGIN
    INSERT INTO teslimat_arsiv (teslimat_id, takip_kodu, musteri_id,
                                dron_id, rota_id,
                                teslimat_durumu, ucret)
    VALUES (OLD.teslimat_id, OLD.takip_kodu, OLD.musteri_id,
            OLD.dron_id, OLD.rota_id,
            OLD.teslimat_durumu, OLD.ucret);
END$$

-- ============================================================
-- TR-6) tr_dron_arsivle  (BEFORE DELETE ON dronlar)
-- Silinen dron (fişi) model adıyla birlikte arşive alınır.
-- ============================================================
CREATE TRIGGER tr_dron_arsivle
BEFORE DELETE ON dronlar
FOR EACH ROW
BEGIN
    INSERT INTO dron_arsiv (dron_id, seri_no, model_adi,
                            toplam_ucus_saati)
    SELECT OLD.dron_id, OLD.seri_no, m.model_adi,
           OLD.toplam_ucus_saati
    FROM drone_modelleri m
    WHERE m.model_id = OLD.model_id;
END$$

-- ============================================================
-- TR-7) tr_bakim_durum_guncelle  (AFTER INSERT ON bakim_kayitlari)
-- Bakım kaydı açılan dron otomatik olarak 'Bakimda' durumuna
-- alınır (otomatik durum güncelleme).
-- ============================================================
CREATE TRIGGER tr_bakim_durum_guncelle
AFTER INSERT ON bakim_kayitlari
FOR EACH ROW
BEGIN
    UPDATE dronlar
       SET durum = 'Bakimda'
     WHERE dron_id = NEW.dron_id
       AND durum <> 'Gorevde';
END$$

-- ============================================================
-- TR-8) tr_stok_azalt  (AFTER INSERT ON bakim_parcalari)
-- Bakımda kullanılan parçalar için stok otomatik düşürülür
-- (stok güncelleme iş kuralı).
-- ============================================================
CREATE TRIGGER tr_stok_azalt
AFTER INSERT ON bakim_parcalari
FOR EACH ROW
BEGIN
    UPDATE parcalar
       SET stok_adedi = stok_adedi - NEW.kullanilan_adet
     WHERE parca_id = NEW.parca_id;
END$$

DELIMITER ;
