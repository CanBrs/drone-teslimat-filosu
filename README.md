# 🚁 Drone Teslimat Filosu — MySQL Veri Tabanı Projesi

**Ders:** MBP 203 Veri Tabanı — Dönem Sonu Projesi
**Senaryo:** Drone Teslimat Filosu (Drone Delivery Fleet)

> **Not:** Bu README'deki tüm veri tabanı nesneleri `database/` klasöründeki
> SQL dosyalarından otomatik olarak kurulabilir. Uygulama (arayüz) veri
> tabanına **yalnızca stored procedure'ları `CALL` ile çağırarak** erişir.

---

## 1. Ekip Üyeleri ve Seçilen Senaryo

| # | Ad Soyad | Görev Dağılımı |
|---|----------|----------------|
| 1 | **Can Barış** | Şema tasarımı, stored procedure'lar, arayüz |
| 2 | **Berkay Vardar** | Trigger'lar, view/index tanımları, örnek veri |
| 3 | **İbrahim Murat Turabi** | ER diyagramı, normalizasyon, kullanıcı yetkileri, README |

> Grup, hocanın bilgi verdiği üzere 3 kişilik istisnai gruptur.

**Seçilen senaryo:** Drone teslimat filosu. Bir drone filosunun
istasyonlardan kalkarak müşteri paketlerini teslim etmesini, filo
sağlığını (batarya, bakım), pilot yetkinliklerini ve teslimat iş
kurallarını yöneten bir veri tabanı sistemi.

## 2. Senaryonun Kısa Tanımı

Sistem şu varlıkları yönetir:

- **İstasyonlar:** Drone'ların kalkış yaptığı üsler/hub'lar.
- **Drone modelleri & dronlar:** Filo envanteri; her dronun anlık
  batarya yüzdesi, durumu (Musait / Görevde / Şarjda / Bakımda),
  toplam uçuş saati ve son bakım tarihi takip edilir.
- **Pilotlar ve yetkinlikler:** Bir pilot yalnızca yetkin olduğu
  drone modellerini uçurabilir (M:N ilişki).
- **Müşteriler, rotalar ve teslimatlar:** Teslimat, takip koduyla
  izlenir; ücret otomatik hesaplanır (`20 + 5₺/kg + 1.5₺/km`).
- **Bakım kayıtları, teknik raporlar (1:1) ve yedek parçalar (M:N):**
  Bakımda kullanılan parçalar stoktan otomatik düşer.

**Temel iş kuralları (trigger + prosedürlerle uygulanır):**
1. 🔋 Bataryası **%20'nin altındaki drona görev atanamaz**.
2. Pilot, görevlendirilecek drone modeli için yetkin olmalıdır.
3. Paket ağırlığı drone'un maksimum yükünü aşamaz.
4. Görevdeki drona bakım kaydı açılamaz / şarj edilemez.
5. Bakım kaydı açılan drone otomatik "Bakimda" durumuna alınır.
6. Bakımda kullanılan parçalar stoktan otomatik düşülür.
7. Silinen teslimat ve drone kayıtları arşiv tablolarına taşınır.
8. Teslimat durumu her değiştiğinde log tablosuna yazılır.

## 3. ER Diyagramı

Diyagram `app.diagrams.net (draw.io)` uyumlu `.drawio` formatında
yapay zekâ desteğiyle hazırlanmış, ekip tarafından draw.io'da
açılıp incelenmiştir. Kaynak dosya `docs/er-diyagrami.drawio`,
görsel kopya `docs/er-diyagrami.png`.

![ER Diyagramı](docs/er-diyagrami.png)

**İlişki türleri:**

