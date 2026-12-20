-- ============================================================
-- MBP 203 - Drone Teslimat Filosu
-- Dosya   : 02_data.sql  (anlamlı örnek veriler)
-- Not     : Ana tabloların her birinde en az 10 kayıt bulunur.
--           Bakım trigger'ı veri yüklemesi sırasında ilgili
--           dronları 'Bakimda' durumuna aldığı için, dronların
--           nihai demo durumları dosyanın sonundaki UPDATE
--           bloğu ile ayarlanır.
-- ============================================================

USE drone_teslimat;

-- ------------------------------------------------------------
-- İSTASYONLAR (10 kayıt)
-- ------------------------------------------------------------
INSERT INTO istasyonlar (istasyon_adi, sehir, adres, enlem, boylam, aktif_mi) VALUES
('Kadıköy Merkez Hub',      'İstanbul', 'Kozyatağı Mah. Ulaş Cad. No:12 Kadıköy', 40.983300, 29.033300, 1),
('Beşiktaş Üssü',           'İstanbul', 'Sinanpaşa Mah. Boğaz Cd. No:24 Beşiktaş', 41.043000, 29.008200, 1),
('Üsküdar Üssü',            'İstanbul', 'Mimar Sinan Mah. Hükümet Cad. No:3 Üsküdar', 41.026100, 29.015700, 1),
('Ataşehir Lojistik Üssü',  'İstanbul', 'Atatürk Mah. Kozyatağı Yolu No:8 Ataşehir', 40.993100, 29.127600, 1),
('Bakırköy Üssü',           'İstanbul', 'Zuhuratbaba Mah. İncirli Cad. No:41 Bakırköy', 40.978100, 28.874500, 1),
('Şişli Üssü',              'İstanbul', 'Feriköy Mah. Halide Edip Cd. No:66 Şişli', 41.060200, 28.987700, 1),
('Maltepe Üssü',            'İstanbul', 'Cevizli Mah. Bağdat Cad. No:210 Maltepe', 40.935700, 29.131000, 1),
('Beylikdüzü Üssü',         'İstanbul', 'Yakuplu Mah. Beykent Cd. No:19 Beylikdüzü', 41.003600, 28.641800, 1),
('Pendik Üssü',             'İstanbul', 'Orta Mah. Sahil Yolu No:5 Pendik', 40.877700, 29.237600, 0),
('Sarıyer Üssü',            'İstanbul', 'Yeni Mah. Bağdat Cad. No:88 Sarıyer', 41.168600, 29.057100, 1);

-- ------------------------------------------------------------
-- DRONE_MODELLERI (6 kayıt)
-- ------------------------------------------------------------
INSERT INTO drone_modelleri (model_adi, uretici, maks_yuk_kg, maks_menzil_km, maks_hiz_kmh, batarya_kapasitesi_mah) VALUES
('DJI Matrice 350 RTK', 'DJI',              9.00,  15.00, 83.00,  5880),
('DJI FlyCart 30',      'DJI',              40.00, 16.00, 72.00, 30000),
('HoverHaul HH-10',     'HoverHaul Teknoloji', 10.00, 18.00, 65.00, 12000),
('SkyPort SP-500',      'SkyPort Havacılık',   5.00,  12.00, 90.00,  8000),
('AeroDrift AD-200',    'AeroDrift',        2.50,   8.00, 100.00, 6000),
('QuadAir Quattro X2',  'QuadAir',          6.00,  14.00, 78.00, 10000);

