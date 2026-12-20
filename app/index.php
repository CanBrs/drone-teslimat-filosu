<?php
/**
 * MBP 203 - Drone Teslimat Filosu | Arayüz
 * Tüm veri tabanı işlemleri stored procedure'lar üzerinden
 * yapılır (CALL sp_...). Doğrudan SQL gönderilmez.
 */

declare(strict_types=1);
require __DIR__ . '/config.php';

session_start();
$mesaj = null;
$hata  = null;

/* ---------------- İŞLEMLER (POST) ---------------- */
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $islem = $_POST['islem'] ?? '';
    try {
        switch ($islem) {

            case 'teslimat_ekle':                       // sp_teslimat_ekle
                callProc('CALL sp_teslimat_ekle(?,?,?,?,@tk)', [
                    (int)$_POST['musteri_id'],
                    (int)$_POST['rota_id'],
                    (float)$_POST['agirlik'],
                    $_POST['paket_turu'],
                ]);
                $tk = db()->query('SELECT @tk AS tk')->fetch()['tk'] ?? '?';
                $mesaj = "Teslimat oluşturuldu. Takip kodu: $tk";
                break;

            case 'teslimat_atama':                      // sp_teslimat_atama
                callProc('CALL sp_teslimat_atama(?,?,?)', [
                    (int)$_POST['teslimat_id'],
                    (int)$_POST['dron_id'],
                    (int)$_POST['pilot_id'],
                ]);
                $mesaj = 'Teslimata dron ve pilot atandı.';
                break;

            case 'teslimat_tamamla':                    // sp_teslimat_tamamla
                callProc('CALL sp_teslimat_tamamla(?)', [(int)$_POST['teslimat_id']]);
                $mesaj = 'Teslimat tamamlandı olarak işaretlendi; dron bilgileri güncellendi.';
                break;

            case 'teslimat_iptal':                      // sp_teslimat_iptal
                callProc('CALL sp_teslimat_iptal(?)', [(int)$_POST['teslimat_id']]);
                $mesaj = 'Teslimat iptal edildi.';
                break;

            case 'sarj_et':                             // sp_sarj_et
                callProc('CALL sp_sarj_et(?)', [(int)$_POST['dron_id']]);
                $mesaj = 'Dron şarj edildi (%100, Musait).';
                break;

            case 'bakim_ac':                            // sp_bakim_kaydi_ekle
                $sonraki = trim($_POST['sonraki_tarih'] ?? '') ?: null;
                callProc('CALL sp_bakim_kaydi_ekle(?,?,?,?,?)', [
                    (int)$_POST['dron_id'],
                    $_POST['bakim_turu'],
                    $_POST['aciklama'],
                    (float)($_POST['maliyet'] ?: 0),
                    $sonraki,
                ]);
                $mesaj = 'Bakım kaydı açıldı; dron "Bakimda" durumuna alındı.';
                break;

            case 'bakim_tamamla':                       // sp_bakim_tamamla
                callProc('CALL sp_bakim_tamamla(?)', [(int)$_POST['bakim_id']]);
                $mesaj = 'Bakım tamamlandı; dron tekrar "Musait" durumuna alındı.';
                break;

            default:
                throw new RuntimeException('Bilinmeyen işlem.');
        }
    } catch (RuntimeException $e) {
        $hata = $e->getMessage();
    }
}

/* ---------------- EKRAN SEÇİMİ ---------------- */
$sayfa = $_GET['sayfa'] ?? 'panel';
$aramaSonucu = null;
if (isset($_GET['ara'])) {                                  // sp_teslimat_ara
    try {
        $aramaSonucu = fetchProc('CALL sp_teslimat_ara(?)', [trim($_GET['ara'])]);
    } catch (RuntimeException $e) {
        $hata = $e->getMessage();
    }
}