| İlişki | Tür | Not |
|--------|-----|-----|
| drone_modelleri → dronlar | 1:N | RESTRICT / CASCADE |
| istasyonlar → dronlar | 1:N | RESTRICT / CASCADE |
| istasyonlar → rotalar | 1:N | RESTRICT / CASCADE |
| musteriler → teslimatlar | 1:N | RESTRICT / CASCADE |
| rotalar → teslimatlar | 1:N | RESTRICT / CASCADE |
| dronlar → teslimatlar | 1:N (0:N) | **SET NULL** / CASCADE |
| pilotlar → teslimatlar | 1:N (0:N) | **SET NULL** / CASCADE |
| dronlar → bakım_kayıtları | 1:N | CASCADE / CASCADE |
| pilotlar ↔ drone_modelleri | **M:N** | `pilot_yetkinlik` ara tablosu |
| bakım_kayıtları ↔ parçalar | **M:N** | `bakim_parcalari` ara tablosu |
| bakım_kayıtları → bakım_raporu | **1:1** | `bakim_id` UNIQUE FK |

Toplam **16 tablo** (12 ana varlık + 4 log/arşiv), en az bir **1:1**,
çok sayıda **1:N** ve iki adet **M:N (ara tablolu)** ilişki bulunur.

## 4. Normalizasyon Açıklaması (örnek: `teslimatlar`)

**Başlangıç (normalize edilmemiş) tek tablo:**

| takip_kodu | musteri_adi | musteri_tel | musteri_eposta | dron_serino | dron_modeli | pilot_adi | pilot_tcleri | rota_adi | mesafe | paket_turu_1 | paket_turu_2 | ucret |
|-----------|-------------|-------------|----------------|-------------|-------------|-----------|--------------|----------|--------|--------------|--------------|-------|
| DKF-000001 | Ali Vural | 0535... | ali@... | DRN-1001 | DJI Matrice 350 | Emre Yılmaz | (model1, model2) | Kadıköy-Moda | 2.3 | İlaç | Belge | 35.45 |

**1NF — Atomik değerler:** Tekrarlayan paket türü kolonları
(`paket_turu_1`, `paket_turu_2`) kaldırıldı; her kolon tek atomik
değer tutar, her satır tek paket/teslimat içerir.

**2NF — Tam fonksiyonel bağımlılık:** Bileşik/tekrarlı anahtar
adaylarında (takip_kodu + paket_turu gibi) sadece anahtarın bir
bölümüne bağımlı kolonlar ayrıldı. Müşteri bilgileri (ad, telefon,
eposta) `musteri_id`'ye, drone bilgileri `dron_id`'ye, pilot
bilgileri `pilot_id`'ye, rota bilgileri `rota_id`'ye bağımlıdır —
bunlar ayrı tablolara taşındı (`musteriler`, `dronlar`, `pilotlar`,
`rotalar`).

**3NF — Geçişli bağımlılıkların giderilmesi:** `dron_modeli`,
`drone_maks_yuk` gibi kolonlar `dron_id` üzerinden değil
`model_id` üzerinden değiştiği için `drone_modelleri` tablosuna
ayrıldı. Pilot yetkinlikleri pilot ile model arasındaki **M:N**
ilişki olduğu için `pilot_yetkinlik` ara tablosuna taşındı.
Bakım–parça ilişkisi de aynı gerekçeyle `bakim_parcalari` ara
tablosuna alındı. `ucret`, `talep_zamani` gibi yalnızca
`teslimat_id`'ye bağımlı kolonlar `teslimatlar`'da kaldı.

Sonuç: Her tabloda tüm bağımlılıklar "anahtar, tüm anahtar, yalnızca
anahtar" (3NF) biçimindedir.

## 5. Stored Procedure Listesi (21 adet)

**Parametresiz (10):**