-- ------------------------------------------------------------
-- PILOTLAR (10 kayıt)
-- ------------------------------------------------------------
INSERT INTO pilotlar (ad, soyad, tc_no, telefon, ise_giris_tarihi, aktif_mi) VALUES
('Emre',   'Yılmaz',  '12345678901', '05051234567', '2022-03-15', 1),
('Zeynep', 'Kaya',    '23456789012', '05061234568', '2021-07-01', 1),
('Murat',  'Demir',   '34567890123', '05071234569', '2023-01-10', 1),
('Selin',  'Arslan',  '45678901234', '05081234570', '2022-11-20', 1),
('Burak',  'Çelik',   '56789012345', '05091234571', '2020-05-05', 1),
('Ayşe',   'Koç',     '67890123456', '05301234572', '2023-06-15', 1),
('Can',    'Öztürk',  '78901234567', '05311234573', '2019-09-12', 1),
('Deniz',  'Şahin',   '89012345678', '05321234574', '2024-02-01', 1),
('Merve',  'Aydın',   '90123456789', '05331234575', '2021-04-18', 1),
('Onur',   'Aksoy',   '11223344556', '05341234576', '2023-10-30', 1);

-- ------------------------------------------------------------
-- DRONLAR (12 kayıt - durumlar dosya sonunda güncellenir)
-- ------------------------------------------------------------
INSERT INTO dronlar (seri_no, model_id, istasyon_id, batarya_yuzdesi, durum, toplam_ucus_saati, son_bakim_tarihi) VALUES
('DRN-1001', 1, 1, 92, 'Musait', 412.5, '2026-11-15'),
('DRN-1002', 1, 1, 15, 'Musait', 388.0, '2026-11-20'),
('DRN-1003', 2, 1, 78, 'Musait', 205.3, '2026-12-01'),
('DRN-1004', 2, 2, 64, 'Musait', 460.8, '2026-10-10'),
('DRN-1005', 3, 2, 88, 'Musait', 156.4, '2026-11-25'),
('DRN-1006', 3, 3, 12, 'Musait', 301.7, '2026-12-05'),
('DRN-1007', 4, 3, 55, 'Musait', 244.9, '2026-12-09'),
('DRN-1008', 4, 4, 97, 'Musait',  98.2, '2026-09-30'),
('DRN-1009', 5, 4, 41, 'Musait', 178.6, '2026-12-11'),
('DRN-1010', 5, 5, 73, 'Musait', 120.3, '2026-12-12'),
('DRN-1011', 6, 5, 30, 'Musait', 267.1, '2026-12-14'),
('DRN-1012', 6, 6, 84, 'Musait',  88.4, '2026-12-15');

-- ------------------------------------------------------------
-- PILOT_YETKINLIK (M:N ara tablo örnek verisi - 17 kayıt)
-- ------------------------------------------------------------
INSERT INTO pilot_yetkinlik (pilot_id, model_id, yeterlilik_tarihi) VALUES
(1,  1, '2023-01-15'),
(1,  2, '2023-02-10'),
(2,  1, '2022-08-01'),
(2,  3, '2023-03-20'),
(3,  1, '2023-02-05'),
(3,  4, '2023-04-11'),
(4,  3, '2024-01-25'),
(4,  5, '2024-02-14'),
(5,  2, '2021-06-30'),
(5,  5, '2021-09-15'),
(6,  4, '2023-07-20'),
(6,  6, '2024-01-10'),
(7,  1, '2020-10-05'),
(7,  5, '2021-02-17'),
(7,  6, '2021-03-03'),
(8,  3, '2024-03-01'),
(8,  4, '2024-03-15'),
(9,  2, '2022-05-22'),
(9,  6, '2022-06-30'),
(10, 1, '2024-01-12'),
(10, 4, '2024-02-02'),
(10, 6, '2024-03-20');