/* ---------------- VERİLER (tümü CALL / view) ---------------- */
try {
    $durumOzeti   = fetchProc('CALL sp_dron_durum_ozeti()');
    $bekleyenler  = fetchProc('CALL sp_bekleyen_teslimatlar()');
    $istasyonlar  = fetchView('SELECT * FROM vw_istasyon_ozet ORDER BY istasyon_adi');
    $dronlar      = fetchView('SELECT * FROM vw_dron_saglik ORDER BY dron_id');
    $aktifTeslim  = fetchView('SELECT * FROM vw_aktif_teslimatlar ORDER BY talep_zamani');
    $musaitDron   = fetchProc('CALL sp_musait_dronlari_listele()');
    $pilotlar     = fetchProc('CALL sp_pilotlari_listele()');
    $musteriler   = fetchProc('CALL sp_musterileri_listele()');
    $rotalar      = fetchProc('CALL sp_rotalari_listele()');
    $acikBakim    = fetchProc('CALL sp_acik_bakimlar()');
} catch (RuntimeException $e) {
    $hata = $e->getMessage();
    $durumOzeti = $bekleyenler = $istasyonlar = $dronlar = $aktifTeslim =
    $musaitDron = $pilotlar = $musteriler = $rotalar = $acikBakim = [];
}

/* ---------------- ETİKET HARİTALARI ---------------- */
$durumEtiket = [
    'Musait' => 'Musait', 'Gorevde' => 'Görevde', 'Sarjda' => 'Şarjda',
    'Bakimda' => 'Bakımda', 'Beklemede' => 'Beklemede', 'Atandi' => 'Atandı',
    'Yolda' => 'Yolda', 'Teslim_Edildi' => 'Teslim Edildi',
    'Iptal' => 'İptal', 'Basarisiz' => 'Başarısız',
];
$durumRenk = [
    'Musait' => '#2e7d32', 'Gorevde' => '#1565c0', 'Sarjda' => '#ef6c00',
    'Bakimda' => '#6a1b9a', 'Beklemede' => '#616161', 'Atandi' => '#0277bd',
    'Yolda' => '#00838f', 'Teslim_Edildi' => '#2e7d32', 'Iptal' => '#c62828',
    'Basarisiz' => '#c62828',
];

function etiket(array $map, ?string $k): string
{
    return $k !== null && isset($map[$k]) ? $map[$k] : (string)$k;
}

function badge(string $durum, array $etiket, array $renk): string
{
    $e = htmlspecialchars(etiket($etiket, $durum));
    $r = htmlspecialchars($renk[$durum] ?? '#616161');
    return "<span class=\"badge\" style=\"background:$r\">$e</span>";
}

function h($v): string { return htmlspecialchars((string)$v, ENT_QUOTES, 'UTF-8'); }
?>
<!DOCTYPE html>
<html lang="tr">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Drone Teslimat Filosu Yönetimi</title>
<link rel="stylesheet" href="style.css">
</head>
<body>
<header>
    <h1>🚁 Drone Teslimat Filosu Yönetim Sistemi</h1>
    <nav>
        <a href="?sayfa=panel"   class="<?= $sayfa === 'panel'   ? 'aktif' : '' ?>">Panel</a>
        <a href="?sayfa=dronlar" class="<?= $sayfa === 'dronlar' ? 'aktif' : '' ?>">Dronlar</a>
        <a href="?sayfa=teslimat" class="<?= $sayfa === 'teslimat' ? 'aktif' : '' ?>">Teslimatlar</a>
        <a href="?sayfa=bakim"   class="<?= $sayfa === 'bakim'   ? 'aktif' : '' ?>">Bakım</a>
        <a href="?sayfa=arama"   class="<?= $sayfa === 'arama'   ? 'aktif' : '' ?>">Takip / Ara</a>
    </nav>
</header>

<main>
<?php if ($mesaj): ?><div class="basari"><?= h($mesaj) ?></div><?php endif; ?>
<?php if ($hata):  ?><div class="hata"><?= h($hata) ?></div><?php endif; ?>