| Prosedür | Açıklama |
|----------|----------|
| `sp_dron_durum_ozeti()` | Filoyu durumlarına göre sayar, ortalama batarya verir (**GROUP BY**). |
| `sp_musait_dronlari_listele()` | Görev ataması yapılabilen (Musait, batarya ≥ %20) dronları listeler (**INNER JOIN**). |
| `sp_bekleyen_teslimatlar()` | Dron ataması yapılmamış teslimatları listeler (**LEFT JOIN**). |
| `sp_istasyon_performansi()` | İstasyon bazında teslimat sayısı ve gelir özeti (**GROUP BY + HAVING**). |
| `sp_pilot_performansi()` | Pilot görev/başarı/gelir istatistiği; görevsiz pilotları da gösterir (**LEFT JOIN + GROUP BY + HAVING**). |
| `sp_ortalama_alti_batarya()` | Bataryası filo ortalamasının altında olan dronlar (**subquery: AVG**). |
| `sp_musterileri_listele()` | Müşterileri teslimat sayılarıyla listeler (**subquery: COUNT**). |
| `sp_rotalari_listele()` | Rotaları kalkış istasyonu bilgisiyle listeler (INNER JOIN). |
| `sp_pilotlari_listele()` | Aktif pilotları yetkin oldukları modellerle listeler (LEFT JOIN + GROUP_CONCAT). |
| `sp_acik_bakimlar()` | Devam eden bakımları listeler (INNER JOIN). |

**Parametreli (11):**

| Prosedür | Parametreler | Açıklama |
|----------|--------------|----------|
| `sp_teslimat_ara` | `IN takip_kodu` | Takip koduyla tek teslimatın tam raporu. |
| `sp_musteri_gecmisi` | `IN musteri_id` | Müşterinin tüm teslimat geçmişi. |
| `sp_aylik_gelir` | `IN yil, ay` | Ayın tamamlanan teslimat geliri (**SUM**) + tür bazlı kırılım (**GROUP BY**). |
| `sp_teslimat_ekle` | `IN musteri_id, rota_id, agirlik, paket_turu; OUT takip_kodu` | Yeni teslimat (**INSERT**), ücret hesabı ve takip kodu üretimi (**TRANSACTION**). |
| `sp_teslimat_atama` | `IN teslimat_id, dron_id, pilot_id` | Görev ataması (**UPDATE + TRANSACTION**): batarya ≥ %20, kapasite, pilot yetkinliği (EXISTS **subquery**) kontrollü; kilitli satır (`FOR UPDATE`) ile. |
| `sp_teslimat_tamamla` | `IN teslimat_id` | Teslimatı tamamlar (**UPDATE + TRANSACTION**); bataryayı rota mesafesine göre düşürür, uçuş saati ekler, drone'u serbest bırakır. |
| `sp_teslimat_iptal` | `IN teslimat_id` | Teslimatı iptal eder; bağlı drone'u serbest bırakır (**TRANSACTION**). |
| `sp_teslimat_sil` | `IN teslimat_id` | Yalnızca İptal/Başarısız kayıtları siler (**DELETE**); arşiv trigger'ı devreye girer. |
| `sp_bakim_kaydi_ekle` | `IN dron_id, bakim_turu, aciklama, maliyet, sonraki_tarih` | Bakım kaydı açar (**INSERT**); görevdeki drona açılamaz. |
| `sp_bakim_tamamla` | `IN bakim_id` | Bakımı kapatır, drone'u Musait yapar (**UPDATE + TRANSACTION**). |
| `sp_sarj_et` | `IN dron_id` | Dronu %100 şarj edip Musait yapar (**UPDATE**). |

`sp_teslimat_atama`, `sp_teslimat_tamamla`, `sp_teslimat_iptal`,
`sp_bakim_tamamla` ve `sp_teslimat_ekle` içinde
`START TRANSACTION / COMMIT / ROLLBACK` (hata durumunda
`EXIT HANDLER` ile geri alma) kullanılır.

## 6. Trigger Listesi (8 adet)