-- ------------------------------------------------------------
-- MUSTERILER (10 kayıt)
-- ------------------------------------------------------------
INSERT INTO musteriler (ad, soyad, telefon, eposta, adres, kayit_tarihi) VALUES
('Ali',    'Vural',   '05351012301', 'ali.vural@example.com',    'Caferağa Mah. Moda Cad. No:8 D:3 Kadıköy/İstanbul',      '2025-01-15 10:30:00'),
('Fatma',  'Özkan',   '05351012302', 'fatma.ozkan@example.com',  'Aydınevler Mah. İnönü Cd. No:5 Maltepe/İstanbul',         '2025-02-03 14:12:00'),
('Mehmet', 'Doğan',   '05351012303', 'mehmet.dogan@example.com', 'Mimar Sinan Mah. İrfan Cad. No:17 Üsküdar/İstanbul',     '2025-03-21 09:45:00'),
('Elif',   'Yıldız',  '05351012304', 'elif.yildiz@example.com',  'Merkez Mah. Saray Cd. No:32 Ataşehir/İstanbul',           '2025-04-11 16:20:00'),
('Hakan',  'Polat',   '05351012305', 'hakan.polat@example.com',  'Levent Mah. Balcı Sk. No:9 Beşiktaş/İstanbul',            '2025-05-29 11:05:00'),
('Sibel',  'Erdoğan', '05351012306', 'sibel.erdogan@example.com','Ataköy 4. Kısım Mah. Bakırköy/İstanbul',                   '2025-06-17 13:38:00'),
('Kemal',  'Aslan',   '05351012307', 'kemal.aslan@example.com',  'Cevizli Mah. Tünel Sk. No:4 Maltepe/İstanbul',            '2025-08-08 08:55:00'),
('Gizem',  'Bulut',   '05351012308', 'gizem.bulut@example.com',  'Teşvikiye Mah. Vali Konağı Cd. No:56 Şişli/İstanbul',     '2025-09-30 17:42:00'),
('Serkan', 'Uysal',   '05351012309', 'serkan.uysal@example.com', 'Bomonti Mah. Silahşör Cd. No:23 Şişli/İstanbul',           '2025-10-25 10:18:00'),
('Nesrin', 'Kurt',    '05351012310', 'nesrin.kurt@example.com',  'Fikirtepe Mah. Eğitim Cd. No:71 Kadıköy/İstanbul',        '2026-01-12 12:27:00');

-- ------------------------------------------------------------
-- ROTALAR (10 kayıt)
-- ------------------------------------------------------------
INSERT INTO rotalar (rota_adi, kalkis_istasyon_id, varis_enlem, varis_boylam, mesafe_km, tahmini_sure_dk, risk_seviyesi) VALUES
('Kadıköy-Moda Hattı',          1, 40.979900, 29.026500,  2.30,  9, 'Dusuk'),
('Kadıköy-Fikirtepe Hattı',     1, 40.992700, 29.046800,  3.80, 13, 'Dusuk'),
('Beşiktaş-Levent Hattı',       2, 41.081900, 29.011500,  7.60, 18, 'Orta'),
('Beşiktaş-Üsküdar Boğaz Hattı',2, 41.026100, 29.015700,  4.50, 15, 'Orta'),
('Üsküdar-Kuzguncuk Hattı',     3, 41.033800, 29.021700,  2.10,  8, 'Dusuk'),
('Ataşehir-Kayışdağı Hattı',    4, 40.986200, 29.144500,  3.20, 11, 'Dusuk'),
('Bakırköy-Ataköy Hattı',       5, 40.985700, 28.856900,  2.60,  9, 'Dusuk'),
('Şişli-Mecidiyeköy Hattı',     6, 41.065400, 28.993300,  1.80,  7, 'Dusuk'),
('Şişli-Bomonti Hattı',         6, 41.056900, 28.976300,  2.40,  9, 'Dusuk'),
('Maltepe-Cevizli Hattı',       7, 40.947500, 29.116800,  3.10, 10, 'Orta');