<?php if ($sayfa === 'panel'): ?>
    <!-- ================= PANEL ================= -->
    <section>
        <h2>Filo Durum Özeti <small>(CALL sp_dron_durum_ozeti)</small></h2>
        <table>
            <tr><th>Filo Durumu</th><th>Dron Sayısı</th><th>Ortalama Batarya (%)</th></tr>
            <?php foreach ($durumOzeti as $d): ?>
            <tr>
                <td><?= badge($d['filo_durumu'], $durumEtiket, $durumRenk) ?></td>
                <td><?= (int)$d['dron_sayisi'] ?></td>
                <td><?= h($d['ortalama_batarya']) ?></td>
            </tr>
            <?php endforeach; ?>
        </table>
    </section>

    <section>
        <h2>İstasyon Özeti <small>(vw_istasyon_ozet)</small></h2>
        <table>
            <tr><th>İstasyon</th><th>Şehir</th><th>Dron</th><th>Rota</th><th>Durum</th></tr>
            <?php foreach ($istasyonlar as $i): ?>
            <tr>
                <td><?= h($i['istasyon_adi']) ?></td>
                <td><?= h($i['sehir']) ?></td>
                <td><?= (int)$i['dron_sayisi'] ?></td>
                <td><?= (int)$i['rota_sayisi'] ?></td>
                <td><?= ((int)$i['aktif_mi']) ? 'Aktif' : 'Kapalı' ?></td>
            </tr>
            <?php endforeach; ?>
        </table>
    </section>

    <section>
        <h2>Bekleyen Teslimatlar <small>(CALL sp_bekleyen_teslimatlar)</small></h2>
        <?php if (!$bekleyenler): ?><p class="bos">Bekleyen teslimat yok.</p><?php else: ?>
        <table>
            <tr><th>Takip Kodu</th><th>Müşteri</th><th>Rota</th><th>Paket</th><th>Ücret (₺)</th><th>Talep Zamanı</th></tr>
            <?php foreach ($bekleyenler as $t): ?>
            <tr>
                <td><?= h($t['takip_kodu']) ?></td>
                <td><?= h($t['musteri']) ?></td>
                <td><?= h($t['rota_adi']) ?></td>
                <td><?= h(etiket($durumEtiket, $t['paket_turu'])) ?> / <?= h($t['paket_agirligi_kg']) ?> kg</td>
                <td><?= h($t['ucret']) ?></td>
                <td><?= h($t['talep_zamani']) ?></td>
            </tr>
            <?php endforeach; ?>
        </table>
        <?php endif; ?>
    </section>

<?php elseif ($sayfa === 'dronlar'): ?>
    <!-- ================= DRONLAR ================= -->
    <section>
        <h2>Filo Sağlık Paneli <small>(vw_dron_saglik)</small></h2>
        <table>
            <tr><th>Seri No</th><th>Model</th><th>İstasyon</th><th>Batarya</th><th>Durum</th>
                <th>Uçuş Saati</th><th>Son Bakım</th><th>Gün</th><th>Bakım Sayısı</th><th>İşlem</th></tr>
            <?php foreach ($dronlar as $d): ?>
            <tr>
                <td><?= h($d['seri_no']) ?></td>
                <td><?= h($d['model_adi']) ?></td>
                <td><?= h($d['istasyon_adi']) ?></td>
                <td>
                    <div class="batarya"><div class="dolgu" style="width:<?= (int)$d['batarya_yuzdesi'] ?>%"></div></div>
                    <?= (int)$d['batarya_yuzdesi'] ?>%
                </td>
                <td><?= badge($d['durum'], $durumEtiket, $durumRenk) ?></td>
                <td><?= h($d['toplam_ucus_saati']) ?></td>
                <td><?= h($d['son_bakim_tarihi'] ?? '-') ?></td>
                <td><?= $d['son_bakimdan_beri_gun'] !== null ? (int)$d['son_bakimdan_beri_gun'] : '-' ?></td>
                <td><?= (int)$d['bakim_sayisi'] ?></td>
                <td class="islemler">
                    <?php if ($d['durum'] !== 'Gorevde'): ?>
                    <form method="post"><input type="hidden" name="islem" value="sarj_et">
                        <input type="hidden" name="dron_id" value="<?= (int)$d['dron_id'] ?>">
                        <button class="kucuk yesil" onclick="return confirm('Şarj edilsin mi?')">Şarj Et</button>
                    </form>
                    <?php endif; ?>
                </td>
            </tr>
            <?php endforeach; ?>
        </table>
    </section>

