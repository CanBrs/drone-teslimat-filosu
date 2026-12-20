-- MySQL dump 10.13  Distrib 8.0.44, for macos12.7 (arm64)
--
-- Host: 127.0.0.1    Database: drone_teslimat
-- ------------------------------------------------------
-- Server version	8.0.44

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `drone_teslimat`
--

/*!40000 DROP DATABASE IF EXISTS `drone_teslimat`*/;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `drone_teslimat` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `drone_teslimat`;

--
-- Table structure for table `bakim_kayitlari`
--

DROP TABLE IF EXISTS `bakim_kayitlari`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bakim_kayitlari` (
  `bakim_id` int unsigned NOT NULL AUTO_INCREMENT,
  `dron_id` int unsigned NOT NULL,
  `bakim_turu` enum('Periyodik','Ariza','Batarya_Degisimi','Yazilim') COLLATE utf8mb4_unicode_ci NOT NULL,
  `bakim_tarihi` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `aciklama` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `maliyet` decimal(8,2) NOT NULL DEFAULT '0.00',
  `sonraki_bakim_tarihi` date DEFAULT NULL,
  PRIMARY KEY (`bakim_id`),
  KEY `fk_bakim_dron` (`dron_id`),
  CONSTRAINT `fk_bakim_dron` FOREIGN KEY (`dron_id`) REFERENCES `dronlar` (`dron_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_bakim_maliyet` CHECK ((`maliyet` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bakim_kayitlari`
--