-- ------------------------------------------------------------
-- BAKIM_KAYITLARI (10 kayıt)
-- Not: AFTER INSERT trigger dronları 'Bakimda' durumuna alır.
-- ------------------------------------------------------------
INSERT INTO bakim_kayitlari (dron_id, bakim_turu, bakim_tarihi, aciklama, maliyet, sonraki_bakim_tarihi) VALUES
(1,  'Periyodik',         '2026-11-15 10:00:00', '600 saatlik genel periyodik bakım ve kalibrasyon', 1250.00, '2027-05-15'),
(2,  'Ariza',             '2026-11-20 14:30:00', 'Rotasyonel motor arızası - motor değişimi yapıldı', 800.00,  NULL),
(3,  'Batarya_Degisimi',  '2026-12-01 09:00:00', 'Batarya paketi şişme nedeniyle yenilendi',          2400.00, NULL),
(5,  'Periyodik',         '2026-11-25 11:15:00', 'Periyodik kontrol, pervan seti yenilendi',           640.00, '2027-05-25'),
(6,  'Yazilim',           '2026-12-05 16:00:00', 'Uçuş denetleyicisi yazılım güncellemesi',            150.00, NULL),
(7,  'Ariza',             '2026-12-09 13:45:00', 'Sert iniş sonrası iniş takımı hasarı',               980.00, NULL),
(9,  'Periyodik',         '2026-12-11 10:20:00', 'Yarı yıllık periyodik bakım',                       1250.00, '2027-06-11'),
(10, 'Batarya_Degisimi',  '2026-12-12 09:40:00', 'Batarya hücresi değişimi',                          2400.00, NULL),
(11, 'Yazilim',           '2026-12-14 15:10:00', 'Firmware v2.3.1 güncellemesi',                       150.00, NULL),
(12, 'Periyodik',         '2026-12-15 09:00:00', 'Periyodik bakım ve pusula kalibrasyonu',            1100.00, '2027-06-15');

-- ------------------------------------------------------------
-- BAKIM_RAPORU (1:1 ilişki - 5 kayıt)
-- ------------------------------------------------------------
INSERT INTO bakim_raporu (bakim_id, teknisyen, rapor_metni, rapor_tarihi) VALUES
(1, 'Yusuf Terzi',   'Genel durum iyi; pervan dişli açıları yeniden kalibre edildi, 2 pervan yenilendi.', '2026-11-15 15:30:00'),
(3, 'Elif Şen',      'Eski batarya 342 şarj döngüsü görmüş; yeni paket takıldı, test uçuşu başarılı.',    '2026-12-01 13:05:00'),
(5, 'Yusuf Terzi',   'Yazılım güncellemesi sonrası HUD testleri geçti, senör fonksiyonları normal.',       '2026-12-05 18:20:00'),
(7, 'Kaan Bilgin',   'İniş takımı sol arka kol bükülmesi giderildi; yükleme testi yapıldı.',               '2026-12-10 11:45:00'),
(9, 'Elif Şen',      'Periyodik bakım kapsamında motor sargı dirençleri ölçüldü, tümü tolerans içinde.',   '2026-12-11 14:10:00');

-- ------------------------------------------------------------
-- PARÇALAR (8 kayıt)
-- Not: Stoklar, aşağıdaki bakım kayıtlarında kullanılan
-- parçalar düşüldükten sonraki (mevcut) miktarları gösterir.
-- ------------------------------------------------------------
INSERT INTO parcalar (parca_adi, stok_adedi, birim_fiyat) VALUES
('Pervan Seti (CW/CCW)',        72,  240.00),
('Akıllı Batarya 5880 mAh',     37, 2400.00),
('GPS Modülü',                  24,  850.00),
('Fırçasız Motor 3510',         58,  780.00),
('İniş Takımı Seti',            29,  450.00),
('Uçuş Denetleyicisi (FC)',     14, 1650.00),
('Kamera Gimbal',               12, 3200.00),
('Sinyal Kablosu Seti',         91,   60.00);