<?php elseif ($sayfa === 'teslimat'): ?>
    <!-- ================= TESLİMATLAR ================= -->
    <section>
        <h2>Yeni Teslimat Oluştur <small>(CALL sp_teslimat_ekle)</small></h2>
        <form method="post" class="form">
            <input type="hidden" name="islem" value="teslimat_ekle">
            <label>Müşteri
                <select name="musteri_id" required>
                    <?php foreach ($musteriler as $m): ?>
                    <option value="<?= (int)$m['musteri_id'] ?>"><?= h($m['musteri']) ?></option>
                    <?php endforeach; ?>
                </select>
            </label>
            <label>Rota
                <select name="rota_id" required>
                    <?php foreach ($rotalar as $r): ?>
                    <option value="<?= (int)$r['rota_id'] ?>"><?= h($r['rota_adi']) ?> (<?= h($r['mesafe_km']) ?> km)</option>
                    <?php endforeach; ?>
                </select>
            </label>
            <label>Ağırlık (kg) <input type="number" name="agirlik" step="0.01" min="0.01" max="40" required></label>
            <label>Paket Türü
                <select name="paket_turu">
                    <option value="Ilac">İlaç</option>
                    <option value="Yiyecek">Yiyecek</option>
                    <option value="Elektronik">Elektronik</option>
                    <option value="Belge">Belge</option>
                    <option value="Diger" selected>Diğer</option>
                </select>
            </label>
            <button>Oluştur</button>
        </form>
    </section>

    <section>
        <h2>Aktif Teslimatlar <small>(vw_aktif_teslimatlar)</small></h2>
        <table>
            <tr><th>Takip</th><th>Müşteri</th><th>Rota</th><th>Paket</th><th>Durum</th>
                <th>Dron</th><th>Pilot</th><th>Ücret (₺)</th><th>İşlem</th></tr>
            <?php foreach ($aktifTeslim as $t): ?>
            <tr>
                <td><?= h($t['takip_kodu']) ?></td>
                <td><?= h($t['musteri']) ?></td>
                <td><?= h($t['rota_adi']) ?></td>
                <td><?= h(etiket($durumEtiket, $t['paket_turu'])) ?> / <?= h($t['paket_agirligi_kg']) ?> kg</td>
                <td><?= badge($t['teslimat_durumu'], $durumEtiket, $durumRenk) ?></td>
                <td><?= h($t['dron_serino'] ?? '-') ?></td>
                <td><?= h($t['pilot'] ?? '-') ?></td>
                <td><?= h($t['ucret']) ?></td>
                <td class="islemler">
                    <?php if ($t['teslimat_durumu'] === 'Beklemede'): ?>
                    <button class="kucuk mavi" onclick="atamaFormu(<?= (int)$t['teslimat_id'] ?>)">Ata</button>
                    <?php elseif (in_array($t['teslimat_durumu'], ['Atandi', 'Yolda'], true)): ?>
                    <form method="post" class="inline">
                        <input type="hidden" name="islem" value="teslimat_tamamla">
                        <input type="hidden" name="teslimat_id" value="<?= (int)$t['teslimat_id'] ?>">
                        <button class="kucuk yesil">Tamamla</button>
                    </form>
                    <?php endif; ?>
                    <?php if (!in_array($t['teslimat_durumu'], ['Teslim_Edildi', 'Iptal'], true)): ?>
                    <form method="post" class="inline">
                        <input type="hidden" name="islem" value="teslimat_iptal">
                        <input type="hidden" name="teslimat_id" value="<?= (int)$t['teslimat_id'] ?>">
                        <button class="kucuk kirmizi" onclick="return confirm('Teslimat iptal edilsin mi?')">İptal</button>
                    </form>
                    <?php endif; ?>
                </td>
            </tr>
            <?php endforeach; ?>
        </table>
    </section>

    <section id="atama-formu" class="gizli">
        <h2>Dron & Pilot Atama <small>(CALL sp_teslimat_atama)</small></h2>
        <p id="atama-bilgi" class="bilgi"></p>
        <form method="post" class="form">
            <input type="hidden" name="islem" value="teslimat_atama">
            <input type="hidden" name="teslimat_id" id="atama-teslimat-id">
            <label>Musait Dron (batarya ≥ %20)
                <select name="dron_id" required>
                    <?php foreach ($musaitDron as $d): ?>
                    <option value="<?= (int)$d['dron_id'] ?>">
                        <?= h($d['seri_no']) ?> | <?= h($d['model_adi']) ?> | Batarya %<?= (int)$d['batarya_yuzdesi'] ?> | Maks <?= h($d['maks_yuk_kg']) ?> kg
                    </option>
                    <?php endforeach; ?>
                </select>
            </label>
            <label>Pilot
                <select name="pilot_id" required>
                    <?php foreach ($pilotlar as $p): ?>
                    <option value="<?= (int)$p['pilot_id'] ?>"><?= h($p['pilot']) ?> (<?= h($p['yetkin_modeller']) ?>)</option>
                    <?php endforeach; ?>
                </select>
            </label>
            <button>Atamayı Yap</button>
        </form>
        <p class="not">Kurallar: bataryası %20'nin altındaki drona görev atanamaz; paket ağırlığı dron kapasitesini aşamaz; pilot o model için yetkin olmalıdır.</p>
    </section>

