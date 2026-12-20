-- ============================================================
-- MBP 203 Veri Tabanı - Dönem Sonu Projesi
-- Senaryo : Drone Teslimat Filosu
-- Dosya   : 01_schema.sql  (veri tabanı ve tablo yapısı)
-- Kullanım: MAMP MySQL üzerinde sırayla çalıştırılır.
-- ============================================================

DROP DATABASE IF EXISTS drone_teslimat;
CREATE DATABASE drone_teslimat
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE drone_teslimat;

-- ------------------------------------------------------------
-- 1) İSTASYONLAR  (drone kalkış üsleri / hub'lar)
-- ------------------------------------------------------------
CREATE TABLE istasyonlar (
  istasyon_id   INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  istasyon_adi  VARCHAR(60)   NOT NULL,
  sehir         VARCHAR(50)   NOT NULL,
  adres         VARCHAR(255)  NOT NULL,
  enlem         DECIMAL(9,6)  NOT NULL,
  boylam        DECIMAL(9,6)  NOT NULL,
  aktif_mi      TINYINT(1)    NOT NULL DEFAULT 1,
  PRIMARY KEY (istasyon_id),
  UNIQUE KEY uq_istasyon_adi (istasyon_adi)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 2) DRONE_MODELLERI
-- ------------------------------------------------------------
CREATE TABLE drone_modelleri (
  model_id                INT UNSIGNED NOT NULL AUTO_INCREMENT,
  model_adi               VARCHAR(60)  NOT NULL,
  uretici                 VARCHAR(60)  NOT NULL,
  maks_yuk_kg             DECIMAL(5,2) NOT NULL,
  maks_menzil_km          DECIMAL(6,2) NOT NULL,
  maks_hiz_kmh            DECIMAL(5,2) NOT NULL,
  batarya_kapasitesi_mah  INT UNSIGNED NOT NULL,
  PRIMARY KEY (model_id),
  UNIQUE KEY uq_model_adi (model_adi),
  CONSTRAINT chk_model_yuk   CHECK (maks_yuk_kg > 0),
  CONSTRAINT chk_model_menzil CHECK (maks_menzil_km > 0)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 3) PILOTLAR
-- ------------------------------------------------------------
CREATE TABLE pilotlar (
  pilot_id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  ad                 VARCHAR(50)  NOT NULL,
  soyad              VARCHAR(50)  NOT NULL,
  tc_no              CHAR(11)     NOT NULL,
  telefon            VARCHAR(15)  NOT NULL,
  ise_giris_tarihi   DATE         NOT NULL,
  aktif_mi           TINYINT(1)   NOT NULL DEFAULT 1,
  PRIMARY KEY (pilot_id),
  UNIQUE KEY uq_pilot_tc      (tc_no),
  UNIQUE KEY uq_pilot_telefon (telefon)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 4) DRONLAR  (filo envanteri ve anlık durum)
--    FK kuralları: ON DELETE RESTRICT + ON UPDATE CASCADE
-- ------------------------------------------------------------
CREATE TABLE dronlar (
  dron_id           INT UNSIGNED   NOT NULL AUTO_INCREMENT,
  seri_no           VARCHAR(20)    NOT NULL,
  model_id          INT UNSIGNED   NOT NULL,
  istasyon_id       INT UNSIGNED   NOT NULL,
  batarya_yuzdesi   TINYINT UNSIGNED NOT NULL DEFAULT 100,
  durum             ENUM('Musait','Gorevde','Sarjda','Bakimda')
                    NOT NULL DEFAULT 'Musait',
  toplam_ucus_saati DECIMAL(7,1)   NOT NULL DEFAULT 0.0,
  son_bakim_tarihi  DATE           NULL,
  PRIMARY KEY (dron_id),
  UNIQUE KEY uq_dron_serino (seri_no),
  CONSTRAINT chk_dron_batarya CHECK (batarya_yuzdesi BETWEEN 0 AND 100),
  CONSTRAINT fk_dron_model
    FOREIGN KEY (model_id)    REFERENCES drone_modelleri (model_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_dron_istasyon
    FOREIGN KEY (istasyon_id) REFERENCES istasyonlar (istasyon_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 5) PILOT_YETKINLIK  (M:N ara tablosu: pilot <-> drone modeli)
-- ------------------------------------------------------------
CREATE TABLE pilot_yetkinlik (
  pilot_id           INT UNSIGNED NOT NULL,
  model_id           INT UNSIGNED NOT NULL,
  yeterlilik_tarihi  DATE         NOT NULL,
  PRIMARY KEY (pilot_id, model_id),
  CONSTRAINT fk_yetkin_pilot
    FOREIGN KEY (pilot_id) REFERENCES pilotlar (pilot_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_yetkin_model
    FOREIGN KEY (model_id) REFERENCES drone_modelleri (model_id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 6) MUSTERILER
-- ------------------------------------------------------------
CREATE TABLE musteriler (
  musteri_id     INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  ad             VARCHAR(50)   NOT NULL,
  soyad          VARCHAR(50)   NOT NULL,
  telefon        VARCHAR(15)   NOT NULL,
  eposta         VARCHAR(100)  NOT NULL,
  adres          VARCHAR(255)  NOT NULL,
  kayit_tarihi   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (musteri_id),
  UNIQUE KEY uq_musteri_telefon (telefon),
  UNIQUE KEY uq_musteri_eposta  (eposta)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 7) ROTALAR
-- ------------------------------------------------------------
CREATE TABLE rotalar (
  rota_id              INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  rota_adi             VARCHAR(60)   NOT NULL,
  kalkis_istasyon_id   INT UNSIGNED  NOT NULL,
  varis_enlem          DECIMAL(9,6)  NOT NULL,
  varis_boylam         DECIMAL(9,6)  NOT NULL,
  mesafe_km            DECIMAL(6,2)  NOT NULL,
  tahmini_sure_dk      INT UNSIGNED  NOT NULL,
  risk_seviyesi        ENUM('Dusuk','Orta','Yuksek') NOT NULL DEFAULT 'Dusuk',
  PRIMARY KEY (rota_id),
  UNIQUE KEY uq_rota_adi (rota_adi),
  CONSTRAINT chk_rota_mesafe CHECK (mesafe_km > 0),
  CONSTRAINT chk_rota_sure   CHECK (tahmini_sure_dk > 0),
  CONSTRAINT fk_rota_istasyon
    FOREIGN KEY (kalkis_istasyon_id) REFERENCES istasyonlar (istasyon_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 8) TESLIMATLAR  (projenin ana işlem tablosu)
--    FK kuralları: RESTRICT (müşteri, rota),
--                  SET NULL (dron, pilot), ON UPDATE CASCADE
-- ------------------------------------------------------------
CREATE TABLE teslimatlar (
  teslimat_id        INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  takip_kodu         VARCHAR(15)   NOT NULL,
  musteri_id         INT UNSIGNED  NOT NULL,
  dron_id            INT UNSIGNED  NULL,
  pilot_id           INT UNSIGNED  NULL,
  rota_id            INT UNSIGNED  NOT NULL,
  paket_agirligi_kg  DECIMAL(5,2)  NOT NULL,
  paket_turu         ENUM('Ilac','Yiyecek','Elektronik','Belge','Diger')
                     NOT NULL DEFAULT 'Diger',
  teslimat_durumu    ENUM('Beklemede','Atandi','Yolda','Teslim_Edildi','Iptal','Basarisiz')
                     NOT NULL DEFAULT 'Beklemede',
  ucret              DECIMAL(8,2)  NOT NULL DEFAULT 0.00,
  talep_zamani       DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  teslim_zamani      DATETIME      NULL,
  PRIMARY KEY (teslimat_id),
  UNIQUE KEY uq_takip_kodu (takip_kodu),
  CONSTRAINT chk_paket_agirligi CHECK (paket_agirligi_kg > 0),
  CONSTRAINT chk_ucret CHECK (ucret >= 0),
  CONSTRAINT chk_teslimat_zaman CHECK (teslim_zamani IS NULL OR teslim_zamani >= talep_zamani),
  CONSTRAINT fk_teslimat_musteri
    FOREIGN KEY (musteri_id) REFERENCES musteriler (musteri_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_teslimat_dron
    FOREIGN KEY (dron_id) REFERENCES dronlar (dron_id)
    ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_teslimat_pilot
    FOREIGN KEY (pilot_id) REFERENCES pilotlar (pilot_id)
    ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_teslimat_rota
    FOREIGN KEY (rota_id) REFERENCES rotalar (rota_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 9) BAKIM_KAYITLARI
-- ------------------------------------------------------------
CREATE TABLE bakim_kayitlari (
  bakim_id              INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  dron_id               INT UNSIGNED  NOT NULL,
  bakim_turu            ENUM('Periyodik','Ariza','Batarya_Degisimi','Yazilim') NOT NULL,
  bakim_tarihi          DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  aciklama              VARCHAR(255)  NOT NULL,
  maliyet               DECIMAL(8,2)  NOT NULL DEFAULT 0.00,
  sonraki_bakim_tarihi  DATE          NULL,
  PRIMARY KEY (bakim_id),
  CONSTRAINT chk_bakim_maliyet CHECK (maliyet >= 0),
  CONSTRAINT fk_bakim_dron
    FOREIGN KEY (dron_id) REFERENCES dronlar (dron_id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 10) BAKIM_RAPORU  (1:1 ilişki - her bakımın en fazla bir
--     detaylı teknik raporu olur; bakim_id UNIQUE ile sağlanır)
-- ------------------------------------------------------------
CREATE TABLE bakim_raporu (
  rapor_id      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  bakim_id      INT UNSIGNED NOT NULL,
  teknisyen     VARCHAR(60)  NOT NULL,
  rapor_metni   TEXT         NOT NULL,
  rapor_tarihi  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (rapor_id),
  UNIQUE KEY uq_rapor_bakim (bakim_id),
  CONSTRAINT fk_rapor_bakim
    FOREIGN KEY (bakim_id) REFERENCES bakim_kayitlari (bakim_id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 11) PARÇALAR  (yedek parça stoğu)
-- ------------------------------------------------------------
CREATE TABLE parcalar (
  parca_id     INT UNSIGNED NOT NULL AUTO_INCREMENT,
  parca_adi    VARCHAR(60)  NOT NULL,
  stok_adedi   INT          NOT NULL DEFAULT 0,
  birim_fiyat  DECIMAL(8,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (parca_id),
  CONSTRAINT chk_parca_stok  CHECK (stok_adedi >= 0),
  CONSTRAINT chk_parca_fiyat CHECK (birim_fiyat >= 0)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- 12) BAKIM_PARCALARI  (M:N ara tablosu: bakım <-> parça)
-- ------------------------------------------------------------
CREATE TABLE bakim_parcalari (
  bakim_id         INT UNSIGNED NOT NULL,
  parca_id         INT UNSIGNED NOT NULL,
  kullanilan_adet  INT          NOT NULL DEFAULT 1,
  PRIMARY KEY (bakim_id, parca_id),
  CONSTRAINT chk_bakim_parca_adet CHECK (kullanilan_adet > 0),
  CONSTRAINT fk_bakimparca_bakim
    FOREIGN KEY (bakim_id) REFERENCES bakim_kayitlari (bakim_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_bakimparca_parca
    FOREIGN KEY (parca_id) REFERENCES parcalar (parca_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- LOG VE ARŞİV TABLOLARI (trigger'lar tarafından doldurulur)
-- ============================================================

CREATE TABLE dron_log (
  log_id       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  dron_id      INT UNSIGNED NOT NULL,
  islem        VARCHAR(10)  NOT NULL,   -- INSERT
  yeni_durum   VARCHAR(10)  NULL,
  log_zamani   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (log_id)
) ENGINE=InnoDB;

CREATE TABLE dron_arsiv (
  arsiv_id       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  dron_id        INT UNSIGNED NOT NULL,
  seri_no        VARCHAR(20)  NOT NULL,
  model_adi      VARCHAR(60)  NOT NULL,
  toplam_ucus_saati DECIMAL(7,1) NOT NULL DEFAULT 0.0,
  silme_zamani   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (arsiv_id)
) ENGINE=InnoDB;

CREATE TABLE teslimat_log (
  log_id       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  teslimat_id  INT UNSIGNED NOT NULL,
  islem        VARCHAR(10)  NOT NULL,              -- INSERT / UPDATE
  eski_durum   VARCHAR(15)  NULL,
  yeni_durum   VARCHAR(15)  NULL,
  log_zamani   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (log_id)
) ENGINE=InnoDB;

CREATE TABLE teslimat_arsiv (
  arsiv_id       INT UNSIGNED NOT NULL AUTO_INCREMENT,
  teslimat_id    INT UNSIGNED NOT NULL,
  takip_kodu     VARCHAR(15)  NOT NULL,
  musteri_id     INT UNSIGNED NOT NULL,
  dron_id        INT UNSIGNED NULL,
  rota_id        INT UNSIGNED NOT NULL,
  teslimat_durumu VARCHAR(15) NOT NULL,
  ucret          DECIMAL(8,2) NOT NULL DEFAULT 0.00,
  silme_zamani   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (arsiv_id)
) ENGINE=InnoDB;