-- ------------------------------------------------------------
-- BAKIM_PARCALARI (M:N ara tablo - 12 kayıt)
-- Not: AFTER INSERT trigger parça stoklarını otomatik düşürür.
-- ------------------------------------------------------------
INSERT INTO bakim_parcalari (bakim_id, parca_id, kullanilan_adet) VALUES
(1,  1, 2),
(1,  8, 4),
(2,  4, 2),
(3,  2, 1),
(4,  1, 4),
(5,  6, 1),
(6,  5, 1),
(7,  1, 2),
(7,  8, 3),
(8,  2, 2),
(9,  8, 2),
(10, 3, 1);

-- ------------------------------------------------------------
-- DRONLARIN NİHAİ DEMO DURUMLARI
-- (bakım trigger'ı yükleme sırasında durumu 'Bakimda' yaptığı
--  için gerçek filo görüntüsü burada ayarlanır)
-- ------------------------------------------------------------
UPDATE dronlar SET batarya_yuzdesi = 92, durum = 'Musait',  son_bakim_tarihi = '2026-11-15' WHERE seri_no = 'DRN-1001';
UPDATE dronlar SET batarya_yuzdesi = 15, durum = 'Sarjda',  son_bakim_tarihi = '2026-11-20' WHERE seri_no = 'DRN-1002';
UPDATE dronlar SET batarya_yuzdesi = 78, durum = 'Musait',  son_bakim_tarihi = '2026-12-01' WHERE seri_no = 'DRN-1003';
UPDATE dronlar SET batarya_yuzdesi = 64, durum = 'Gorevde', son_bakim_tarihi = '2026-10-10' WHERE seri_no = 'DRN-1004';
UPDATE dronlar SET batarya_yuzdesi = 88, durum = 'Musait',  son_bakim_tarihi = '2026-11-25' WHERE seri_no = 'DRN-1005';
UPDATE dronlar SET batarya_yuzdesi = 12, durum = 'Bakimda', son_bakim_tarihi = '2026-12-05' WHERE seri_no = 'DRN-1006';
UPDATE dronlar SET batarya_yuzdesi = 55, durum = 'Musait',  son_bakim_tarihi = '2026-12-09' WHERE seri_no = 'DRN-1007';
UPDATE dronlar SET batarya_yuzdesi = 97, durum = 'Gorevde', son_bakim_tarihi = '2026-09-30' WHERE seri_no = 'DRN-1008';
UPDATE dronlar SET batarya_yuzdesi = 41, durum = 'Musait',  son_bakim_tarihi = '2026-12-11' WHERE seri_no = 'DRN-1009';
UPDATE dronlar SET batarya_yuzdesi = 73, durum = 'Musait',  son_bakim_tarihi = '2026-12-12' WHERE seri_no = 'DRN-1010';
UPDATE dronlar SET batarya_yuzdesi = 30, durum = 'Sarjda',  son_bakim_tarihi = '2026-12-14' WHERE seri_no = 'DRN-1011';
UPDATE dronlar SET batarya_yuzdesi = 84, durum = 'Musait',  son_bakim_tarihi = '2026-12-15' WHERE seri_no = 'DRN-1012';