<?php elseif ($sayfa === 'bakim'): ?>
    <!-- ================= BAKIM ================= -->
    <section>
        <h2>Açık Bakımlar <small>(CALL sp_acik_bakimlar)</small></h2>
        <?php if (!$acikBakim): ?><p class="bos">Açık bakım yok.</p><?php else: ?>
        <table>
            <tr><th>Bakım ID</th><th>Dron</th><th>Model</th><th>Tür</th><th>Tarih</th><th>Açıklama</th><th>Maliyet (₺)</th><th>İşlem</th></tr>
            <?php foreach ($acikBakim as $b): ?>
            <tr>
                <td><?= (int)$b['bakim_id'] ?></td>
                <td><?= h($b['seri_no']) ?></td>
                <td><?= h($b['model_adi']) ?></td>
                <td><?= h($b['bakim_turu']) ?></td>
                <td><?= h($b['bakim_tarihi']) ?></td>
                <td><?= h($b['aciklama']) ?></td>
                <td><?= h($b['maliyet']) ?></td>
                <td class="islemler">
                    <form method="post" class="inline">
                        <input type="hidden" name="islem" value="bakim_tamamla">
                        <input type="hidden" name="bakim_id" value="<?= (int)$b['bakim_id'] ?>">
                        <button class="kucuk yesil">Bakımı Tamamla</button>
                    </form>
                </td>
            </tr>
            <?php endforeach; ?>
        </table>
        <?php endif; ?>
    </section>

    <section>
        <h2>Yeni Bakım Kaydı <small>(CALL sp_bakim_kaydi_ekle)</small></h2>
        <form method="post" class="form">
            <input type="hidden" name="islem" value="bakim_ac">
            <label>Dron
                <select name="dron_id" required>
                    <?php foreach ($dronlar as $d): if ($d['durum'] === 'Gorevde') continue; ?>
                    <option value="<?= (int)$d['dron_id'] ?>"><?= h($d['seri_no']) ?> (<?= h($d['model_adi']) ?>, <?= h(etiket($durumEtiket, $d['durum'])) ?>)</option>
                    <?php endforeach; ?>
                </select>
            </label>
            <label>Bakım Türü
                <select name="bakim_turu">
                    <option value="Periyodik">Periyodik</option>
                    <option value="Ariza">Arıza</option>
                    <option value="Batarya_Degisimi">Batarya Değişimi</option>
                    <option value="Yazilim">Yazılım</option>
                </select>
            </label>
            <label>Açıklama <input type="text" name="aciklama" maxlength="255" required></label>
            <label>Maliyet (₺) <input type="number" name="maliyet" step="0.01" min="0" value="0"></label>
            <label>Sonraki Bakım <input type="date" name="sonraki_tarih"></label>
            <button>Kaydı Aç</button>
        </form>
    </section>