LOCK TABLES `bakim_kayitlari` WRITE;
/*!40000 ALTER TABLE `bakim_kayitlari` DISABLE KEYS */;
INSERT INTO `bakim_kayitlari` VALUES (1,1,'Periyodik','2026-11-15 10:00:00','600 saatlik genel periyodik bakım ve kalibrasyon',1250.00,'2027-05-15'),(2,2,'Ariza','2026-11-20 14:30:00','Rotasyonel motor arızası - motor değişimi yapıldı',800.00,NULL),(3,3,'Batarya_Degisimi','2026-12-01 09:00:00','Batarya paketi şişme nedeniyle yenilendi',2400.00,NULL),(4,5,'Periyodik','2026-11-25 11:15:00','Periyodik kontrol, pervan seti yenilendi',640.00,'2027-05-25'),(5,6,'Yazilim','2026-12-05 16:00:00','Uçuş denetleyicisi yazılım güncellemesi',150.00,NULL),(6,7,'Ariza','2026-12-09 13:45:00','Sert iniş sonrası iniş takımı hasarı',980.00,NULL),(7,9,'Periyodik','2026-12-11 10:20:00','Yarı yıllık periyodik bakım',1250.00,'2027-06-11'),(8,10,'Batarya_Degisimi','2026-12-12 09:40:00','Batarya hücresi değişimi',2400.00,NULL),(9,11,'Yazilim','2026-12-14 15:10:00','Firmware v2.3.1 güncellemesi',150.00,NULL),(10,12,'Periyodik','2026-12-15 09:00:00','Periyodik bakım ve pusula kalibrasyonu',1100.00,'2027-06-15');
/*!40000 ALTER TABLE `bakim_kayitlari` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_bakim_durum_guncelle` AFTER INSERT ON `bakim_kayitlari` FOR EACH ROW BEGIN
    UPDATE dronlar
       SET durum = 'Bakimda'
     WHERE dron_id = NEW.dron_id
       AND durum <> 'Gorevde';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `bakim_parcalari`
--

DROP TABLE IF EXISTS `bakim_parcalari`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bakim_parcalari` (
  `bakim_id` int unsigned NOT NULL,
  `parca_id` int unsigned NOT NULL,
  `kullanilan_adet` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`bakim_id`,`parca_id`),
  KEY `fk_bakimparca_parca` (`parca_id`),
  CONSTRAINT `fk_bakimparca_bakim` FOREIGN KEY (`bakim_id`) REFERENCES `bakim_kayitlari` (`bakim_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_bakimparca_parca` FOREIGN KEY (`parca_id`) REFERENCES `parcalar` (`parca_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_bakim_parca_adet` CHECK ((`kullanilan_adet` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bakim_parcalari`
--

LOCK TABLES `bakim_parcalari` WRITE;
/*!40000 ALTER TABLE `bakim_parcalari` DISABLE KEYS */;
INSERT INTO `bakim_parcalari` VALUES (1,1,2),(1,8,4),(2,4,2),(3,2,1),(4,1,4),(5,6,1),(6,5,1),(7,1,2),(7,8,3),(8,2,2),(9,8,2),(10,3,1);
/*!40000 ALTER TABLE `bakim_parcalari` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_stok_azalt` AFTER INSERT ON `bakim_parcalari` FOR EACH ROW BEGIN
    UPDATE parcalar
       SET stok_adedi = stok_adedi - NEW.kullanilan_adet
     WHERE parca_id = NEW.parca_id;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `bakim_raporu`
--

DROP TABLE IF EXISTS `bakim_raporu`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bakim_raporu` (
  `rapor_id` int unsigned NOT NULL AUTO_INCREMENT,
  `bakim_id` int unsigned NOT NULL,
  `teknisyen` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `rapor_metni` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `rapor_tarihi` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`rapor_id`),
  UNIQUE KEY `uq_rapor_bakim` (`bakim_id`),
  CONSTRAINT `fk_rapor_bakim` FOREIGN KEY (`bakim_id`) REFERENCES `bakim_kayitlari` (`bakim_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bakim_raporu`
--

LOCK TABLES `bakim_raporu` WRITE;
/*!40000 ALTER TABLE `bakim_raporu` DISABLE KEYS */;
INSERT INTO `bakim_raporu` VALUES (1,1,'Yusuf Terzi','Genel durum iyi; pervan dişli açıları yeniden kalibre edildi, 2 pervan yenilendi.','2026-11-15 15:30:00'),(2,3,'Elif Şen','Eski batarya 342 şarj döngüsü görmüş; yeni paket takıldı, test uçuşu başarılı.','2026-12-01 13:05:00'),(3,5,'Yusuf Terzi','Yazılım güncellemesi sonrası HUD testleri geçti, senör fonksiyonları normal.','2026-12-05 18:20:00'),(4,7,'Kaan Bilgin','İniş takımı sol arka kol bükülmesi giderildi; yükleme testi yapıldı.','2026-12-10 11:45:00'),(5,9,'Elif Şen','Periyodik bakım kapsamında motor sargı dirençleri ölçüldü, tümü tolerans içinde.','2026-12-11 14:10:00');
/*!40000 ALTER TABLE `bakim_raporu` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dron_arsiv`
--

DROP TABLE IF EXISTS `dron_arsiv`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dron_arsiv` (
  `arsiv_id` int unsigned NOT NULL AUTO_INCREMENT,
  `dron_id` int unsigned NOT NULL,
  `seri_no` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_adi` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `toplam_ucus_saati` decimal(7,1) NOT NULL DEFAULT '0.0',
  `silme_zamani` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`arsiv_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dron_arsiv`
--

LOCK TABLES `dron_arsiv` WRITE;
/*!40000 ALTER TABLE `dron_arsiv` DISABLE KEYS */;
/*!40000 ALTER TABLE `dron_arsiv` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dron_log`
--

DROP TABLE IF EXISTS `dron_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dron_log` (
  `log_id` int unsigned NOT NULL AUTO_INCREMENT,
  `dron_id` int unsigned NOT NULL,
  `islem` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `yeni_durum` varchar(10) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `log_zamani` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`log_id`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dron_log`
--

LOCK TABLES `dron_log` WRITE;
/*!40000 ALTER TABLE `dron_log` DISABLE KEYS */;
INSERT INTO `dron_log` VALUES (1,1,'INSERT','Musait','2026-10-05 09:12:00'),(2,2,'INSERT','Musait','2026-10-05 09:12:00'),(3,3,'INSERT','Musait','2026-10-05 09:13:00'),(4,4,'INSERT','Musait','2026-10-05 09:13:00'),(5,5,'INSERT','Musait','2026-10-05 09:14:00'),(6,6,'INSERT','Musait','2026-10-05 09:14:00'),(7,7,'INSERT','Musait','2026-10-05 09:15:00'),(8,8,'INSERT','Musait','2026-10-05 09:15:00'),(9,9,'INSERT','Musait','2026-10-05 09:16:00'),(10,10,'INSERT','Musait','2026-10-05 09:16:00'),(11,11,'INSERT','Musait','2026-10-05 09:17:00'),(12,12,'INSERT','Musait','2026-10-05 09:17:00');
/*!40000 ALTER TABLE `dron_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `drone_modelleri`
--

DROP TABLE IF EXISTS `drone_modelleri`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `drone_modelleri` (
  `model_id` int unsigned NOT NULL AUTO_INCREMENT,
  `model_adi` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `uretici` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `maks_yuk_kg` decimal(5,2) NOT NULL,
  `maks_menzil_km` decimal(6,2) NOT NULL,
  `maks_hiz_kmh` decimal(5,2) NOT NULL,
  `batarya_kapasitesi_mah` int unsigned NOT NULL,
  PRIMARY KEY (`model_id`),
  UNIQUE KEY `uq_model_adi` (`model_adi`),
  CONSTRAINT `chk_model_menzil` CHECK ((`maks_menzil_km` > 0)),
  CONSTRAINT `chk_model_yuk` CHECK ((`maks_yuk_kg` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `drone_modelleri`
--

LOCK TABLES `drone_modelleri` WRITE;
/*!40000 ALTER TABLE `drone_modelleri` DISABLE KEYS */;
INSERT INTO `drone_modelleri` VALUES (1,'DJI Matrice 350 RTK','DJI',9.00,15.00,83.00,5880),(2,'DJI FlyCart 30','DJI',40.00,16.00,72.00,30000),(3,'HoverHaul HH-10','HoverHaul Teknoloji',10.00,18.00,65.00,12000),(4,'SkyPort SP-500','SkyPort Havacılık',5.00,12.00,90.00,8000),(5,'AeroDrift AD-200','AeroDrift',2.50,8.00,100.00,6000),(6,'QuadAir Quattro X2','QuadAir',6.00,14.00,78.00,10000);
/*!40000 ALTER TABLE `drone_modelleri` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dronlar`
--

DROP TABLE IF EXISTS `dronlar`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dronlar` (
  `dron_id` int unsigned NOT NULL AUTO_INCREMENT,
  `seri_no` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `model_id` int unsigned NOT NULL,
  `istasyon_id` int unsigned NOT NULL,
  `batarya_yuzdesi` tinyint unsigned NOT NULL DEFAULT '100',
  `durum` enum('Musait','Gorevde','Sarjda','Bakimda') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Musait',
  `toplam_ucus_saati` decimal(7,1) NOT NULL DEFAULT '0.0',
  `son_bakim_tarihi` date DEFAULT NULL,
  PRIMARY KEY (`dron_id`),
  UNIQUE KEY `uq_dron_serino` (`seri_no`),
  KEY `fk_dron_model` (`model_id`),
  KEY `fk_dron_istasyon` (`istasyon_id`),
  KEY `idx_dron_durum_batarya` (`durum`,`batarya_yuzdesi`),
  CONSTRAINT `fk_dron_istasyon` FOREIGN KEY (`istasyon_id`) REFERENCES `istasyonlar` (`istasyon_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_dron_model` FOREIGN KEY (`model_id`) REFERENCES `drone_modelleri` (`model_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_dron_batarya` CHECK ((`batarya_yuzdesi` between 0 and 100))
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dronlar`
--

LOCK TABLES `dronlar` WRITE;
/*!40000 ALTER TABLE `dronlar` DISABLE KEYS */;
INSERT INTO `dronlar` VALUES (1,'DRN-1001',1,1,92,'Musait',412.5,'2026-11-15'),(2,'DRN-1002',1,1,15,'Sarjda',388.0,'2026-11-20'),(3,'DRN-1003',2,1,78,'Musait',205.3,'2026-12-01'),(4,'DRN-1004',2,2,64,'Gorevde',460.8,'2026-10-10'),(5,'DRN-1005',3,2,88,'Musait',156.4,'2026-11-25'),(6,'DRN-1006',3,3,12,'Bakimda',301.7,'2026-12-05'),(7,'DRN-1007',4,3,55,'Musait',244.9,'2026-12-09'),(8,'DRN-1008',4,4,97,'Gorevde',98.2,'2026-09-30'),(9,'DRN-1009',5,4,41,'Musait',178.6,'2026-12-11'),(10,'DRN-1010',5,5,73,'Musait',120.3,'2026-12-12'),(11,'DRN-1011',6,5,30,'Sarjda',267.1,'2026-12-14'),(12,'DRN-1012',6,6,84,'Musait',88.4,'2026-12-15');
/*!40000 ALTER TABLE `dronlar` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_dron_ekleme_log` AFTER INSERT ON `dronlar` FOR EACH ROW BEGIN
    INSERT INTO dron_log (dron_id, islem, yeni_durum)
    VALUES (NEW.dron_id, 'INSERT', NEW.durum);
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_dron_gorev_batarya` BEFORE UPDATE ON `dronlar` FOR EACH ROW BEGIN
    IF NEW.durum = 'Gorevde' AND OLD.durum <> 'Gorevde'
       AND NEW.batarya_yuzdesi < 20 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Gorev atama reddedildi: bataryasi %20''nin altindaki drona gorev atanamaz';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_dron_arsivle` BEFORE DELETE ON `dronlar` FOR EACH ROW BEGIN
    INSERT INTO dron_arsiv (dron_id, seri_no, model_adi,
                            toplam_ucus_saati)
    SELECT OLD.dron_id, OLD.seri_no, m.model_adi,
           OLD.toplam_ucus_saati
    FROM drone_modelleri m
    WHERE m.model_id = OLD.model_id;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `istasyonlar`
--

DROP TABLE IF EXISTS `istasyonlar`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `istasyonlar` (
  `istasyon_id` int unsigned NOT NULL AUTO_INCREMENT,
  `istasyon_adi` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sehir` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `adres` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `enlem` decimal(9,6) NOT NULL,
  `boylam` decimal(9,6) NOT NULL,
  `aktif_mi` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`istasyon_id`),
  UNIQUE KEY `uq_istasyon_adi` (`istasyon_adi`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `istasyonlar`
--

LOCK TABLES `istasyonlar` WRITE;
/*!40000 ALTER TABLE `istasyonlar` DISABLE KEYS */;
INSERT INTO `istasyonlar` VALUES (1,'Kadıköy Merkez Hub','İstanbul','Kozyatağı Mah. Ulaş Cad. No:12 Kadıköy',40.983300,29.033300,1),(2,'Beşiktaş Üssü','İstanbul','Sinanpaşa Mah. Boğaz Cd. No:24 Beşiktaş',41.043000,29.008200,1),(3,'Üsküdar Üssü','İstanbul','Mimar Sinan Mah. Hükümet Cad. No:3 Üsküdar',41.026100,29.015700,1),(4,'Ataşehir Lojistik Üssü','İstanbul','Atatürk Mah. Kozyatağı Yolu No:8 Ataşehir',40.993100,29.127600,1),(5,'Bakırköy Üssü','İstanbul','Zuhuratbaba Mah. İncirli Cad. No:41 Bakırköy',40.978100,28.874500,1),(6,'Şişli Üssü','İstanbul','Feriköy Mah. Halide Edip Cd. No:66 Şişli',41.060200,28.987700,1),(7,'Maltepe Üssü','İstanbul','Cevizli Mah. Bağdat Cad. No:210 Maltepe',40.935700,29.131000,1),(8,'Beylikdüzü Üssü','İstanbul','Yakuplu Mah. Beykent Cd. No:19 Beylikdüzü',41.003600,28.641800,1),(9,'Pendik Üssü','İstanbul','Orta Mah. Sahil Yolu No:5 Pendik',40.877700,29.237600,0),(10,'Sarıyer Üssü','İstanbul','Yeni Mah. Bağdat Cad. No:88 Sarıyer',41.168600,29.057100,1);
/*!40000 ALTER TABLE `istasyonlar` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `musteriler`
--

DROP TABLE IF EXISTS `musteriler`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `musteriler` (
  `musteri_id` int unsigned NOT NULL AUTO_INCREMENT,
  `ad` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `soyad` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `telefon` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `eposta` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `adres` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kayit_tarihi` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`musteri_id`),
  UNIQUE KEY `uq_musteri_telefon` (`telefon`),
  UNIQUE KEY `uq_musteri_eposta` (`eposta`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `musteriler`
--

LOCK TABLES `musteriler` WRITE;
/*!40000 ALTER TABLE `musteriler` DISABLE KEYS */;
INSERT INTO `musteriler` VALUES (1,'Ali','Vural','05351012301','ali.vural@example.com','Caferağa Mah. Moda Cad. No:8 D:3 Kadıköy/İstanbul','2025-01-15 10:30:00'),(2,'Fatma','Özkan','05351012302','fatma.ozkan@example.com','Aydınevler Mah. İnönü Cd. No:5 Maltepe/İstanbul','2025-02-03 14:12:00'),(3,'Mehmet','Doğan','05351012303','mehmet.dogan@example.com','Mimar Sinan Mah. İrfan Cad. No:17 Üsküdar/İstanbul','2025-03-21 09:45:00'),(4,'Elif','Yıldız','05351012304','elif.yildiz@example.com','Merkez Mah. Saray Cd. No:32 Ataşehir/İstanbul','2025-04-11 16:20:00'),(5,'Hakan','Polat','05351012305','hakan.polat@example.com','Levent Mah. Balcı Sk. No:9 Beşiktaş/İstanbul','2025-05-29 11:05:00'),(6,'Sibel','Erdoğan','05351012306','sibel.erdogan@example.com','Ataköy 4. Kısım Mah. Bakırköy/İstanbul','2025-06-17 13:38:00'),(7,'Kemal','Aslan','05351012307','kemal.aslan@example.com','Cevizli Mah. Tünel Sk. No:4 Maltepe/İstanbul','2025-08-08 08:55:00'),(8,'Gizem','Bulut','05351012308','gizem.bulut@example.com','Teşvikiye Mah. Vali Konağı Cd. No:56 Şişli/İstanbul','2025-09-30 17:42:00'),(9,'Serkan','Uysal','05351012309','serkan.uysal@example.com','Bomonti Mah. Silahşör Cd. No:23 Şişli/İstanbul','2025-10-25 10:18:00'),(10,'Nesrin','Kurt','05351012310','nesrin.kurt@example.com','Fikirtepe Mah. Eğitim Cd. No:71 Kadıköy/İstanbul','2026-01-12 12:27:00');
/*!40000 ALTER TABLE `musteriler` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `parcalar`
--

DROP TABLE IF EXISTS `parcalar`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `parcalar` (
  `parca_id` int unsigned NOT NULL AUTO_INCREMENT,
  `parca_adi` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `stok_adedi` int NOT NULL DEFAULT '0',
  `birim_fiyat` decimal(8,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`parca_id`),
  CONSTRAINT `chk_parca_fiyat` CHECK ((`birim_fiyat` >= 0)),
  CONSTRAINT `chk_parca_stok` CHECK ((`stok_adedi` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `parcalar`
--

LOCK TABLES `parcalar` WRITE;
/*!40000 ALTER TABLE `parcalar` DISABLE KEYS */;
INSERT INTO `parcalar` VALUES (1,'Pervan Seti (CW/CCW)',72,240.00),(2,'Akıllı Batarya 5880 mAh',37,2400.00),(3,'GPS Modülü',24,850.00),(4,'Fırçasız Motor 3510',58,780.00),(5,'İniş Takımı Seti',29,450.00),(6,'Uçuş Denetleyicisi (FC)',14,1650.00),(7,'Kamera Gimbal',12,3200.00),(8,'Sinyal Kablosu Seti',91,60.00);
/*!40000 ALTER TABLE `parcalar` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pilot_yetkinlik`
--

DROP TABLE IF EXISTS `pilot_yetkinlik`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pilot_yetkinlik` (
  `pilot_id` int unsigned NOT NULL,
  `model_id` int unsigned NOT NULL,
  `yeterlilik_tarihi` date NOT NULL,
  PRIMARY KEY (`pilot_id`,`model_id`),
  KEY `fk_yetkin_model` (`model_id`),
  CONSTRAINT `fk_yetkin_model` FOREIGN KEY (`model_id`) REFERENCES `drone_modelleri` (`model_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_yetkin_pilot` FOREIGN KEY (`pilot_id`) REFERENCES `pilotlar` (`pilot_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pilot_yetkinlik`
--

LOCK TABLES `pilot_yetkinlik` WRITE;
/*!40000 ALTER TABLE `pilot_yetkinlik` DISABLE KEYS */;
INSERT INTO `pilot_yetkinlik` VALUES (1,1,'2023-01-15'),(1,2,'2023-02-10'),(2,1,'2022-08-01'),(2,3,'2023-03-20'),(3,1,'2023-02-05'),(3,4,'2023-04-11'),(4,3,'2024-01-25'),(4,5,'2024-02-14'),(5,2,'2021-06-30'),(5,5,'2021-09-15'),(6,4,'2023-07-20'),(6,6,'2024-01-10'),(7,1,'2020-10-05'),(7,5,'2021-02-17'),(7,6,'2021-03-03'),(8,3,'2024-03-01'),(8,4,'2024-03-15'),(9,2,'2022-05-22'),(9,6,'2022-06-30'),(10,1,'2024-01-12'),(10,4,'2024-02-02'),(10,6,'2024-03-20');
/*!40000 ALTER TABLE `pilot_yetkinlik` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pilotlar`
--

DROP TABLE IF EXISTS `pilotlar`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pilotlar` (
  `pilot_id` int unsigned NOT NULL AUTO_INCREMENT,
  `ad` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `soyad` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tc_no` char(11) COLLATE utf8mb4_unicode_ci NOT NULL,
  `telefon` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ise_giris_tarihi` date NOT NULL,
  `aktif_mi` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`pilot_id`),
  UNIQUE KEY `uq_pilot_tc` (`tc_no`),
  UNIQUE KEY `uq_pilot_telefon` (`telefon`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pilotlar`
--

LOCK TABLES `pilotlar` WRITE;
/*!40000 ALTER TABLE `pilotlar` DISABLE KEYS */;
INSERT INTO `pilotlar` VALUES (1,'Emre','Yılmaz','12345678901','05051234567','2022-03-15',1),(2,'Zeynep','Kaya','23456789012','05061234568','2021-07-01',1),(3,'Murat','Demir','34567890123','05071234569','2023-01-10',1),(4,'Selin','Arslan','45678901234','05081234570','2022-11-20',1),(5,'Burak','Çelik','56789012345','05091234571','2020-05-05',1),(6,'Ayşe','Koç','67890123456','05301234572','2023-06-15',1),(7,'Can','Öztürk','78901234567','05311234573','2019-09-12',1),(8,'Deniz','Şahin','89012345678','05321234574','2024-02-01',1),(9,'Merve','Aydın','90123456789','05331234575','2021-04-18',1),(10,'Onur','Aksoy','11223344556','05341234576','2023-10-30',1);
/*!40000 ALTER TABLE `pilotlar` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `rotalar`
--

DROP TABLE IF EXISTS `rotalar`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `rotalar` (
  `rota_id` int unsigned NOT NULL AUTO_INCREMENT,
  `rota_adi` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kalkis_istasyon_id` int unsigned NOT NULL,
  `varis_enlem` decimal(9,6) NOT NULL,
  `varis_boylam` decimal(9,6) NOT NULL,
  `mesafe_km` decimal(6,2) NOT NULL,
  `tahmini_sure_dk` int unsigned NOT NULL,
  `risk_seviyesi` enum('Dusuk','Orta','Yuksek') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Dusuk',
  PRIMARY KEY (`rota_id`),
  UNIQUE KEY `uq_rota_adi` (`rota_adi`),
  KEY `fk_rota_istasyon` (`kalkis_istasyon_id`),
  CONSTRAINT `fk_rota_istasyon` FOREIGN KEY (`kalkis_istasyon_id`) REFERENCES `istasyonlar` (`istasyon_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_rota_mesafe` CHECK ((`mesafe_km` > 0)),
  CONSTRAINT `chk_rota_sure` CHECK ((`tahmini_sure_dk` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `rotalar`
--

LOCK TABLES `rotalar` WRITE;
/*!40000 ALTER TABLE `rotalar` DISABLE KEYS */;
INSERT INTO `rotalar` VALUES (1,'Kadıköy-Moda Hattı',1,40.979900,29.026500,2.30,9,'Dusuk'),(2,'Kadıköy-Fikirtepe Hattı',1,40.992700,29.046800,3.80,13,'Dusuk'),(3,'Beşiktaş-Levent Hattı',2,41.081900,29.011500,7.60,18,'Orta'),(4,'Beşiktaş-Üsküdar Boğaz Hattı',2,41.026100,29.015700,4.50,15,'Orta'),(5,'Üsküdar-Kuzguncuk Hattı',3,41.033800,29.021700,2.10,8,'Dusuk'),(6,'Ataşehir-Kayışdağı Hattı',4,40.986200,29.144500,3.20,11,'Dusuk'),(7,'Bakırköy-Ataköy Hattı',5,40.985700,28.856900,2.60,9,'Dusuk'),(8,'Şişli-Mecidiyeköy Hattı',6,41.065400,28.993300,1.80,7,'Dusuk'),(9,'Şişli-Bomonti Hattı',6,41.056900,28.976300,2.40,9,'Dusuk'),(10,'Maltepe-Cevizli Hattı',7,40.947500,29.116800,3.10,10,'Orta');
/*!40000 ALTER TABLE `rotalar` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teslimat_arsiv`
--

DROP TABLE IF EXISTS `teslimat_arsiv`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teslimat_arsiv` (
  `arsiv_id` int unsigned NOT NULL AUTO_INCREMENT,
  `teslimat_id` int unsigned NOT NULL,
  `takip_kodu` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `musteri_id` int unsigned NOT NULL,
  `dron_id` int unsigned DEFAULT NULL,
  `rota_id` int unsigned NOT NULL,
  `teslimat_durumu` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ucret` decimal(8,2) NOT NULL DEFAULT '0.00',
  `silme_zamani` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`arsiv_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teslimat_arsiv`
--

LOCK TABLES `teslimat_arsiv` WRITE;
/*!40000 ALTER TABLE `teslimat_arsiv` DISABLE KEYS */;
/*!40000 ALTER TABLE `teslimat_arsiv` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teslimat_log`
--

DROP TABLE IF EXISTS `teslimat_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teslimat_log` (
  `log_id` int unsigned NOT NULL AUTO_INCREMENT,
  `teslimat_id` int unsigned NOT NULL,
  `islem` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `eski_durum` varchar(15) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `yeni_durum` varchar(15) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `log_zamani` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`log_id`)
) ENGINE=InnoDB AUTO_INCREMENT=40 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teslimat_log`
--

LOCK TABLES `teslimat_log` WRITE;
/*!40000 ALTER TABLE `teslimat_log` DISABLE KEYS */;
INSERT INTO `teslimat_log` VALUES (1,1,'INSERT',NULL,'Beklemede','2026-11-02 09:15:00'),(2,1,'UPDATE','Beklemede','Atandi','2026-11-02 09:31:00'),(3,1,'UPDATE','Atandi','Yolda','2026-11-02 09:33:00'),(4,1,'UPDATE','Yolda','Teslim_Edildi','2026-11-02 09:47:00'),(5,2,'INSERT',NULL,'Beklemede','2026-11-04 14:20:00'),(6,2,'UPDATE','Beklemede','Atandi','2026-11-04 14:36:00'),(7,2,'UPDATE','Atandi','Yolda','2026-11-04 14:40:00'),(8,2,'UPDATE','Yolda','Teslim_Edildi','2026-11-04 15:05:00'),(9,3,'INSERT',NULL,'Beklemede','2026-11-06 11:05:00'),(10,3,'UPDATE','Beklemede','Atandi','2026-11-06 11:12:00'),(11,3,'UPDATE','Atandi','Yolda','2026-11-06 11:15:00'),(12,3,'UPDATE','Yolda','Teslim_Edildi','2026-11-06 11:28:00'),(13,4,'INSERT',NULL,'Beklemede','2026-11-10 08:40:00'),(14,4,'UPDATE','Beklemede','Atandi','2026-11-10 08:49:00'),(15,4,'UPDATE','Atandi','Yolda','2026-11-10 08:52:00'),(16,4,'UPDATE','Yolda','Teslim_Edildi','2026-11-10 09:02:00'),(17,5,'INSERT',NULL,'Beklemede','2026-11-14 17:30:00'),(18,5,'UPDATE','Beklemede','Atandi','2026-11-14 17:41:00'),(19,5,'UPDATE','Atandi','Basarisiz','2026-11-14 18:02:00'),(20,6,'INSERT',NULL,'Beklemede','2026-11-18 12:00:00'),(21,6,'UPDATE','Beklemede','Iptal','2026-11-18 15:20:00'),(22,7,'INSERT',NULL,'Beklemede','2026-12-15 10:10:00'),(23,8,'INSERT',NULL,'Beklemede','2026-12-17 09:30:00'),(24,9,'INSERT',NULL,'Beklemede','2026-12-18 16:45:00'),(25,10,'INSERT',NULL,'Beklemede','2026-12-19 09:15:00'),(26,10,'UPDATE','Beklemede','Atandi','2026-12-19 09:40:00'),(27,11,'INSERT',NULL,'Beklemede','2026-12-20 08:05:00'),(28,11,'UPDATE','Beklemede','Atandi','2026-12-20 08:14:00'),(29,11,'UPDATE','Atandi','Yolda','2026-12-20 08:17:00'),(30,12,'INSERT',NULL,'Beklemede','2026-12-05 13:25:00'),(31,12,'UPDATE','Beklemede','Atandi','2026-12-05 13:36:00'),(32,12,'UPDATE','Atandi','Yolda','2026-12-05 13:38:00'),(33,12,'UPDATE','Yolda','Teslim_Edildi','2026-12-05 13:52:00'),(34,13,'INSERT',NULL,'Beklemede','2026-12-08 15:40:00'),(35,13,'UPDATE','Beklemede','Atandi','2026-12-08 15:52:00'),(36,13,'UPDATE','Atandi','Yolda','2026-12-08 15:55:00'),(37,13,'UPDATE','Yolda','Teslim_Edildi','2026-12-08 16:18:00'),(38,14,'INSERT',NULL,'Beklemede','2026-12-10 11:00:00'),(39,14,'UPDATE','Beklemede','Iptal','2026-12-10 13:05:00');
/*!40000 ALTER TABLE `teslimat_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `teslimatlar`
--

DROP TABLE IF EXISTS `teslimatlar`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `teslimatlar` (
  `teslimat_id` int unsigned NOT NULL AUTO_INCREMENT,
  `takip_kodu` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `musteri_id` int unsigned NOT NULL,
  `dron_id` int unsigned DEFAULT NULL,
  `pilot_id` int unsigned DEFAULT NULL,
  `rota_id` int unsigned NOT NULL,
  `paket_agirligi_kg` decimal(5,2) NOT NULL,
  `paket_turu` enum('Ilac','Yiyecek','Elektronik','Belge','Diger') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Diger',
  `teslimat_durumu` enum('Beklemede','Atandi','Yolda','Teslim_Edildi','Iptal','Basarisiz') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Beklemede',
  `ucret` decimal(8,2) NOT NULL DEFAULT '0.00',
  `talep_zamani` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `teslim_zamani` datetime DEFAULT NULL,
  PRIMARY KEY (`teslimat_id`),
  UNIQUE KEY `uq_takip_kodu` (`takip_kodu`),
  KEY `fk_teslimat_dron` (`dron_id`),
  KEY `fk_teslimat_pilot` (`pilot_id`),
  KEY `fk_teslimat_rota` (`rota_id`),
  KEY `idx_teslimat_durum` (`teslimat_durumu`),
  KEY `idx_teslimat_musteri` (`musteri_id`),
  KEY `idx_teslimat_talep` (`talep_zamani`),
  CONSTRAINT `fk_teslimat_dron` FOREIGN KEY (`dron_id`) REFERENCES `dronlar` (`dron_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_teslimat_musteri` FOREIGN KEY (`musteri_id`) REFERENCES `musteriler` (`musteri_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_teslimat_pilot` FOREIGN KEY (`pilot_id`) REFERENCES `pilotlar` (`pilot_id`) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT `fk_teslimat_rota` FOREIGN KEY (`rota_id`) REFERENCES `rotalar` (`rota_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_paket_agirligi` CHECK ((`paket_agirligi_kg` > 0)),
  CONSTRAINT `chk_teslimat_zaman` CHECK (((`teslim_zamani` is null) or (`teslim_zamani` >= `talep_zamani`))),
  CONSTRAINT `chk_ucret` CHECK ((`ucret` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `teslimatlar`
--

LOCK TABLES `teslimatlar` WRITE;
/*!40000 ALTER TABLE `teslimatlar` DISABLE KEYS */;
INSERT INTO `teslimatlar` VALUES (1,'DKF-000001',1,1,1,1,2.40,'Ilac','Teslim_Edildi',35.45,'2026-11-02 09:15:00','2026-11-02 09:47:00'),(2,'DKF-000002',2,3,5,3,5.20,'Elektronik','Teslim_Edildi',57.40,'2026-11-04 14:20:00','2026-11-04 15:05:00'),(3,'DKF-000003',3,5,4,5,1.10,'Yiyecek','Teslim_Edildi',28.65,'2026-11-06 11:05:00','2026-11-06 11:28:00'),(4,'DKF-000004',4,7,6,9,0.80,'Belge','Teslim_Edildi',27.60,'2026-11-10 08:40:00','2026-11-10 09:02:00'),(5,'DKF-000005',5,2,3,1,3.30,'Yiyecek','Basarisiz',39.95,'2026-11-14 17:30:00',NULL),(6,'DKF-000006',6,NULL,NULL,7,1.50,'Belge','Iptal',31.40,'2026-11-18 12:00:00',NULL),(7,'DKF-000007',7,NULL,NULL,10,4.60,'Yiyecek','Beklemede',47.65,'2026-12-15 10:10:00',NULL),(8,'DKF-000008',8,NULL,NULL,2,0.60,'Ilac','Beklemede',28.70,'2026-12-17 09:30:00',NULL),(9,'DKF-000009',9,NULL,NULL,6,2.20,'Diger','Beklemede',35.80,'2026-12-18 16:45:00',NULL),(10,'DKF-000010',10,4,5,4,6.80,'Elektronik','Atandi',60.75,'2026-12-19 09:15:00',NULL),(11,'DKF-000011',1,8,8,8,0.50,'Ilac','Yolda',25.20,'2026-12-20 08:05:00',NULL),(12,'DKF-000012',2,9,9,6,1.90,'Yiyecek','Teslim_Edildi',34.30,'2026-12-05 13:25:00','2026-12-05 13:52:00'),(13,'DKF-000013',3,12,10,3,4.10,'Diger','Teslim_Edildi',51.90,'2026-12-08 15:40:00','2026-12-08 16:18:00'),(14,'DKF-000014',4,NULL,NULL,10,2.00,'Belge','Iptal',34.65,'2026-12-10 11:00:00',NULL);
/*!40000 ALTER TABLE `teslimatlar` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_teslimat_ekleme_log` AFTER INSERT ON `teslimatlar` FOR EACH ROW BEGIN
    INSERT INTO teslimat_log (teslimat_id, islem,
                              eski_durum, yeni_durum)
    VALUES (NEW.teslimat_id, 'INSERT', NULL, NEW.teslimat_durumu);
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_teslimat_durum_log` AFTER UPDATE ON `teslimatlar` FOR EACH ROW BEGIN
    IF OLD.teslimat_durumu <> NEW.teslimat_durumu THEN
        INSERT INTO teslimat_log (teslimat_id, islem,
                                  eski_durum, yeni_durum)
        VALUES (NEW.teslimat_id, 'UPDATE',
                OLD.teslimat_durumu, NEW.teslimat_durumu);
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `tr_teslimat_arsivle` BEFORE DELETE ON `teslimatlar` FOR EACH ROW BEGIN
    INSERT INTO teslimat_arsiv (teslimat_id, takip_kodu, musteri_id,
                                dron_id, rota_id,
                                teslimat_durumu, ucret)
    VALUES (OLD.teslimat_id, OLD.takip_kodu, OLD.musteri_id,
            OLD.dron_id, OLD.rota_id,
            OLD.teslimat_durumu, OLD.ucret);
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Temporary view structure for view `vw_aktif_teslimatlar`
--

DROP TABLE IF EXISTS `vw_aktif_teslimatlar`;
/*!50001 DROP VIEW IF EXISTS `vw_aktif_teslimatlar`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_aktif_teslimatlar` AS SELECT 
 1 AS `teslimat_id`,
 1 AS `takip_kodu`,
 1 AS `musteri`,
 1 AS `musteri_telefon`,
 1 AS `rota_adi`,
 1 AS `mesafe_km`,
 1 AS `paket_turu`,
 1 AS `paket_agirligi_kg`,
 1 AS `teslimat_durumu`,
 1 AS `ucret`,
 1 AS `talep_zamani`,
 1 AS `dron_serino`,
 1 AS `pilot`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_dron_saglik`
--

DROP TABLE IF EXISTS `vw_dron_saglik`;
/*!50001 DROP VIEW IF EXISTS `vw_dron_saglik`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_dron_saglik` AS SELECT 
 1 AS `dron_id`,
 1 AS `seri_no`,
 1 AS `model_adi`,
 1 AS `istasyon_adi`,
 1 AS `batarya_yuzdesi`,
 1 AS `durum`,
 1 AS `toplam_ucus_saati`,
 1 AS `son_bakim_tarihi`,
 1 AS `son_bakimdan_beri_gun`,
 1 AS `bakim_sayisi`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_istasyon_ozet`
--

DROP TABLE IF EXISTS `vw_istasyon_ozet`;
/*!50001 DROP VIEW IF EXISTS `vw_istasyon_ozet`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_istasyon_ozet` AS SELECT 
 1 AS `istasyon_id`,
 1 AS `istasyon_adi`,
 1 AS `sehir`,
 1 AS `aktif_mi`,
 1 AS `dron_sayisi`,
 1 AS `rota_sayisi`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping routines for database 'drone_teslimat'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_acik_bakimlar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_acik_bakimlar`()
BEGIN
    SELECT b.bakim_id, d.seri_no, m.model_adi,
           b.bakim_turu, b.bakim_tarihi, b.aciklama, b.maliyet
    FROM bakim_kayitlari b
    INNER JOIN dronlar d        ON d.dron_id   = b.dron_id
    INNER JOIN drone_modelleri m ON m.model_id = d.model_id
    WHERE d.durum = 'Bakimda'
    ORDER BY b.bakim_tarihi;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_aylik_gelir` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_aylik_gelir`(IN p_yil INT, IN p_ay INT)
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_bakim_kaydi_ekle` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_bakim_kaydi_ekle`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_bakim_tamamla` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_bakim_tamamla`(IN p_bakim_id INT UNSIGNED)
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_bekleyen_teslimatlar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_bekleyen_teslimatlar`()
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_dron_durum_ozeti` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_dron_durum_ozeti`()
BEGIN
    SELECT durum AS filo_durumu,
           COUNT(*)            AS dron_sayisi,
           ROUND(AVG(batarya_yuzdesi), 1) AS ortalama_batarya
    FROM dronlar
    GROUP BY durum
    ORDER BY dron_sayisi DESC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_istasyon_performansi` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_istasyon_performansi`()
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_musait_dronlari_listele` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_musait_dronlari_listele`()
BEGIN
    SELECT d.dron_id, d.seri_no, m.model_adi, m.maks_yuk_kg,
           d.batarya_yuzdesi, i.istasyon_adi
    FROM dronlar d
    INNER JOIN drone_modelleri m ON m.model_id = d.model_id
    INNER JOIN istasyonlar i     ON i.istasyon_id = d.istasyon_id
    WHERE d.durum = 'Musait'
      AND d.batarya_yuzdesi >= 20
    ORDER BY d.batarya_yuzdesi DESC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_musterileri_listele` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_musterileri_listele`()
BEGIN
    SELECT m.musteri_id,
           CONCAT(m.ad, ' ', m.soyad) AS musteri,
           m.telefon,
           m.eposta,
           (SELECT COUNT(*) FROM teslimatlar t
             WHERE t.musteri_id = m.musteri_id) AS teslimat_sayisi
    FROM musteriler m
    ORDER BY m.musteri_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_musteri_gecmisi` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_musteri_gecmisi`(IN p_musteri_id INT UNSIGNED)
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_ortalama_alti_batarya` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_ortalama_alti_batarya`()
BEGIN
    SELECT d.dron_id, d.seri_no, m.model_adi,
           d.batarya_yuzdesi, d.durum
    FROM dronlar d
    INNER JOIN drone_modelleri m ON m.model_id = d.model_id
    WHERE d.batarya_yuzdesi < (SELECT ROUND(AVG(batarya_yuzdesi), 0)
                               FROM dronlar)
    ORDER BY d.batarya_yuzdesi ASC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_pilotlari_listele` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_pilotlari_listele`()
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_pilot_performansi` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_pilot_performansi`()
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_rotalari_listele` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_rotalari_listele`()
BEGIN
    SELECT r.rota_id, r.rota_adi, i.istasyon_adi AS kalkis_istasyonu,
           r.mesafe_km, r.tahmini_sure_dk, r.risk_seviyesi
    FROM rotalar r
    INNER JOIN istasyonlar i ON i.istasyon_id = r.kalkis_istasyon_id
    ORDER BY r.rota_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_sarj_et` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_sarj_et`(IN p_dron_id INT UNSIGNED)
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_teslimat_ara` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_teslimat_ara`(IN p_takip_kodu VARCHAR(15))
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_teslimat_atama` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_teslimat_atama`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_teslimat_ekle` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_teslimat_ekle`(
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_teslimat_iptal` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_teslimat_iptal`(IN p_teslimat_id INT UNSIGNED)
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_teslimat_sil` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_teslimat_sil`(IN p_teslimat_id INT UNSIGNED)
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_teslimat_tamamla` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_teslimat_tamamla`(IN p_teslimat_id INT UNSIGNED)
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
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Current Database: `drone_teslimat`
--

USE `drone_teslimat`;

--
-- Final view structure for view `vw_aktif_teslimatlar`
--

/*!50001 DROP VIEW IF EXISTS `vw_aktif_teslimatlar`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_aktif_teslimatlar` AS select `t`.`teslimat_id` AS `teslimat_id`,`t`.`takip_kodu` AS `takip_kodu`,concat(`m`.`ad`,' ',`m`.`soyad`) AS `musteri`,`m`.`telefon` AS `musteri_telefon`,`r`.`rota_adi` AS `rota_adi`,`r`.`mesafe_km` AS `mesafe_km`,`t`.`paket_turu` AS `paket_turu`,`t`.`paket_agirligi_kg` AS `paket_agirligi_kg`,`t`.`teslimat_durumu` AS `teslimat_durumu`,`t`.`ucret` AS `ucret`,`t`.`talep_zamani` AS `talep_zamani`,`d`.`seri_no` AS `dron_serino`,concat(`p`.`ad`,' ',`p`.`soyad`) AS `pilot` from ((((`teslimatlar` `t` join `musteriler` `m` on((`m`.`musteri_id` = `t`.`musteri_id`))) join `rotalar` `r` on((`r`.`rota_id` = `t`.`rota_id`))) left join `dronlar` `d` on((`d`.`dron_id` = `t`.`dron_id`))) left join `pilotlar` `p` on((`p`.`pilot_id` = `t`.`pilot_id`))) where (`t`.`teslimat_durumu` in ('Beklemede','Atandi','Yolda')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_dron_saglik`
--

/*!50001 DROP VIEW IF EXISTS `vw_dron_saglik`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_dron_saglik` AS select `d`.`dron_id` AS `dron_id`,`d`.`seri_no` AS `seri_no`,`m`.`model_adi` AS `model_adi`,`i`.`istasyon_adi` AS `istasyon_adi`,`d`.`batarya_yuzdesi` AS `batarya_yuzdesi`,`d`.`durum` AS `durum`,`d`.`toplam_ucus_saati` AS `toplam_ucus_saati`,`d`.`son_bakim_tarihi` AS `son_bakim_tarihi`,(case when (`d`.`son_bakim_tarihi` is null) then NULL else (to_days(curdate()) - to_days(`d`.`son_bakim_tarihi`)) end) AS `son_bakimdan_beri_gun`,(select count(0) from `bakim_kayitlari` `b` where (`b`.`dron_id` = `d`.`dron_id`)) AS `bakim_sayisi` from ((`dronlar` `d` join `drone_modelleri` `m` on((`m`.`model_id` = `d`.`model_id`))) join `istasyonlar` `i` on((`i`.`istasyon_id` = `d`.`istasyon_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_istasyon_ozet`
--

/*!50001 DROP VIEW IF EXISTS `vw_istasyon_ozet`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_istasyon_ozet` AS select `i`.`istasyon_id` AS `istasyon_id`,`i`.`istasyon_adi` AS `istasyon_adi`,`i`.`sehir` AS `sehir`,`i`.`aktif_mi` AS `aktif_mi`,(select count(0) from `dronlar` `d` where (`d`.`istasyon_id` = `i`.`istasyon_id`)) AS `dron_sayisi`,(select count(0) from `rotalar` `r` where (`r`.`kalkis_istasyon_id` = `i`.`istasyon_id`)) AS `rota_sayisi` from `istasyonlar` `i` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-20 23:06:09