-- ------------------------------------------------------------
-- TESLİMATLAR (14 kayıt - tüm durum türleri temsil edilir)
-- Ücret formülü: 20 TL taban + 5 TL/kg + 1.5 TL/km
-- ------------------------------------------------------------
INSERT INTO teslimatlar (takip_kodu, musteri_id, dron_id, pilot_id, rota_id, paket_agirligi_kg, paket_turu, teslimat_durumu, ucret, talep_zamani, teslim_zamani) VALUES
('DKF-000001', 1,  1, 1,  1, 2.40, 'Ilac',       'Teslim_Edildi', 35.45, '2026-11-02 09:15:00', '2026-11-02 09:47:00'),
('DKF-000002', 2,  3, 5,  3, 5.20, 'Elektronik', 'Teslim_Edildi', 57.40, '2026-11-04 14:20:00', '2026-11-04 15:05:00'),
('DKF-000003', 3,  5, 4,  5, 1.10, 'Yiyecek',    'Teslim_Edildi', 28.65, '2026-11-06 11:05:00', '2026-11-06 11:28:00'),
('DKF-000004', 4,  7, 6,  9, 0.80, 'Belge',      'Teslim_Edildi', 27.60, '2026-11-10 08:40:00', '2026-11-10 09:02:00'),
('DKF-000005', 5,  2, 3,  1, 3.30, 'Yiyecek',    'Basarisiz',     39.95, '2026-11-14 17:30:00', NULL),
('DKF-000006', 6,  NULL, NULL, 7, 1.50, 'Belge',   'Iptal',         31.40, '2026-11-18 12:00:00', NULL),
('DKF-000007', 7,  NULL, NULL, 10, 4.60, 'Yiyecek',  'Beklemede',     47.65, '2026-12-15 10:10:00', NULL),
('DKF-000008', 8,  NULL, NULL, 2, 0.60, 'Ilac',     'Beklemede',     28.70, '2026-12-17 09:30:00', NULL),
('DKF-000009', 9,  NULL, NULL, 6, 2.20, 'Diger',    'Beklemede',     35.80, '2026-12-18 16:45:00', NULL),
('DKF-000010', 10, 4, 5,  4, 6.80, 'Elektronik', 'Atandi',        60.75, '2026-12-19 09:15:00', NULL),
('DKF-000011', 1,  8, 8,  8, 0.50, 'Ilac',       'Yolda',         25.20, '2026-12-20 08:05:00', NULL),
('DKF-000012', 2,  9, 9,  6, 1.90, 'Yiyecek',    'Teslim_Edildi', 34.30, '2026-12-05 13:25:00', '2026-12-05 13:52:00'),
('DKF-000013', 3, 12, 10, 3, 4.10, 'Diger',      'Teslim_Edildi', 51.90, '2026-12-08 15:40:00', '2026-12-08 16:18:00'),
('DKF-000014', 4,  NULL, NULL, 10, 2.00, 'Belge',  'Iptal',         34.65, '2026-12-10 11:00:00', NULL);

