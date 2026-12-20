-- ============================================================
-- MBP 203 - Drone Teslimat Filosu
-- Dosya : 05_views_indexes.sql (3 VIEW, 4 INDEX)
-- ============================================================

USE drone_teslimat;

-- ------------------------------------------------------------
-- VIEW 1: vw_aktif_teslimatlar
-- Beklemede / Atandı / Yolda durumundaki teslimatların
-- müşteri, rota, dron ve pilot bilgisiyle hazır görüntüsü.
-- Arayüzün teslimat paneli bu view üzerinden okur.
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW vw_aktif_teslimatlar AS
SELECT t.teslimat_id,
       t.takip_kodu,
       CONCAT(m.ad, ' ', m.soyad)  AS musteri,
       m.telefon                   AS musteri_telefon,
       r.rota_adi,
       r.mesafe_km,
       t.paket_turu,
       t.paket_agirligi_kg,
       t.teslimat_durumu,
       t.ucret,
       t.talep_zamani,
       d.seri_no                   AS dron_serino,
       CONCAT(p.ad, ' ', p.soyad)  AS pilot
FROM teslimatlar t
INNER JOIN musteriler m ON m.musteri_id = t.musteri_id
INNER JOIN rotalar r    ON r.rota_id    = t.rota_id
LEFT  JOIN dronlar d    ON d.dron_id    = t.dron_id
LEFT  JOIN pilotlar p   ON p.pilot_id   = t.pilot_id
WHERE t.teslimat_durumu IN ('Beklemede', 'Atandi', 'Yolda');

-- ------------------------------------------------------------
-- VIEW 2: vw_dron_saglik
-- Filo sağlık paneli: batarya, durum, son bakımdan beri
-- geçen gün ve toplam bakım sayısı (alt sorgu ile).
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW vw_dron_saglik AS
SELECT d.dron_id,
       d.seri_no,
       m.model_adi,
       i.istasyon_adi,
       d.batarya_yuzdesi,
       d.durum,
       d.toplam_ucus_saati,
       d.son_bakim_tarihi,
       CASE WHEN d.son_bakim_tarihi IS NULL
            THEN NULL
            ELSE DATEDIFF(CURDATE(), d.son_bakim_tarihi)
       END AS son_bakimdan_beri_gun,
       (SELECT COUNT(*) FROM bakim_kayitlari b
         WHERE b.dron_id = d.dron_id) AS bakim_sayisi
FROM dronlar d
INNER JOIN drone_modelleri m ON m.model_id    = d.model_id
INNER JOIN istasyonlar i     ON i.istasyon_id = d.istasyon_id;

-- ------------------------------------------------------------
-- VIEW 3: vw_istasyon_ozet
-- İstasyon başına drone sayısı ve bekleyen teslimat özeti.
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW vw_istasyon_ozet AS
SELECT i.istasyon_id,
       i.istasyon_adi,
       i.sehir,
       i.aktif_mi,
       (SELECT COUNT(*) FROM dronlar d
         WHERE d.istasyon_id = i.istasyon_id) AS dron_sayisi,
       (SELECT COUNT(*) FROM rotalar r
         WHERE r.kalkis_istasyon_id = i.istasyon_id) AS rota_sayisi
FROM istasyonlar i;

-- ------------------------------------------------------------
-- INDEX 1: teslimatlar(teslimat_durumu)
-- Gerekçe: Arayüz ve raporlar en sık teslimat durumuna göre
-- filtreler (bekleyen teslimatlar, aktif görevler). Durum
-- sütunu WHERE koşullarında sürekli kullanıldığı için
-- tarama maliyetini düşürür.
-- ------------------------------------------------------------
CREATE INDEX idx_teslimat_durum
    ON teslimatlar (teslimat_durumu);

-- ------------------------------------------------------------
-- INDEX 2: dronlar(durum, batarya_yuzdesi) - bileşik index
-- Gerekçe: Görev atama prosedürü ve arayüz her seferinde
-- 'Musait' + batarya >= 20 dron arar. İki sütunun birlikte
-- sorgulanması nedeniyle bileşik index en iyi sonucu verir.
-- ------------------------------------------------------------
CREATE INDEX idx_dron_durum_batarya
    ON dronlar (durum, batarya_yuzdesi);

-- ------------------------------------------------------------
-- INDEX 3: teslimatlar(musteri_id)
-- Gerekçe: Müşteri teslimat geçmişi sorgusu (sp_musteri_gecmisi)
-- müşteri kimliğine göre arama yapar; FK sütunu üzerindeki
-- index JOIN performansını artırır.
-- ------------------------------------------------------------
CREATE INDEX idx_teslimat_musteri
    ON teslimatlar (musteri_id);

-- ------------------------------------------------------------
-- INDEX 4: teslimatlar(talep_zamani)
-- Gerekçe: Aylık gelir raporu ve zamana göre sıralama
-- talep_zamani sütununu kullanır; tarih aralığı sorguları
-- bu index ile hızlanır.
-- ------------------------------------------------------------
CREATE INDEX idx_teslimat_talep
    ON teslimatlar (talep_zamani);