<?php else: ?>
    <!-- ================= ARAMA ================= -->
    <section>
        <h2>Teslimat Takip <small>(CALL sp_teslimat_ara)</small></h2>
        <form method="get" class="form">
            <label>Takip Kodu
                <input type="text" name="ara" placeholder="örn. DKF-000001" value="<?= h($_GET['ara'] ?? '') ?>" required>
            </label>
            <button>Sorgula</button>
        </form>
        <?php if (isset($_GET['ara'])): ?>
            <?php if (!$aramaSonucu): ?><p class="bos">Bu kodla teslimat bulunamadı.</p><?php else: foreach ($aramaSonucu as $t): ?>
            <table>
                <tr><th>Takip Kodu</th><td><?= h($t['takip_kodu']) ?></td><th>Durum</th>
                    <td><?= badge($t['teslimat_durumu'], $durumEtiket, $durumRenk) ?></td></tr>
                <tr><th>Müşteri</th><td><?= h($t['musteri']) ?></td><th>Telefon</th><td><?= h($t['telefon']) ?></td></tr>
                <tr><th>Adres</th><td colspan="3"><?= h($t['adres']) ?></td></tr>
                <tr><th>Rota</th><td><?= h($t['rota_adi']) ?> (<?= h($t['mesafe_km']) ?> km)</td><th>Ücret</th><td><?= h($t['ucret']) ?> ₺</td></tr>
                <tr><th>Paket</th><td><?= h(etiket($durumEtiket, $t['paket_turu'])) ?> / <?= h($t['paket_agirligi_kg']) ?> kg</td><th>Dron</th>
                    <td><?= h($t['dron_serino'] ?? '-') ?> <?= $t['model_adi'] ? '(' . h($t['model_adi']) . ')' : '' ?></td></tr>
                <tr><th>Pilot</th><td><?= h($t['pilot'] ?? '-') ?></td><th>Zamanlar</th>
                    <td>Talep: <?= h($t['talep_zamani']) ?> | Teslim: <?= h($t['teslim_zamani'] ?? '-') ?></td></tr>
            </table>
            <?php endforeach; endif; ?>
        <?php endif; ?>
    </section>
<?php endif; ?>
</main>

<footer>
    MBP 203 Veri Tabanı Dönem Projesi · Drone Teslimat Filosu ·
    Arayüz veri tabanına yalnızca stored procedure (CALL) ve yetkili view'ler üzerinden erişir.
</footer>

<script>
function atamaFormu(teslimatId) {
    const f = document.getElementById('atama-formu');
    f.classList.remove('gizli');
    document.getElementById('atama-teslimat-id').value = teslimatId;
    document.getElementById('atama-bilgi').textContent = 'Teslimat #' + teslimatId + ' için dron ve pilot seçin.';
    f.scrollIntoView({ behavior: 'smooth' });
}
</script>
</body>
</html>