| Trigger | Olay | Açıklama |
|---------|------|----------|
| `tr_dron_gorev_batarya` | BEFORE UPDATE (dronlar) | **Bataryası %20'nin altındaki drona görev atanamaz** — `Gorevde` durumuna geçiş engellenir (SIGNAL). |
| `tr_dron_ekleme_log` | AFTER INSERT (dronlar) | Flodaki her yeni drone log tablosuna yazılır. |
| `tr_teslimat_ekleme_log` | AFTER INSERT (teslimatlar) | Yeni teslimat log tablosuna yazılır. |
| `tr_teslimat_durum_log` | AFTER UPDATE (teslimatlar) | Durum değişikliği eski→yeni olarak loglanır. |
| `tr_teslimat_arsivle` | BEFORE DELETE (teslimatlar) | Silinen teslimat arşiv tablosuna kopyalanır. |
| `tr_dron_arsivle` | BEFORE DELETE (dronlar) | Silinen drone model adıyla arşive alınır. |
| `tr_bakim_durum_guncelle` | AFTER INSERT (bakim_kayitlari) | Bakım açılan drone otomatik "Bakimda" durumuna alınır. |
| `tr_stok_azalt` | AFTER INSERT (bakim_parcalari) | Bakımda kullanılan parçaların stoğu otomatik düşülür. |

Kapsam: **BEFORE** (3) + **AFTER** (5); **INSERT** (4), **UPDATE** (2),
**DELETE** (2) olayları ve iş kuralları (doğrulama, log, arşiv,
stok güncelleme, otomatik durum) yönergedeki tüm çeşitlilik
isteklerini karşılar.

## 7. View ve Index Açıklamaları