-- ------------------------------------------------------------
-- GEÇMİŞ LOG KAYITLARI
-- (trigger'lar bu dosyadan sonra oluşturulduğu için, filo
--  kurulumundan bu yana oluşmuş olması gereken log ve arşiv
--  hareketleri gerçekçi zaman damgalarıyla burada verilir;
--  canlı kullanımda kayıtları trigger'lar üretir)
-- ------------------------------------------------------------
INSERT INTO dron_log (dron_id, islem, yeni_durum, log_zamani) VALUES
(1,  'INSERT', 'Musait',  '2026-10-05 09:12:00'),
(2,  'INSERT', 'Musait',  '2026-10-05 09:12:00'),
(3,  'INSERT', 'Musait',  '2026-10-05 09:13:00'),
(4,  'INSERT', 'Musait',  '2026-10-05 09:13:00'),
(5,  'INSERT', 'Musait',  '2026-10-05 09:14:00'),
(6,  'INSERT', 'Musait',  '2026-10-05 09:14:00'),
(7,  'INSERT', 'Musait',  '2026-10-05 09:15:00'),
(8,  'INSERT', 'Musait',  '2026-10-05 09:15:00'),
(9,  'INSERT', 'Musait',  '2026-10-05 09:16:00'),
(10, 'INSERT', 'Musait',  '2026-10-05 09:16:00'),
(11, 'INSERT', 'Musait',  '2026-10-05 09:17:00'),
(12, 'INSERT', 'Musait',  '2026-10-05 09:17:00');

INSERT INTO teslimat_log (teslimat_id, islem, eski_durum, yeni_durum, log_zamani) VALUES
(1,  'INSERT', NULL,         'Beklemede',     '2026-11-02 09:15:00'),
(1,  'UPDATE', 'Beklemede',  'Atandi',        '2026-11-02 09:31:00'),
(1,  'UPDATE', 'Atandi',     'Yolda',         '2026-11-02 09:33:00'),
(1,  'UPDATE', 'Yolda',      'Teslim_Edildi', '2026-11-02 09:47:00'),
(2,  'INSERT', NULL,         'Beklemede',     '2026-11-04 14:20:00'),
(2,  'UPDATE', 'Beklemede',  'Atandi',        '2026-11-04 14:36:00'),
(2,  'UPDATE', 'Atandi',     'Yolda',         '2026-11-04 14:40:00'),
(2,  'UPDATE', 'Yolda',      'Teslim_Edildi', '2026-11-04 15:05:00'),
(3,  'INSERT', NULL,         'Beklemede',     '2026-11-06 11:05:00'),
(3,  'UPDATE', 'Beklemede',  'Atandi',        '2026-11-06 11:12:00'),
(3,  'UPDATE', 'Atandi',     'Yolda',         '2026-11-06 11:15:00'),
(3,  'UPDATE', 'Yolda',      'Teslim_Edildi', '2026-11-06 11:28:00'),
(4,  'INSERT', NULL,         'Beklemede',     '2026-11-10 08:40:00'),
(4,  'UPDATE', 'Beklemede',  'Atandi',        '2026-11-10 08:49:00'),
(4,  'UPDATE', 'Atandi',     'Yolda',         '2026-11-10 08:52:00'),
(4,  'UPDATE', 'Yolda',      'Teslim_Edildi', '2026-11-10 09:02:00'),
(5,  'INSERT', NULL,         'Beklemede',     '2026-11-14 17:30:00'),
(5,  'UPDATE', 'Beklemede',  'Atandi',        '2026-11-14 17:41:00'),
(5,  'UPDATE', 'Atandi',     'Basarisiz',     '2026-11-14 18:02:00'),
(6,  'INSERT', NULL,         'Beklemede',     '2026-11-18 12:00:00'),
(6,  'UPDATE', 'Beklemede',  'Iptal',         '2026-11-18 15:20:00'),
(7,  'INSERT', NULL,         'Beklemede',     '2026-12-15 10:10:00'),
(8,  'INSERT', NULL,         'Beklemede',     '2026-12-17 09:30:00'),
(9,  'INSERT', NULL,         'Beklemede',     '2026-12-18 16:45:00'),
(10, 'INSERT', NULL,         'Beklemede',     '2026-12-19 09:15:00'),
(10, 'UPDATE', 'Beklemede',  'Atandi',        '2026-12-19 09:40:00'),
(11, 'INSERT', NULL,         'Beklemede',     '2026-12-20 08:05:00'),
(11, 'UPDATE', 'Beklemede',  'Atandi',        '2026-12-20 08:14:00'),
(11, 'UPDATE', 'Atandi',     'Yolda',         '2026-12-20 08:17:00'),
(12, 'INSERT', NULL,         'Beklemede',     '2026-12-05 13:25:00'),
(12, 'UPDATE', 'Beklemede',  'Atandi',        '2026-12-05 13:36:00'),
(12, 'UPDATE', 'Atandi',     'Yolda',         '2026-12-05 13:38:00'),
(12, 'UPDATE', 'Yolda',      'Teslim_Edildi', '2026-12-05 13:52:00'),
(13, 'INSERT', NULL,         'Beklemede',     '2026-12-08 15:40:00'),
(13, 'UPDATE', 'Beklemede',  'Atandi',        '2026-12-08 15:52:00'),
(13, 'UPDATE', 'Atandi',     'Yolda',         '2026-12-08 15:55:00'),
(13, 'UPDATE', 'Yolda',      'Teslim_Edildi', '2026-12-08 16:18:00'),
(14, 'INSERT', NULL,         'Beklemede',     '2026-12-10 11:00:00'),
(14, 'UPDATE', 'Beklemede',  'Iptal',         '2026-12-10 13:05:00');