**View'lar (3):**
- `vw_aktif_teslimatlar` — Beklemede/Atandı/Yolda teslimatların
  müşteri, rota, drone, pilot bilgisiyle hazır görüntüsü
  (4 JOIN'li; arayüzün teslimat paneli buradan okur).
- `vw_dron_saglik` — Filo sağlık paneli: batarya, durum, son
  bakımdan beri geçen gün ve drone başına toplam bakım sayısı
  (alt sorgulu).
- `vw_istasyon_ozet` — İstasyon başına drone ve rota sayıları
  (alt sorgulu).

**Index'ler (4):**
| Index | Tablo(Sütun) | Gerekçe |
|-------|--------------|---------|
| `idx_teslimat_durum` | teslimatlar(teslimat_durumu) | Arayüz/raporlar en sık durum filtresiyle arama yapar. |
| `idx_dron_durum_batarya` | dronlar(durum, batarya_yuzdesi) | Görev atama sorgusunun "Musait + batarya ≥ 20" araması bu iki sütunu birlikte kullanır; bileşik index en iyi sonucu verir. |
| `idx_teslimat_musteri` | teslimatlar(musteri_id) | Müşteri geçmişi sorgusu ve JOIN performansı. |
| `idx_teslimat_talep` | teslimatlar(talep_zamani) | Aylık gelir raporu ve tarih aralığı/sıralama sorguları. |

## 8. Kurulum Adımları (MAMP)

1. **MAMP**'ı kurun ve MySQL'i başlatın (varsayılan: port `8889`,
   kullanıcı `root`, şifre `root`).
2. `database/` klasöründeki dosyaları **numara sırasıyla** çalıştırın
   (phpMyAdmin → Import ya da terminal):
   ```bash
   /Applications/MAMP/Library/bin/mysql80/bin/mysql -h 127.0.0.1 -P 8889 -u root -proot < database/01_schema.sql
   # ... sırasıyla 02, 03, 04, 05, 06
   ```
   Alternatif (tek adım): `06_users.sql` yerine `backup.sql` import
   edin — tam yedek şema + veri + prosedür + trigger'ları tek dosyada
   kurar (`CREATE USER` hariç).
3. **Arayüzü çalıştırın:**
   ```bash
   cd app
   php -S 127.0.0.1:8098
   ```
   Tarayıcıdan `http://127.0.0.1:8098` açın. (MAMP kullanıyorsanız
   `app/` klasörünü `htdocs` altına kopyalayıp Apache üzerinden de
   çalıştırabilirsiniz.)
4. Uygulama, `06_users.sql` ile tanımlanan **`drone_app`** kullanıcısı
   ile bağlanır: bu kullanıcı yalnızca **EXECUTE** (prosedür çağırma)
   ve üç view'den **SELECT** yetkisine sahiptir; tablolara doğrudan
   erişemez.
5. **Denemek için:** Teslimatlar sekmesinde yeni teslimat açın,
   "Ata" ile düşük bataryalı drone seçmeyi deneyin — iş kuralı
   reddi göreceksiniz. 🔋

## 9. Arayüz Ekran Görüntüleri

Ekran görüntüleri `docs/ekran-goruntuleri/` klasöründedir:

- `panel.png` — Filo durum özeti, istasyon özeti, bekleyen teslimatlar
- `dronlar.png` — Filo sağlık paneli (batarya, bakım bilgileri)
- `teslimatlar.png` — Teslimat oluşturma ve atama ekranı
- `bakim.png` — Bakım kaydı açma/tamamlama ekranı
- `takip.png` — Takip kodu ile teslimat sorgulama
- `hata-batarya.png` — %20 altı batarya kuralının arayüzdeki reddi

## 10. Kullanılan Yapay Zekâ Araçları

- **opencode (GLM modeli):** SQL şema/prosedür/trigger taslaklarının
  hazırlanması, örnek verilerin üretilmesi, PHP arayüzün geliştirilmesi
  ve tüm SQL dosyalarının MAMP MySQL üzerinde otomatik test
  edilmesinde kullanılmıştır. Tüm kod ekip tarafından satır satır
  gözden geçirilmiş, test edilmiş ve iş kuralları ekiple birlikte
  tasarlanmıştır.
- **ER diyagramı:** Yönergede yapay zekâ ile diyagram üretilmesi
  yönündeki kısıtlama hocanın bildirmesiyle kaldırılmıştır. Bu
  nedenle diyagram da yapay zekâ desteğiyle `.drawio` formatında
  üretilmiş, ekip tarafından draw.io üzerinde incelenip doğrulanmıştır.

## Ek: Klasör Yapısı

```
drone-teslimat-filosu/
├── README.md
├── docs/
│   ├── er-diyagrami.drawio
│   ├── er-diyagrami.png
│   └── ekran-goruntuleri/
├── database/
│   ├── 01_schema.sql          (16 tablo, PK/FK/CHECK, ON DELETE/UPDATE kuralları)
│   ├── 02_data.sql            (anlamlı örnek veri, ana tablolarda ≥10 kayıt)
│   ├── 03_procedures.sql      (21 stored procedure)
│   ├── 04_triggers.sql        (8 trigger)
│   ├── 05_views_indexes.sql   (3 view, 4 index)
│   ├── 06_users.sql           (drone_app kullanıcısı + GRANT)
│   └── backup.sql             (tam yedek: şema+veri+rutin+trigger)
└── app/
    ├── config.php             (bağlantı: drone_app kullanıcısı)
    ├── index.php              (arayüz — yalnızca CALL + view okuma)
    └── style.css
```

## Ek: ON DELETE / ON UPDATE Kuralları Kullanım Özeti

| Kural | Nerede |
|-------|--------|
| **RESTRICT** | dronlar→model, dronlar→istasyon, rotalar→istasyon, teslimatlar→müşteri, teslimatlar→rota, bakim_parcalari→parça |
| **CASCADE** | pilot_yetkinlik (her iki FK), bakım_kayıtları→dron, bakim_raporu→bakım, bakim_parcalari→bakım |
| **SET NULL** | teslimatlar.dron_id, teslimatlar.pilot_id (drone/pilot silinirse teslimat kaybolmaz, atama boşa düşer) |

Tüm yabancı anahtarlarda `ON UPDATE CASCADE` uygulanmıştır — en az
iki farklı kural (aslında üçü) yönergeyi karşılar.
