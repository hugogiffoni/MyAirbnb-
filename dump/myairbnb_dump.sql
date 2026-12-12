-- MyAirbnb — dump completo (estrutura + dados + triggers + rotinas + eventos)
-- Gerado com: mysqldump --databases myairbnb --routines --triggers --events
-- Restauro:   mysql -u root -p < myairbnb_dump.sql   (depois correr sql/06_admin.sql para criar os utilizadores)
-- MySQL dump 10.13  Distrib 8.0.46, for Linux (x86_64)
--
-- Host: localhost    Database: myairbnb
-- ------------------------------------------------------
-- Server version	8.0.46-0ubuntu0.24.04.6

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
-- Current Database: `myairbnb`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `myairbnb` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `myairbnb`;

--
-- Table structure for table `bloqueio_disponibilidade`
--

DROP TABLE IF EXISTS `bloqueio_disponibilidade`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `bloqueio_disponibilidade` (
  `id_bloqueio` int unsigned NOT NULL AUTO_INCREMENT,
  `id_imovel` int unsigned NOT NULL,
  `data_inicio` date NOT NULL,
  `data_fim` date NOT NULL,
  `motivo` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `observacoes` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id_bloqueio`),
  KEY `fk_bloqueio_imovel` (`id_imovel`),
  CONSTRAINT `fk_bloqueio_imovel` FOREIGN KEY (`id_imovel`) REFERENCES `imovel` (`id_imovel`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `ck_bloqueio_datas` CHECK ((`data_fim` >= `data_inicio`)),
  CONSTRAINT `ck_bloqueio_motivo` CHECK ((`motivo` in (_utf8mb4'Manutenção',_utf8mb4'Uso do proprietário',_utf8mb4'Outro')))
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bloqueio_disponibilidade`
--

LOCK TABLES `bloqueio_disponibilidade` WRITE;
/*!40000 ALTER TABLE `bloqueio_disponibilidade` DISABLE KEYS */;
INSERT INTO `bloqueio_disponibilidade` VALUES (1,9,'2027-01-05','2027-01-20','Manutenção','Pintura interior e revisão da canalização'),(2,12,'2026-12-20','2027-01-05','Uso do proprietário','Férias de Natal do proprietário'),(3,2,'2026-10-02','2026-10-31','Manutenção','Substituição do esquentador'),(4,11,'2026-12-01','2027-02-28','Outro','Obras no condomínio');
/*!40000 ALTER TABLE `bloqueio_disponibilidade` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_bloqueio_bi` BEFORE INSERT ON `bloqueio_disponibilidade` FOR EACH ROW BEGIN
  IF EXISTS (SELECT 1 FROM reserva r
              WHERE r.id_imovel = NEW.id_imovel
                AND r.estado_reserva = 'Aceite'
                AND r.data_check_in  <= NEW.data_fim
                AND r.data_check_out >  NEW.data_inicio) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O bloqueio coincide com uma reserva aceite deste imóvel.';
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
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_bloqueio_bu` BEFORE UPDATE ON `bloqueio_disponibilidade` FOR EACH ROW BEGIN
  IF EXISTS (SELECT 1 FROM reserva r
              WHERE r.id_imovel = NEW.id_imovel
                AND r.estado_reserva = 'Aceite'
                AND r.data_check_in  <= NEW.data_fim
                AND r.data_check_out >  NEW.data_inicio) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O bloqueio coincide com uma reserva aceite deste imóvel.';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `comodidade`
--

DROP TABLE IF EXISTS `comodidade`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `comodidade` (
  `id_comodidade` int unsigned NOT NULL AUTO_INCREMENT,
  `designacao` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `descricao` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id_comodidade`),
  UNIQUE KEY `uq_comodidade_designacao` (`designacao`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `comodidade`
--

LOCK TABLES `comodidade` WRITE;
/*!40000 ALTER TABLE `comodidade` DISABLE KEYS */;
INSERT INTO `comodidade` VALUES (1,'Wi-Fi','Internet de fibra incluída'),(2,'Ar condicionado','Sistema de climatização frio/quente'),(3,'Piscina','Piscina privada ou de condomínio'),(4,'Garagem','Lugar de estacionamento coberto'),(5,'Varanda','Varanda ou terraço'),(6,'Máquina de lavar','Máquina de lavar roupa'),(7,'Mobilado','Imóvel totalmente mobilado'),(8,'Elevador','Edifício com elevador'),(9,'Animais permitidos','Aceita animais de estimação'),(10,'Vista mar','Vista para o mar');
/*!40000 ALTER TABLE `comodidade` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `contrato`
--

DROP TABLE IF EXISTS `contrato`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `contrato` (
  `id_contrato` int unsigned NOT NULL AUTO_INCREMENT,
  `id_reserva` int unsigned NOT NULL,
  `data_inicio` date NOT NULL,
  `data_fim` date NOT NULL,
  `valor_acordado` decimal(10,2) NOT NULL,
  `estado_contrato` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Em vigor',
  PRIMARY KEY (`id_contrato`),
  UNIQUE KEY `uq_contrato_reserva` (`id_reserva`),
  KEY `ix_contrato_estado` (`estado_contrato`),
  CONSTRAINT `fk_contrato_reserva` FOREIGN KEY (`id_reserva`) REFERENCES `reserva` (`id_reserva`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `ck_contrato_datas` CHECK ((`data_fim` > `data_inicio`)),
  CONSTRAINT `ck_contrato_estado` CHECK ((`estado_contrato` in (_utf8mb4'Em vigor',_utf8mb4'Terminado',_utf8mb4'Cancelado'))),
  CONSTRAINT `ck_contrato_valor` CHECK ((`valor_acordado` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `contrato`
--

LOCK TABLES `contrato` WRITE;
/*!40000 ALTER TABLE `contrato` DISABLE KEYS */;
INSERT INTO `contrato` VALUES (1,1,'2025-02-01','2026-02-01',850.00,'Em vigor'),(2,2,'2025-03-01','2025-09-01',650.00,'Terminado'),(3,3,'2025-10-01','2026-10-01',700.00,'Terminado'),(4,4,'2026-01-01','2027-01-01',1300.00,'Em vigor'),(5,5,'2026-06-01','2027-06-01',550.00,'Em vigor'),(6,6,'2025-09-01','2026-03-01',1750.00,'Terminado'),(7,7,'2026-09-15','2027-09-15',800.00,'Em vigor');
/*!40000 ALTER TABLE `contrato` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_contrato_bi` BEFORE INSERT ON `contrato` FOR EACH ROW BEGIN
  IF (SELECT estado_reserva FROM reserva WHERE id_reserva = NEW.id_reserva) <> 'Aceite' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Só é possível criar contrato a partir de uma reserva aceite.';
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
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_contrato_bu` BEFORE UPDATE ON `contrato` FOR EACH ROW BEGIN
  IF NEW.id_reserva <> OLD.id_reserva THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'A reserva de origem de um contrato não pode ser alterada.';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `contrato_inquilino`
--

DROP TABLE IF EXISTS `contrato_inquilino`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `contrato_inquilino` (
  `id_contrato` int unsigned NOT NULL,
  `id_inquilino` int unsigned NOT NULL,
  `papel` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Ocupante',
  PRIMARY KEY (`id_contrato`,`id_inquilino`),
  KEY `fk_coinq_inquilino` (`id_inquilino`),
  CONSTRAINT `fk_coinq_contrato` FOREIGN KEY (`id_contrato`) REFERENCES `contrato` (`id_contrato`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_coinq_inquilino` FOREIGN KEY (`id_inquilino`) REFERENCES `inquilino` (`id_inquilino`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `ck_coinq_papel` CHECK ((`papel` in (_utf8mb4'Titular',_utf8mb4'Ocupante')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `contrato_inquilino`
--

LOCK TABLES `contrato_inquilino` WRITE;
/*!40000 ALTER TABLE `contrato_inquilino` DISABLE KEYS */;
INSERT INTO `contrato_inquilino` VALUES (1,1,'Titular'),(2,2,'Titular'),(3,3,'Titular'),(4,4,'Titular'),(4,5,'Ocupante'),(5,6,'Titular'),(6,7,'Titular'),(7,3,'Ocupante'),(7,8,'Titular');
/*!40000 ALTER TABLE `contrato_inquilino` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_coinq_bi` BEFORE INSERT ON `contrato_inquilino` FOR EACH ROW BEGIN
  IF NEW.papel = 'Titular' AND EXISTS (
       SELECT 1 FROM contrato_inquilino
        WHERE id_contrato = NEW.id_contrato AND papel = 'Titular') THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O contrato já tem um titular.';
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
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_coinq_bu` BEFORE UPDATE ON `contrato_inquilino` FOR EACH ROW BEGIN
  IF NEW.papel = 'Titular' AND EXISTS (
       SELECT 1 FROM contrato_inquilino
        WHERE id_contrato = NEW.id_contrato AND papel = 'Titular'
          AND id_inquilino <> OLD.id_inquilino) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O contrato já tem um titular.';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `historico_preco`
--

DROP TABLE IF EXISTS `historico_preco`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `historico_preco` (
  `id_historico` int unsigned NOT NULL AUTO_INCREMENT,
  `id_imovel` int unsigned NOT NULL,
  `preco_anunciado` decimal(10,2) NOT NULL,
  `data_inicio` date NOT NULL,
  `data_fim` date DEFAULT NULL,
  PRIMARY KEY (`id_historico`),
  KEY `fk_historico_imovel` (`id_imovel`),
  CONSTRAINT `fk_historico_imovel` FOREIGN KEY (`id_imovel`) REFERENCES `imovel` (`id_imovel`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `ck_historico_datas` CHECK (((`data_fim` is null) or (`data_fim` >= `data_inicio`))),
  CONSTRAINT `ck_historico_preco` CHECK ((`preco_anunciado` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `historico_preco`
--

LOCK TABLES `historico_preco` WRITE;
/*!40000 ALTER TABLE `historico_preco` DISABLE KEYS */;
INSERT INTO `historico_preco` VALUES (1,1,850.00,'2024-06-01','2025-09-01'),(2,2,650.00,'2024-06-01','2025-09-01'),(3,3,1200.00,'2024-06-01','2025-09-01'),(4,4,550.00,'2024-06-01',NULL),(5,5,1800.00,'2024-06-01','2025-09-01'),(6,6,800.00,'2024-06-01',NULL),(7,7,900.00,'2024-06-01',NULL),(8,8,1000.00,'2024-06-01',NULL),(9,9,950.00,'2024-06-01',NULL),(10,10,1600.00,'2024-06-01',NULL),(11,11,600.00,'2024-06-01',NULL),(12,12,2200.00,'2024-06-01',NULL),(13,1,900.00,'2025-09-01','2026-06-01'),(14,2,700.00,'2025-09-01',NULL),(15,3,1300.00,'2025-09-01',NULL),(16,5,1750.00,'2025-09-01',NULL),(17,1,950.00,'2026-06-01',NULL);
/*!40000 ALTER TABLE `historico_preco` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `imovel`
--

DROP TABLE IF EXISTS `imovel`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `imovel` (
  `id_imovel` int unsigned NOT NULL AUTO_INCREMENT,
  `id_proprietario` int unsigned NOT NULL,
  `titulo` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `morada` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `codigo_postal` char(8) COLLATE utf8mb4_unicode_ci NOT NULL,
  `localidade` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `tipologia` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `preco_anunciado` decimal(10,2) NOT NULL,
  `estado` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Disponível',
  PRIMARY KEY (`id_imovel`),
  KEY `fk_imovel_proprietario` (`id_proprietario`),
  KEY `ix_imovel_tipologia` (`tipologia`),
  KEY `ix_imovel_preco` (`preco_anunciado`),
  CONSTRAINT `fk_imovel_proprietario` FOREIGN KEY (`id_proprietario`) REFERENCES `proprietario` (`id_proprietario`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `ck_imovel_cp` CHECK (regexp_like(`codigo_postal`,_utf8mb4'^[0-9]{4}-[0-9]{3}$')),
  CONSTRAINT `ck_imovel_estado` CHECK ((`estado` in (_utf8mb4'Disponível',_utf8mb4'Em manutenção',_utf8mb4'Inativo'))),
  CONSTRAINT `ck_imovel_preco` CHECK ((`preco_anunciado` > 0)),
  CONSTRAINT `ck_imovel_tipologia` CHECK ((`tipologia` in (_utf8mb4'T0',_utf8mb4'T1',_utf8mb4'T2',_utf8mb4'T3',_utf8mb4'T4',_utf8mb4'Vivenda')))
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `imovel`
--

LOCK TABLES `imovel` WRITE;
/*!40000 ALTER TABLE `imovel` DISABLE KEYS */;
INSERT INTO `imovel` VALUES (1,1,'T2 renovado junto à Sé','Rua do Município, 12, 2.º Esq.','8000-398','Faro','T2',950.00,'Disponível'),(2,1,'T1 perto da Universidade','Rua Dr. José de Matos, 45, 1.º','8005-139','Faro','T1',700.00,'Disponível'),(3,2,'T3 com piscina em Loulé','Urbanização Quinta do Romão, Lt 7','8100-273','Loulé','T3',1300.00,'Disponível'),(4,2,'T0 no centro de Albufeira','Rua 5 de Outubro, 30, R/C','8200-109','Albufeira','T0',550.00,'Disponível'),(5,3,'Vivenda com jardim em Tavira','Sítio da Asseca, Caixa Postal 512','8800-118','Tavira','Vivenda',1750.00,'Disponível'),(6,3,'T2 vista ria em Olhão','Avenida 5 de Outubro, 88, 3.º Dto.','8700-304','Olhão','T2',800.00,'Disponível'),(7,4,'T1 na Praia da Rocha','Avenida Tomás Cabreira, 20, 6.º','8500-802','Portimão','T1',900.00,'Disponível'),(8,4,'T3 familiar em Portimão','Rua Júdice Fialho, 14, 2.º','8500-555','Portimão','T3',1000.00,'Disponível'),(9,5,'T2 no centro histórico de Lagos','Rua Cândido dos Reis, 61, 1.º','8600-681','Lagos','T2',950.00,'Disponível'),(10,5,'T4 com terraço em Lagos','Rua da Atalaia, 3','8600-315','Lagos','T4',1600.00,'Disponível'),(11,6,'T1 económico em Quarteira','Rua Vasco da Gama, 9, 4.º','8125-251','Quarteira','T1',600.00,'Em manutenção'),(12,6,'Vivenda T3 em Vilamoura','Rua do Golfe, 22','8125-406','Vilamoura','Vivenda',2200.00,'Disponível');
/*!40000 ALTER TABLE `imovel` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_imovel_ai_historico` AFTER INSERT ON `imovel` FOR EACH ROW BEGIN
  INSERT INTO historico_preco (id_imovel, preco_anunciado, data_inicio, data_fim)
  VALUES (NEW.id_imovel, NEW.preco_anunciado, CURRENT_DATE, NULL);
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
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_imovel_au_historico` AFTER UPDATE ON `imovel` FOR EACH ROW BEGIN
  IF NEW.preco_anunciado <> OLD.preco_anunciado THEN
    UPDATE historico_preco
       SET data_fim = CURRENT_DATE
     WHERE id_imovel = NEW.id_imovel
       AND data_fim IS NULL;
    INSERT INTO historico_preco (id_imovel, preco_anunciado, data_inicio, data_fim)
    VALUES (NEW.id_imovel, NEW.preco_anunciado, CURRENT_DATE, NULL);
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `imovel_comodidade`
--

DROP TABLE IF EXISTS `imovel_comodidade`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `imovel_comodidade` (
  `id_imovel` int unsigned NOT NULL,
  `id_comodidade` int unsigned NOT NULL,
  PRIMARY KEY (`id_imovel`,`id_comodidade`),
  KEY `fk_imcom_comodidade` (`id_comodidade`),
  CONSTRAINT `fk_imcom_comodidade` FOREIGN KEY (`id_comodidade`) REFERENCES `comodidade` (`id_comodidade`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_imcom_imovel` FOREIGN KEY (`id_imovel`) REFERENCES `imovel` (`id_imovel`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `imovel_comodidade`
--

LOCK TABLES `imovel_comodidade` WRITE;
/*!40000 ALTER TABLE `imovel_comodidade` DISABLE KEYS */;
INSERT INTO `imovel_comodidade` VALUES (1,1),(2,1),(3,1),(4,1),(5,1),(6,1),(7,1),(8,1),(9,1),(10,1),(11,1),(12,1),(1,2),(3,2),(5,2),(7,2),(10,2),(12,2),(3,3),(5,3),(12,3),(3,4),(5,4),(8,4),(10,4),(12,4),(3,5),(6,5),(7,5),(10,5),(12,5),(1,6),(6,6),(8,6),(10,6),(1,7),(2,7),(4,7),(9,7),(7,8),(8,8),(11,8),(3,9),(5,9),(12,9),(6,10),(7,10),(12,10);
/*!40000 ALTER TABLE `imovel_comodidade` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `imputacao_pagamento`
--

DROP TABLE IF EXISTS `imputacao_pagamento`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `imputacao_pagamento` (
  `id_pagamento` int unsigned NOT NULL,
  `id_obrigacao` int unsigned NOT NULL,
  `valor_imputado` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id_pagamento`,`id_obrigacao`),
  KEY `fk_imput_obrigacao` (`id_obrigacao`),
  CONSTRAINT `fk_imput_obrigacao` FOREIGN KEY (`id_obrigacao`) REFERENCES `obrigacao` (`id_obrigacao`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_imput_pagamento` FOREIGN KEY (`id_pagamento`) REFERENCES `pagamento` (`id_pagamento`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `ck_imput_valor` CHECK ((`valor_imputado` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `imputacao_pagamento`
--

LOCK TABLES `imputacao_pagamento` WRITE;
/*!40000 ALTER TABLE `imputacao_pagamento` DISABLE KEYS */;
INSERT INTO `imputacao_pagamento` VALUES (1,1,850.00),(2,2,850.00),(3,3,850.00),(4,14,650.00),(5,15,650.00),(6,4,850.00),(7,16,650.00),(8,5,850.00),(9,17,650.00),(10,6,850.00),(11,18,650.00),(12,7,850.00),(13,19,650.00),(14,8,850.00),(15,20,650.00),(16,9,850.00),(17,60,1750.00),(18,61,1750.00),(19,10,850.00),(20,21,700.00),(21,22,700.00),(22,62,1750.00),(23,11,850.00),(24,23,700.00),(25,63,1750.00),(26,12,850.00),(27,24,700.00),(28,64,1750.00),(29,13,850.00),(30,25,700.00),(31,34,1300.00),(32,35,1300.00),(33,65,1750.00),(34,26,700.00),(35,36,1300.00),(36,66,1750.00),(37,80,900.00),(38,27,700.00),(39,37,1300.00),(40,81,900.00),(41,92,1800.00),(42,28,700.00),(43,38,1300.00),(44,82,900.00),(45,93,1800.00),(46,29,700.00),(47,39,1300.00),(48,83,900.00),(49,94,1800.00),(50,30,700.00),(51,40,1300.00),(52,47,550.00),(53,48,550.00),(54,84,900.00),(55,95,1800.00),(56,31,700.00),(57,41,1300.00),(58,49,550.00),(59,85,900.00),(60,96,1800.00),(61,32,700.00),(62,42,1300.00),(63,50,550.00),(64,86,900.00),(65,97,1800.00),(66,33,700.00),(67,43,1300.00),(68,51,550.00),(69,87,900.00),(70,67,800.00),(71,68,800.00),(72,44,1300.00),(73,52,300.00),(74,88,900.00),(75,69,800.00),(76,45,1300.00),(77,89,900.00),(78,70,800.00),(79,46,1300.00),(80,90,900.00),(81,71,800.00),(81,72,800.00);
/*!40000 ALTER TABLE `imputacao_pagamento` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_imputacao_bi` BEFORE INSERT ON `imputacao_pagamento` FOR EACH ROW BEGIN
  CALL sp_validar_imputacao(NEW.id_pagamento, NEW.id_obrigacao, NEW.valor_imputado, NULL, NULL);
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
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_imputacao_bu` BEFORE UPDATE ON `imputacao_pagamento` FOR EACH ROW BEGIN
  CALL sp_validar_imputacao(NEW.id_pagamento, NEW.id_obrigacao, NEW.valor_imputado,
                            OLD.id_pagamento, OLD.id_obrigacao);
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `inquilino`
--

DROP TABLE IF EXISTS `inquilino`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `inquilino` (
  `id_inquilino` int unsigned NOT NULL AUTO_INCREMENT,
  `nif` char(9) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nome` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `telefone` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `data_registo` date NOT NULL DEFAULT (curdate()),
  PRIMARY KEY (`id_inquilino`),
  UNIQUE KEY `uq_inquilino_nif` (`nif`),
  UNIQUE KEY `uq_inquilino_email` (`email`),
  CONSTRAINT `ck_inquilino_email` CHECK ((`email` like _utf8mb4'%_@_%._%')),
  CONSTRAINT `ck_inquilino_nif` CHECK (regexp_like(`nif`,_utf8mb4'^[0-9]{9}$'))
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inquilino`
--

LOCK TABLES `inquilino` WRITE;
/*!40000 ALTER TABLE `inquilino` DISABLE KEYS */;
INSERT INTO `inquilino` VALUES (1,'201234567','Rui Miguel Santos','rui.santos@mail.pt','921234567','2025-01-05'),(2,'202345678','Beatriz Lopes','beatriz.lopes@mail.pt','922345678','2025-02-10'),(3,'203456789','Tiago Almeida','tiago.almeida@mail.pt','923456789','2025-08-20'),(4,'204567890','Inês Carvalho','ines.carvalho@mail.pt','924567890','2025-11-02'),(5,'205678901','Diogo Ferreira','diogo.ferreira@mail.pt','925678901','2025-11-02'),(6,'206789012','Mariana Ribeiro','mariana.ribeiro@mail.pt','926789012','2026-04-18'),(7,'207890123','Pedro Nunes','pedro.nunes@mail.pt','927890123','2025-07-30'),(8,'208901234','Catarina Sousa','catarina.sousa@mail.pt','928901234','2026-08-01'),(9,'209012345','Lucas Oliveira','lucas.oliveira@mail.pt','929012345','2026-10-12'),(10,'210123456','Joana Rodrigues','joana.rodrigues@mail.pt','930123456','2026-10-01'),(11,'211234567','Miguel Teixeira','miguel.teixeira@mail.pt','931234567','2026-11-20'),(12,'212345678','Emma Schneider','emma.schneider@mail.de','+4915112345678','2026-12-01');
/*!40000 ALTER TABLE `inquilino` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `obrigacao`
--

DROP TABLE IF EXISTS `obrigacao`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `obrigacao` (
  `id_obrigacao` int unsigned NOT NULL AUTO_INCREMENT,
  `id_contrato` int unsigned NOT NULL,
  `tipo` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `data_vencimento` date NOT NULL,
  `valor_devido` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id_obrigacao`),
  KEY `fk_obrigacao_contrato` (`id_contrato`),
  KEY `ix_obrigacao_venc` (`data_vencimento`),
  CONSTRAINT `fk_obrigacao_contrato` FOREIGN KEY (`id_contrato`) REFERENCES `contrato` (`id_contrato`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `ck_obrigacao_tipo` CHECK ((`tipo` in (_utf8mb4'Renda',_utf8mb4'Caução',_utf8mb4'Outro'))),
  CONSTRAINT `ck_obrigacao_valor` CHECK ((`valor_devido` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=98 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `obrigacao`
--

LOCK TABLES `obrigacao` WRITE;
/*!40000 ALTER TABLE `obrigacao` DISABLE KEYS */;
INSERT INTO `obrigacao` VALUES (1,1,'Caução','2025-02-01',850.00),(2,1,'Renda','2025-02-01',850.00),(3,1,'Renda','2025-03-01',850.00),(4,1,'Renda','2025-04-01',850.00),(5,1,'Renda','2025-05-01',850.00),(6,1,'Renda','2025-06-01',850.00),(7,1,'Renda','2025-07-01',850.00),(8,1,'Renda','2025-08-01',850.00),(9,1,'Renda','2025-09-01',850.00),(10,1,'Renda','2025-10-01',850.00),(11,1,'Renda','2025-11-01',850.00),(12,1,'Renda','2025-12-01',850.00),(13,1,'Renda','2026-01-01',850.00),(14,2,'Caução','2025-03-01',650.00),(15,2,'Renda','2025-03-01',650.00),(16,2,'Renda','2025-04-01',650.00),(17,2,'Renda','2025-05-01',650.00),(18,2,'Renda','2025-06-01',650.00),(19,2,'Renda','2025-07-01',650.00),(20,2,'Renda','2025-08-01',650.00),(21,3,'Caução','2025-10-01',700.00),(22,3,'Renda','2025-10-01',700.00),(23,3,'Renda','2025-11-01',700.00),(24,3,'Renda','2025-12-01',700.00),(25,3,'Renda','2026-01-01',700.00),(26,3,'Renda','2026-02-01',700.00),(27,3,'Renda','2026-03-01',700.00),(28,3,'Renda','2026-04-01',700.00),(29,3,'Renda','2026-05-01',700.00),(30,3,'Renda','2026-06-01',700.00),(31,3,'Renda','2026-07-01',700.00),(32,3,'Renda','2026-08-01',700.00),(33,3,'Renda','2026-09-01',700.00),(34,4,'Caução','2026-01-01',1300.00),(35,4,'Renda','2026-01-01',1300.00),(36,4,'Renda','2026-02-01',1300.00),(37,4,'Renda','2026-03-01',1300.00),(38,4,'Renda','2026-04-01',1300.00),(39,4,'Renda','2026-05-01',1300.00),(40,4,'Renda','2026-06-01',1300.00),(41,4,'Renda','2026-07-01',1300.00),(42,4,'Renda','2026-08-01',1300.00),(43,4,'Renda','2026-09-01',1300.00),(44,4,'Renda','2026-10-01',1300.00),(45,4,'Renda','2026-11-01',1300.00),(46,4,'Renda','2026-12-01',1300.00),(47,5,'Caução','2026-06-01',550.00),(48,5,'Renda','2026-06-01',550.00),(49,5,'Renda','2026-07-01',550.00),(50,5,'Renda','2026-08-01',550.00),(51,5,'Renda','2026-09-01',550.00),(52,5,'Renda','2026-10-01',550.00),(53,5,'Renda','2026-11-01',550.00),(54,5,'Renda','2026-12-01',550.00),(55,5,'Renda','2027-01-01',550.00),(56,5,'Renda','2027-02-01',550.00),(57,5,'Renda','2027-03-01',550.00),(58,5,'Renda','2027-04-01',550.00),(59,5,'Renda','2027-05-01',550.00),(60,6,'Caução','2025-09-01',1750.00),(61,6,'Renda','2025-09-01',1750.00),(62,6,'Renda','2025-10-01',1750.00),(63,6,'Renda','2025-11-01',1750.00),(64,6,'Renda','2025-12-01',1750.00),(65,6,'Renda','2026-01-01',1750.00),(66,6,'Renda','2026-02-01',1750.00),(67,7,'Caução','2026-09-15',800.00),(68,7,'Renda','2026-09-15',800.00),(69,7,'Renda','2026-10-15',800.00),(70,7,'Renda','2026-11-15',800.00),(71,7,'Renda','2026-12-15',800.00),(72,7,'Renda','2027-01-15',800.00),(73,7,'Renda','2027-02-15',800.00),(74,7,'Renda','2027-03-15',800.00),(75,7,'Renda','2027-04-15',800.00),(76,7,'Renda','2027-05-15',800.00),(77,7,'Renda','2027-06-15',800.00),(78,7,'Renda','2027-07-15',800.00),(79,7,'Renda','2027-08-15',800.00),(80,1,'Renda','2026-02-01',900.00),(81,1,'Renda','2026-03-01',900.00),(82,1,'Renda','2026-04-01',900.00),(83,1,'Renda','2026-05-01',900.00),(84,1,'Renda','2026-06-01',900.00),(85,1,'Renda','2026-07-01',900.00),(86,1,'Renda','2026-08-01',900.00),(87,1,'Renda','2026-09-01',900.00),(88,1,'Renda','2026-10-01',900.00),(89,1,'Renda','2026-11-01',900.00),(90,1,'Renda','2026-12-01',900.00),(91,1,'Renda','2027-01-01',900.00),(92,6,'Renda','2026-03-01',1800.00),(93,6,'Renda','2026-04-01',1800.00),(94,6,'Renda','2026-05-01',1800.00),(95,6,'Renda','2026-06-01',1800.00),(96,6,'Renda','2026-07-01',1800.00),(97,6,'Renda','2026-08-01',1800.00);
/*!40000 ALTER TABLE `obrigacao` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pagamento`
--

DROP TABLE IF EXISTS `pagamento`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pagamento` (
  `id_pagamento` int unsigned NOT NULL AUTO_INCREMENT,
  `id_inquilino` int unsigned NOT NULL,
  `data_pagamento` date NOT NULL DEFAULT (curdate()),
  `valor` decimal(10,2) NOT NULL,
  `metodo` varchar(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id_pagamento`),
  KEY `fk_pagamento_inquilino` (`id_inquilino`),
  KEY `ix_pagamento_data` (`data_pagamento`),
  CONSTRAINT `fk_pagamento_inquilino` FOREIGN KEY (`id_inquilino`) REFERENCES `inquilino` (`id_inquilino`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `ck_pagamento_metodo` CHECK ((`metodo` in (_utf8mb4'Transferência',_utf8mb4'MB Way',_utf8mb4'Numerário',_utf8mb4'Cartão'))),
  CONSTRAINT `ck_pagamento_valor` CHECK ((`valor` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=82 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pagamento`
--

LOCK TABLES `pagamento` WRITE;
/*!40000 ALTER TABLE `pagamento` DISABLE KEYS */;
INSERT INTO `pagamento` VALUES (1,1,'2025-02-04',850.00,'MB Way'),(2,1,'2025-02-04',850.00,'Numerário'),(3,1,'2025-03-04',850.00,'Cartão'),(4,2,'2025-03-04',650.00,'Transferência'),(5,2,'2025-03-04',650.00,'MB Way'),(6,1,'2025-04-04',850.00,'Numerário'),(7,2,'2025-04-04',650.00,'Cartão'),(8,1,'2025-05-04',850.00,'Transferência'),(9,2,'2025-05-04',650.00,'MB Way'),(10,1,'2025-06-04',850.00,'Numerário'),(11,2,'2025-06-04',650.00,'Cartão'),(12,1,'2025-07-04',850.00,'Transferência'),(13,2,'2025-07-04',650.00,'MB Way'),(14,1,'2025-08-04',850.00,'Numerário'),(15,2,'2025-08-04',650.00,'Cartão'),(16,1,'2025-09-04',850.00,'Transferência'),(17,7,'2025-09-04',1750.00,'MB Way'),(18,7,'2025-09-04',1750.00,'Numerário'),(19,1,'2025-10-04',850.00,'Cartão'),(20,3,'2025-10-04',700.00,'Transferência'),(21,3,'2025-10-04',700.00,'MB Way'),(22,7,'2025-10-04',1750.00,'Numerário'),(23,1,'2025-11-04',850.00,'Cartão'),(24,3,'2025-11-04',700.00,'Transferência'),(25,7,'2025-11-04',1750.00,'MB Way'),(26,1,'2025-12-04',850.00,'Numerário'),(27,3,'2025-12-04',700.00,'Cartão'),(28,7,'2025-12-04',1750.00,'Transferência'),(29,1,'2026-01-04',850.00,'MB Way'),(30,3,'2026-01-04',700.00,'Numerário'),(31,4,'2026-01-04',1300.00,'Cartão'),(32,4,'2026-01-04',1300.00,'Transferência'),(33,7,'2026-01-04',1750.00,'MB Way'),(34,3,'2026-02-04',700.00,'Numerário'),(35,4,'2026-02-04',1300.00,'Cartão'),(36,7,'2026-02-04',1750.00,'Transferência'),(37,1,'2026-02-04',900.00,'MB Way'),(38,3,'2026-03-04',700.00,'Numerário'),(39,4,'2026-03-04',1300.00,'Cartão'),(40,1,'2026-03-04',900.00,'Transferência'),(41,7,'2026-03-04',1800.00,'MB Way'),(42,3,'2026-04-04',700.00,'Numerário'),(43,4,'2026-04-04',1300.00,'Cartão'),(44,1,'2026-04-04',900.00,'Transferência'),(45,7,'2026-04-04',1800.00,'MB Way'),(46,3,'2026-05-04',700.00,'Numerário'),(47,4,'2026-05-04',1300.00,'Cartão'),(48,1,'2026-05-04',900.00,'Transferência'),(49,7,'2026-05-04',1800.00,'MB Way'),(50,3,'2026-06-04',700.00,'Numerário'),(51,4,'2026-06-04',1300.00,'Cartão'),(52,6,'2026-06-04',550.00,'Transferência'),(53,6,'2026-06-04',550.00,'MB Way'),(54,1,'2026-06-04',900.00,'Numerário'),(55,7,'2026-06-04',1800.00,'Cartão'),(56,3,'2026-07-04',700.00,'Transferência'),(57,4,'2026-07-04',1300.00,'MB Way'),(58,6,'2026-07-04',550.00,'Numerário'),(59,1,'2026-07-04',900.00,'Cartão'),(60,7,'2026-07-04',1800.00,'Transferência'),(61,3,'2026-08-04',700.00,'MB Way'),(62,4,'2026-08-04',1300.00,'Numerário'),(63,6,'2026-08-04',550.00,'Cartão'),(64,1,'2026-08-04',900.00,'Transferência'),(65,7,'2026-08-04',1800.00,'MB Way'),(66,3,'2026-09-04',700.00,'Numerário'),(67,4,'2026-09-04',1300.00,'Cartão'),(68,6,'2026-09-04',550.00,'Transferência'),(69,1,'2026-09-04',900.00,'MB Way'),(70,8,'2026-09-18',800.00,'Numerário'),(71,8,'2026-09-18',800.00,'Cartão'),(72,4,'2026-10-04',1300.00,'Transferência'),(73,6,'2026-10-20',300.00,'MB Way'),(74,1,'2026-10-04',900.00,'Numerário'),(75,8,'2026-10-18',800.00,'Cartão'),(76,4,'2026-11-04',1300.00,'Transferência'),(77,1,'2026-11-04',900.00,'Numerário'),(78,8,'2026-11-18',800.00,'Cartão'),(79,4,'2026-12-04',1300.00,'Transferência'),(80,1,'2026-12-04',900.00,'Numerário'),(81,8,'2026-12-10',1600.00,'Transferência');
/*!40000 ALTER TABLE `pagamento` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_pagamento_bu` BEFORE UPDATE ON `pagamento` FOR EACH ROW BEGIN
  IF NEW.valor < (SELECT COALESCE(SUM(valor_imputado), 0)
                    FROM imputacao_pagamento WHERE id_pagamento = OLD.id_pagamento) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O valor do pagamento é inferior ao total já imputado.';
  END IF;
  IF NEW.id_inquilino <> OLD.id_inquilino AND EXISTS (
       SELECT 1 FROM imputacao_pagamento WHERE id_pagamento = OLD.id_pagamento) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Não é possível mudar o inquilino de um pagamento já imputado.';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `proprietario`
--

DROP TABLE IF EXISTS `proprietario`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `proprietario` (
  `id_proprietario` int unsigned NOT NULL AUTO_INCREMENT,
  `nif` char(9) COLLATE utf8mb4_unicode_ci NOT NULL,
  `nome` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `telefone` varchar(20) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `data_registo` date NOT NULL DEFAULT (curdate()),
  PRIMARY KEY (`id_proprietario`),
  UNIQUE KEY `uq_proprietario_nif` (`nif`),
  UNIQUE KEY `uq_proprietario_email` (`email`),
  CONSTRAINT `ck_proprietario_email` CHECK ((`email` like _utf8mb4'%_@_%._%')),
  CONSTRAINT `ck_proprietario_nif` CHECK (regexp_like(`nif`,_utf8mb4'^[0-9]{9}$'))
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `proprietario`
--

LOCK TABLES `proprietario` WRITE;
/*!40000 ALTER TABLE `proprietario` DISABLE KEYS */;
INSERT INTO `proprietario` VALUES (1,'213456789','Maria Fernanda Costa','maria.costa@mail.pt','912345678','2024-05-10'),(2,'224567890','João Pedro Martins','jp.martins@mail.pt','913456789','2024-05-22'),(3,'235678901','Ana Rita Gonçalves','ana.goncalves@mail.pt','914567890','2024-06-03'),(4,'246789012','Carlos Alberto Mendes','carlos.mendes@mail.pt','915678901','2024-07-15'),(5,'257890123','Algarve Rentals, Lda.','geral@algarverentals.pt','289123456','2024-09-01'),(6,'268901234','Sofia Isabel Pires','sofia.pires@mail.pt','916789012','2025-01-20');
/*!40000 ALTER TABLE `proprietario` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `renovacao_contrato`
--

DROP TABLE IF EXISTS `renovacao_contrato`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `renovacao_contrato` (
  `id_contrato` int unsigned NOT NULL,
  `num_renovacao` tinyint unsigned NOT NULL,
  `data_inicio` date NOT NULL,
  `data_fim` date NOT NULL,
  `valor_acordado` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id_contrato`,`num_renovacao`),
  CONSTRAINT `fk_renovacao_contrato` FOREIGN KEY (`id_contrato`) REFERENCES `contrato` (`id_contrato`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `ck_renovacao_datas` CHECK ((`data_fim` > `data_inicio`)),
  CONSTRAINT `ck_renovacao_num` CHECK ((`num_renovacao` >= 1)),
  CONSTRAINT `ck_renovacao_valor` CHECK ((`valor_acordado` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `renovacao_contrato`
--

LOCK TABLES `renovacao_contrato` WRITE;
/*!40000 ALTER TABLE `renovacao_contrato` DISABLE KEYS */;
INSERT INTO `renovacao_contrato` VALUES (1,1,'2026-02-01','2027-02-01',900.00),(6,1,'2026-03-01','2026-09-01',1800.00);
/*!40000 ALTER TABLE `renovacao_contrato` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_renovacao_bi` BEFORE INSERT ON `renovacao_contrato` FOR EACH ROW BEGIN
  DECLARE v_fim_anterior DATE;
  DECLARE v_num_esperado INT;

  SELECT COUNT(*) + 1 INTO v_num_esperado
    FROM renovacao_contrato WHERE id_contrato = NEW.id_contrato;
  IF NEW.num_renovacao <> v_num_esperado THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O número da renovação tem de ser o seguinte na sequência.';
  END IF;

  SELECT COALESCE(
           (SELECT MAX(data_fim) FROM renovacao_contrato WHERE id_contrato = NEW.id_contrato),
           (SELECT data_fim FROM contrato WHERE id_contrato = NEW.id_contrato))
    INTO v_fim_anterior;
  IF NEW.data_inicio <> v_fim_anterior THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'A renovação tem de começar na data de fim do período anterior.';
  END IF;

  
  IF fn_imovel_ocupado((SELECT r.id_imovel FROM contrato c JOIN reserva r ON r.id_reserva = c.id_reserva
                         WHERE c.id_contrato = NEW.id_contrato),
                       NEW.data_inicio, NEW.data_fim,
                       (SELECT id_reserva FROM contrato WHERE id_contrato = NEW.id_contrato)) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O período da renovação colide com outra reserva ou contrato do imóvel.';
  END IF;

  IF (SELECT estado_contrato FROM contrato WHERE id_contrato = NEW.id_contrato) = 'Cancelado' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Não é possível renovar um contrato cancelado.';
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `reserva`
--

DROP TABLE IF EXISTS `reserva`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `reserva` (
  `id_reserva` int unsigned NOT NULL AUTO_INCREMENT,
  `id_imovel` int unsigned NOT NULL,
  `id_inquilino` int unsigned NOT NULL,
  `data_solicitacao` date NOT NULL DEFAULT (curdate()),
  `data_check_in` date NOT NULL,
  `data_check_out` date NOT NULL,
  `preco_acordado` decimal(10,2) DEFAULT NULL,
  `estado_reserva` varchar(12) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Pendente',
  PRIMARY KEY (`id_reserva`),
  KEY `fk_reserva_inquilino` (`id_inquilino`),
  KEY `ix_reserva_periodo` (`id_imovel`,`data_check_in`,`data_check_out`),
  CONSTRAINT `fk_reserva_imovel` FOREIGN KEY (`id_imovel`) REFERENCES `imovel` (`id_imovel`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_reserva_inquilino` FOREIGN KEY (`id_inquilino`) REFERENCES `inquilino` (`id_inquilino`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `ck_reserva_datas` CHECK ((`data_check_out` > `data_check_in`)),
  CONSTRAINT `ck_reserva_estado` CHECK ((`estado_reserva` in (_utf8mb4'Pendente',_utf8mb4'Aceite',_utf8mb4'Rejeitada',_utf8mb4'Cancelada'))),
  CONSTRAINT `ck_reserva_pedido` CHECK ((`data_solicitacao` <= `data_check_in`)),
  CONSTRAINT `ck_reserva_preco` CHECK (((`preco_acordado` is null) or (`preco_acordado` > 0)))
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reserva`
--

LOCK TABLES `reserva` WRITE;
/*!40000 ALTER TABLE `reserva` DISABLE KEYS */;
INSERT INTO `reserva` VALUES (1,1,1,'2025-01-10','2025-02-01','2026-02-01',850.00,'Aceite'),(2,2,2,'2025-02-15','2025-03-01','2025-09-01',650.00,'Aceite'),(3,2,3,'2025-08-25','2025-10-01','2026-10-01',700.00,'Aceite'),(4,3,4,'2025-11-05','2026-01-01','2027-01-01',1300.00,'Aceite'),(5,4,6,'2026-04-20','2026-06-01','2027-06-01',550.00,'Aceite'),(6,5,7,'2025-08-01','2025-09-01','2026-03-01',1750.00,'Aceite'),(7,6,8,'2026-08-05','2026-09-15','2027-09-15',800.00,'Aceite'),(8,7,1,'2026-05-02','2026-07-01','2026-08-01',900.00,'Rejeitada'),(9,8,9,'2026-10-15','2027-01-01','2027-07-01',1000.00,'Pendente'),(10,9,10,'2026-10-02','2026-11-01','2026-12-01',950.00,'Cancelada'),(11,7,11,'2026-11-25','2027-02-01','2027-08-01',900.00,'Aceite'),(12,10,12,'2026-12-02','2027-03-01','2028-03-01',1600.00,'Pendente'),(13,1,5,'2025-11-03','2025-12-01','2026-01-01',850.00,'Rejeitada');
/*!40000 ALTER TABLE `reserva` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_reserva_bi` BEFORE INSERT ON `reserva` FOR EACH ROW BEGIN
  DECLARE v_estado_imovel VARCHAR(20);

  SELECT estado INTO v_estado_imovel FROM imovel WHERE id_imovel = NEW.id_imovel;
  IF NEW.estado_reserva IN ('Pendente','Aceite') AND v_estado_imovel <> 'Disponível' THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O imóvel não está disponível (em manutenção ou inativo).';
  END IF;

  
  IF NEW.preco_acordado IS NULL THEN
    SET NEW.preco_acordado = (SELECT preco_anunciado FROM imovel WHERE id_imovel = NEW.id_imovel);
  END IF;

  IF NEW.estado_reserva IN ('Pendente','Aceite') THEN
    IF fn_imovel_ocupado(NEW.id_imovel, NEW.data_check_in, NEW.data_check_out, 0) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Sobreposição de datas com outra reserva ou contrato deste imóvel.';
    END IF;
    IF EXISTS (SELECT 1 FROM bloqueio_disponibilidade b
                WHERE b.id_imovel = NEW.id_imovel
                  AND NEW.data_check_in  <= b.data_fim
                  AND NEW.data_check_out >  b.data_inicio) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'As datas coincidem com um período de bloqueio do imóvel.';
    END IF;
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
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_reserva_bu` BEFORE UPDATE ON `reserva` FOR EACH ROW BEGIN
  
  IF EXISTS (SELECT 1 FROM contrato c WHERE c.id_reserva = OLD.id_reserva) AND
     (NEW.estado_reserva <> OLD.estado_reserva OR NEW.id_imovel <> OLD.id_imovel OR
      NEW.id_inquilino <> OLD.id_inquilino OR NEW.data_check_in <> OLD.data_check_in OR
      NEW.data_check_out <> OLD.data_check_out OR NEW.preco_acordado <> OLD.preco_acordado) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Esta reserva já originou um contrato e não pode ser alterada.';
  END IF;

  IF NEW.estado_reserva IN ('Pendente','Aceite') THEN
    IF fn_imovel_ocupado(NEW.id_imovel, NEW.data_check_in, NEW.data_check_out, NEW.id_reserva) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Sobreposição de datas com outra reserva ou contrato deste imóvel.';
    END IF;
    IF EXISTS (SELECT 1 FROM bloqueio_disponibilidade b
                WHERE b.id_imovel = NEW.id_imovel
                  AND NEW.data_check_in  <= b.data_fim
                  AND NEW.data_check_out >  b.data_inicio) THEN
      SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'As datas coincidem com um período de bloqueio do imóvel.';
    END IF;
  END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Temporary view structure for view `v_contratos`
--

DROP TABLE IF EXISTS `v_contratos`;
/*!50001 DROP VIEW IF EXISTS `v_contratos`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_contratos` AS SELECT 
 1 AS `id_contrato`,
 1 AS `id_reserva`,
 1 AS `data_inicio`,
 1 AS `data_fim_inicial`,
 1 AS `data_fim_atual`,
 1 AS `valor_inicial`,
 1 AS `valor_atual`,
 1 AS `num_renovacoes`,
 1 AS `estado_contrato`,
 1 AS `id_imovel`,
 1 AS `imovel`,
 1 AS `tipologia`,
 1 AS `localidade`,
 1 AS `id_titular`,
 1 AS `titular`,
 1 AS `num_intervenientes`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_extrato_inquilino`
--

DROP TABLE IF EXISTS `v_extrato_inquilino`;
/*!50001 DROP VIEW IF EXISTS `v_extrato_inquilino`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_extrato_inquilino` AS SELECT 
 1 AS `id_inquilino`,
 1 AS `nome`,
 1 AS `nif`,
 1 AS `total_devido`,
 1 AS `total_vencido`,
 1 AS `total_pago`,
 1 AS `total_em_atraso`,
 1 AS `saldo`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_imoveis`
--

DROP TABLE IF EXISTS `v_imoveis`;
/*!50001 DROP VIEW IF EXISTS `v_imoveis`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_imoveis` AS SELECT 
 1 AS `id_imovel`,
 1 AS `titulo`,
 1 AS `morada`,
 1 AS `codigo_postal`,
 1 AS `localidade`,
 1 AS `tipologia`,
 1 AS `preco_anunciado`,
 1 AS `estado`,
 1 AS `id_proprietario`,
 1 AS `proprietario`,
 1 AS `comodidades`,
 1 AS `ocupado_hoje`,
 1 AS `bloqueado_hoje`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_imoveis_disponiveis`
--

DROP TABLE IF EXISTS `v_imoveis_disponiveis`;
/*!50001 DROP VIEW IF EXISTS `v_imoveis_disponiveis`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_imoveis_disponiveis` AS SELECT 
 1 AS `id_imovel`,
 1 AS `titulo`,
 1 AS `localidade`,
 1 AS `tipologia`,
 1 AS `preco_anunciado`,
 1 AS `proprietario`,
 1 AS `comodidades`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_obrigacoes`
--

DROP TABLE IF EXISTS `v_obrigacoes`;
/*!50001 DROP VIEW IF EXISTS `v_obrigacoes`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_obrigacoes` AS SELECT 
 1 AS `id_obrigacao`,
 1 AS `id_contrato`,
 1 AS `tipo`,
 1 AS `data_vencimento`,
 1 AS `valor_devido`,
 1 AS `valor_pago`,
 1 AS `valor_em_divida`,
 1 AS `estado`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_pagamentos`
--

DROP TABLE IF EXISTS `v_pagamentos`;
/*!50001 DROP VIEW IF EXISTS `v_pagamentos`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_pagamentos` AS SELECT 
 1 AS `id_pagamento`,
 1 AS `data_pagamento`,
 1 AS `valor`,
 1 AS `metodo`,
 1 AS `id_inquilino`,
 1 AS `inquilino`,
 1 AS `valor_imputado`,
 1 AS `por_imputar`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `v_reservas`
--

DROP TABLE IF EXISTS `v_reservas`;
/*!50001 DROP VIEW IF EXISTS `v_reservas`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `v_reservas` AS SELECT 
 1 AS `id_reserva`,
 1 AS `data_solicitacao`,
 1 AS `data_check_in`,
 1 AS `data_check_out`,
 1 AS `noites`,
 1 AS `preco_acordado`,
 1 AS `custo_total`,
 1 AS `estado_reserva`,
 1 AS `id_imovel`,
 1 AS `imovel`,
 1 AS `tipologia`,
 1 AS `id_inquilino`,
 1 AS `inquilino`,
 1 AS `id_contrato`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'myairbnb'
--
/*!50106 SET @save_time_zone= @@TIME_ZONE */ ;
/*!50106 DROP EVENT IF EXISTS `ev_atualizar_estados` */;
DELIMITER ;;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;;
/*!50003 SET character_set_client  = utf8mb4 */ ;;
/*!50003 SET character_set_results = utf8mb4 */ ;;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;;
/*!50003 SET @saved_time_zone      = @@time_zone */ ;;
/*!50003 SET time_zone             = 'SYSTEM' */ ;;
/*!50106 CREATE*/ /*!50117 DEFINER=`root`@`localhost`*/ /*!50106 EVENT `ev_atualizar_estados` ON SCHEDULE EVERY 1 DAY STARTS '2026-12-13 01:00:00' ON COMPLETION NOT PRESERVE ENABLE DO CALL sp_atualizar_estados() */ ;;
/*!50003 SET time_zone             = @saved_time_zone */ ;;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;;
/*!50003 SET character_set_client  = @saved_cs_client */ ;;
/*!50003 SET character_set_results = @saved_cs_results */ ;;
/*!50003 SET collation_connection  = @saved_col_connection */ ;;
DELIMITER ;
/*!50106 SET TIME_ZONE= @save_time_zone */ ;

--
-- Dumping routines for database 'myairbnb'
--
/*!50003 DROP FUNCTION IF EXISTS `fn_fim_contrato` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_fim_contrato`(p_contrato INT UNSIGNED) RETURNS date
    READS SQL DATA
BEGIN
  RETURN COALESCE(
    (SELECT MAX(data_fim) FROM renovacao_contrato WHERE id_contrato = p_contrato),
    (SELECT data_fim FROM contrato WHERE id_contrato = p_contrato));
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP FUNCTION IF EXISTS `fn_imovel_ocupado` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `fn_imovel_ocupado`(p_imovel INT UNSIGNED, p_inicio DATE, p_fim DATE,
                                  p_excluir INT UNSIGNED) RETURNS tinyint(1)
    READS SQL DATA
BEGIN
  RETURN EXISTS (SELECT 1 FROM reserva r
                  WHERE r.id_imovel = p_imovel
                    AND r.id_reserva <> p_excluir
                    AND r.estado_reserva IN ('Pendente','Aceite')
                    AND p_inicio < r.data_check_out
                    AND p_fim    > r.data_check_in)
      OR EXISTS (SELECT 1 FROM contrato c
                   JOIN reserva r ON r.id_reserva = c.id_reserva
                  WHERE r.id_imovel = p_imovel
                    AND r.id_reserva <> p_excluir
                    AND c.estado_contrato <> 'Cancelado'
                    AND p_inicio < fn_fim_contrato(c.id_contrato)
                    AND p_fim    > c.data_inicio);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_atualizar_estados` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_atualizar_estados`()
BEGIN
  UPDATE contrato
     SET estado_contrato = 'Terminado'
   WHERE estado_contrato = 'Em vigor'
     AND fn_fim_contrato(id_contrato) < CURRENT_DATE;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_criar_contrato` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_criar_contrato`(IN p_reserva INT UNSIGNED, OUT p_id_contrato INT UNSIGNED)
BEGIN
  DECLARE v_inicio DATE;
  DECLARE v_fim DATE;
  DECLARE v_valor DECIMAL(10,2);
  DECLARE v_inquilino INT UNSIGNED;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
    SELECT data_check_in, data_check_out, preco_acordado, id_inquilino
      INTO v_inicio, v_fim, v_valor, v_inquilino
      FROM reserva WHERE id_reserva = p_reserva
      FOR UPDATE;

    IF v_inicio IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Reserva inexistente.';
    END IF;

    INSERT INTO contrato (id_reserva, data_inicio, data_fim, valor_acordado, estado_contrato)
    VALUES (p_reserva, v_inicio, v_fim, v_valor, 'Em vigor');
    SET p_id_contrato = LAST_INSERT_ID();

    INSERT INTO contrato_inquilino (id_contrato, id_inquilino, papel)
    VALUES (p_id_contrato, v_inquilino, 'Titular');

    INSERT INTO obrigacao (id_contrato, tipo, data_vencimento, valor_devido)
    VALUES (p_id_contrato, 'Caução', v_inicio, v_valor);

    CALL sp_gerar_rendas(p_id_contrato, v_inicio, v_fim, v_valor);
  COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_gerar_rendas` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_gerar_rendas`(
  IN p_contrato INT UNSIGNED, IN p_inicio DATE, IN p_fim DATE, IN p_valor DECIMAL(10,2))
BEGIN
  DECLARE v_data DATE DEFAULT p_inicio;
  DECLARE v_prox DATE;
  WHILE v_data < p_fim DO
    SET v_prox = v_data + INTERVAL 1 MONTH;
    IF v_prox <= p_fim THEN
      INSERT INTO obrigacao (id_contrato, tipo, data_vencimento, valor_devido)
      VALUES (p_contrato, 'Renda', v_data, p_valor);
    ELSE
      INSERT INTO obrigacao (id_contrato, tipo, data_vencimento, valor_devido)
      VALUES (p_contrato, 'Renda', v_data,
              ROUND(p_valor * DATEDIFF(p_fim, v_data) / DATEDIFF(v_prox, v_data), 2));
    END IF;
    SET v_data = v_prox;
  END WHILE;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_registar_pagamento` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_registar_pagamento`(
  IN p_inquilino INT UNSIGNED, IN p_data DATE, IN p_valor DECIMAL(10,2),
  IN p_metodo VARCHAR(15), OUT p_id_pagamento INT UNSIGNED)
BEGIN
  DECLARE v_resto DECIMAL(10,2) DEFAULT p_valor;
  DECLARE v_obr INT UNSIGNED;
  DECLARE v_divida DECIMAL(10,2);
  DECLARE v_fim BOOL DEFAULT FALSE;
  DECLARE cur CURSOR FOR
    SELECT o.id_obrigacao,
           o.valor_devido - COALESCE((SELECT SUM(ip.valor_imputado)
                                        FROM imputacao_pagamento ip
                                       WHERE ip.id_obrigacao = o.id_obrigacao), 0) AS divida
      FROM obrigacao o
      JOIN contrato_inquilino ci ON ci.id_contrato = o.id_contrato
     WHERE ci.id_inquilino = p_inquilino
     HAVING divida > 0
     ORDER BY o.data_vencimento, o.id_obrigacao;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_fim = TRUE;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
    INSERT INTO pagamento (id_inquilino, data_pagamento, valor, metodo)
    VALUES (p_inquilino, COALESCE(p_data, CURRENT_DATE), p_valor, p_metodo);
    SET p_id_pagamento = LAST_INSERT_ID();

    OPEN cur;
    ciclo: LOOP
      FETCH cur INTO v_obr, v_divida;
      IF v_fim OR v_resto <= 0 THEN
        LEAVE ciclo;
      END IF;
      INSERT INTO imputacao_pagamento (id_pagamento, id_obrigacao, valor_imputado)
      VALUES (p_id_pagamento, v_obr, LEAST(v_resto, v_divida));
      SET v_resto = v_resto - LEAST(v_resto, v_divida);
    END LOOP;
    CLOSE cur;
  COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_renovar_contrato` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_renovar_contrato`(
  IN p_contrato INT UNSIGNED, IN p_novo_fim DATE, IN p_novo_valor DECIMAL(10,2))
BEGIN
  DECLARE v_inicio DATE;
  DECLARE v_num INT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
    SET v_inicio = fn_fim_contrato(p_contrato);
    IF v_inicio IS NULL THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Contrato inexistente.';
    END IF;
    SELECT COUNT(*) + 1 INTO v_num FROM renovacao_contrato WHERE id_contrato = p_contrato;

    INSERT INTO renovacao_contrato (id_contrato, num_renovacao, data_inicio, data_fim, valor_acordado)
    VALUES (p_contrato, v_num, v_inicio, p_novo_fim, p_novo_valor);

    
    UPDATE contrato SET estado_contrato = 'Em vigor'
     WHERE id_contrato = p_contrato AND estado_contrato = 'Terminado'
       AND p_novo_fim > CURRENT_DATE;

    CALL sp_gerar_rendas(p_contrato, v_inicio, p_novo_fim, p_novo_valor);
  COMMIT;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sp_validar_imputacao` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_validar_imputacao`(
  IN p_pagamento INT UNSIGNED, IN p_obrigacao INT UNSIGNED,
  IN p_valor DECIMAL(10,2), IN p_pag_antigo INT UNSIGNED, IN p_obr_antiga INT UNSIGNED)
BEGIN
  DECLARE v_valor_pag DECIMAL(10,2);
  DECLARE v_ja_pag    DECIMAL(10,2);
  DECLARE v_devido    DECIMAL(10,2);
  DECLARE v_ja_obr    DECIMAL(10,2);

  SELECT valor INTO v_valor_pag FROM pagamento WHERE id_pagamento = p_pagamento;
  
  SELECT COALESCE(SUM(valor_imputado), 0) INTO v_ja_pag
    FROM imputacao_pagamento
   WHERE id_pagamento = p_pagamento
     AND NOT (id_pagamento <=> p_pag_antigo AND id_obrigacao <=> p_obr_antiga);
  IF v_ja_pag + p_valor > v_valor_pag THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O total imputado excede o valor do pagamento.';
  END IF;

  SELECT valor_devido INTO v_devido FROM obrigacao WHERE id_obrigacao = p_obrigacao;
  SELECT COALESCE(SUM(valor_imputado), 0) INTO v_ja_obr
    FROM imputacao_pagamento
   WHERE id_obrigacao = p_obrigacao
     AND NOT (id_pagamento <=> p_pag_antigo AND id_obrigacao <=> p_obr_antiga);
  IF v_ja_obr + p_valor > v_devido THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O valor imputado excede o valor em dívida da obrigação.';
  END IF;

  IF NOT EXISTS (
       SELECT 1
         FROM pagamento p
         JOIN obrigacao o           ON o.id_obrigacao = p_obrigacao
         JOIN contrato_inquilino ci ON ci.id_contrato = o.id_contrato
                                   AND ci.id_inquilino = p.id_inquilino
        WHERE p.id_pagamento = p_pagamento) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'O inquilino que pagou não é interveniente do contrato desta obrigação.';
  END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Current Database: `myairbnb`
--

USE `myairbnb`;

--
-- Final view structure for view `v_contratos`
--

/*!50001 DROP VIEW IF EXISTS `v_contratos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_contratos` AS select `c`.`id_contrato` AS `id_contrato`,`c`.`id_reserva` AS `id_reserva`,`c`.`data_inicio` AS `data_inicio`,`c`.`data_fim` AS `data_fim_inicial`,`fn_fim_contrato`(`c`.`id_contrato`) AS `data_fim_atual`,`c`.`valor_acordado` AS `valor_inicial`,coalesce((select `rc`.`valor_acordado` from `renovacao_contrato` `rc` where (`rc`.`id_contrato` = `c`.`id_contrato`) order by `rc`.`num_renovacao` desc limit 1),`c`.`valor_acordado`) AS `valor_atual`,(select count(0) from `renovacao_contrato` `rc` where (`rc`.`id_contrato` = `c`.`id_contrato`)) AS `num_renovacoes`,`c`.`estado_contrato` AS `estado_contrato`,`i`.`id_imovel` AS `id_imovel`,`i`.`titulo` AS `imovel`,`i`.`tipologia` AS `tipologia`,`i`.`localidade` AS `localidade`,`q`.`id_inquilino` AS `id_titular`,`q`.`nome` AS `titular`,(select count(0) from `contrato_inquilino` `ci` where (`ci`.`id_contrato` = `c`.`id_contrato`)) AS `num_intervenientes` from ((((`contrato` `c` join `reserva` `r` on((`r`.`id_reserva` = `c`.`id_reserva`))) join `imovel` `i` on((`i`.`id_imovel` = `r`.`id_imovel`))) left join `contrato_inquilino` `t` on(((`t`.`id_contrato` = `c`.`id_contrato`) and (`t`.`papel` = 'Titular')))) left join `inquilino` `q` on((`q`.`id_inquilino` = `t`.`id_inquilino`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_extrato_inquilino`
--

/*!50001 DROP VIEW IF EXISTS `v_extrato_inquilino`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_extrato_inquilino` AS select `q`.`id_inquilino` AS `id_inquilino`,`q`.`nome` AS `nome`,`q`.`nif` AS `nif`,coalesce(`d`.`total_devido`,0) AS `total_devido`,coalesce(`d`.`total_vencido`,0) AS `total_vencido`,coalesce(`p`.`total_pago`,0) AS `total_pago`,coalesce(`d`.`total_em_atraso`,0) AS `total_em_atraso`,(coalesce(`p`.`total_pago`,0) - coalesce(`d`.`total_vencido`,0)) AS `saldo` from ((`inquilino` `q` left join (select `ci`.`id_inquilino` AS `id_inquilino`,sum(`vo`.`valor_devido`) AS `total_devido`,sum((case when (`vo`.`data_vencimento` <= curdate()) then `vo`.`valor_devido` else 0 end)) AS `total_vencido`,sum((case when (`vo`.`estado` = 'Em atraso') then `vo`.`valor_em_divida` else 0 end)) AS `total_em_atraso` from (`v_obrigacoes` `vo` join `contrato_inquilino` `ci` on(((`ci`.`id_contrato` = `vo`.`id_contrato`) and (`ci`.`papel` = 'Titular')))) group by `ci`.`id_inquilino`) `d` on((`d`.`id_inquilino` = `q`.`id_inquilino`))) left join (select `pagamento`.`id_inquilino` AS `id_inquilino`,sum(`pagamento`.`valor`) AS `total_pago` from `pagamento` group by `pagamento`.`id_inquilino`) `p` on((`p`.`id_inquilino` = `q`.`id_inquilino`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_imoveis`
--

/*!50001 DROP VIEW IF EXISTS `v_imoveis`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_imoveis` AS select `i`.`id_imovel` AS `id_imovel`,`i`.`titulo` AS `titulo`,`i`.`morada` AS `morada`,`i`.`codigo_postal` AS `codigo_postal`,`i`.`localidade` AS `localidade`,`i`.`tipologia` AS `tipologia`,`i`.`preco_anunciado` AS `preco_anunciado`,`i`.`estado` AS `estado`,`p`.`id_proprietario` AS `id_proprietario`,`p`.`nome` AS `proprietario`,(select group_concat(`c`.`designacao` order by `c`.`designacao` ASC separator ', ') from (`imovel_comodidade` `ic` join `comodidade` `c` on((`c`.`id_comodidade` = `ic`.`id_comodidade`))) where (`ic`.`id_imovel` = `i`.`id_imovel`)) AS `comodidades`,(exists(select 1 from `reserva` `r` where ((`r`.`id_imovel` = `i`.`id_imovel`) and (`r`.`estado_reserva` = 'Aceite') and (curdate() >= `r`.`data_check_in`) and (curdate() < `r`.`data_check_out`))) or exists(select 1 from (`reserva` `r` join `contrato` `c` on((`c`.`id_reserva` = `r`.`id_reserva`))) where ((`r`.`id_imovel` = `i`.`id_imovel`) and (`c`.`estado_contrato` = 'Em vigor') and (curdate() >= `c`.`data_inicio`) and (curdate() < `fn_fim_contrato`(`c`.`id_contrato`))))) AS `ocupado_hoje`,exists(select 1 from `bloqueio_disponibilidade` `b` where ((`b`.`id_imovel` = `i`.`id_imovel`) and (curdate() between `b`.`data_inicio` and `b`.`data_fim`))) AS `bloqueado_hoje` from (`imovel` `i` join `proprietario` `p` on((`p`.`id_proprietario` = `i`.`id_proprietario`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_imoveis_disponiveis`
--

/*!50001 DROP VIEW IF EXISTS `v_imoveis_disponiveis`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_imoveis_disponiveis` AS select `v_imoveis`.`id_imovel` AS `id_imovel`,`v_imoveis`.`titulo` AS `titulo`,`v_imoveis`.`localidade` AS `localidade`,`v_imoveis`.`tipologia` AS `tipologia`,`v_imoveis`.`preco_anunciado` AS `preco_anunciado`,`v_imoveis`.`proprietario` AS `proprietario`,`v_imoveis`.`comodidades` AS `comodidades` from `v_imoveis` where ((`v_imoveis`.`estado` = 'Disponível') and (0 = `v_imoveis`.`ocupado_hoje`) and (0 = `v_imoveis`.`bloqueado_hoje`)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_obrigacoes`
--

/*!50001 DROP VIEW IF EXISTS `v_obrigacoes`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_obrigacoes` AS select `o`.`id_obrigacao` AS `id_obrigacao`,`o`.`id_contrato` AS `id_contrato`,`o`.`tipo` AS `tipo`,`o`.`data_vencimento` AS `data_vencimento`,`o`.`valor_devido` AS `valor_devido`,coalesce(sum(`ip`.`valor_imputado`),0) AS `valor_pago`,(`o`.`valor_devido` - coalesce(sum(`ip`.`valor_imputado`),0)) AS `valor_em_divida`,(case when (coalesce(sum(`ip`.`valor_imputado`),0) >= `o`.`valor_devido`) then 'Liquidada' when (`o`.`data_vencimento` < curdate()) then 'Em atraso' when (coalesce(sum(`ip`.`valor_imputado`),0) > 0) then 'Parcial' else 'Pendente' end) AS `estado` from (`obrigacao` `o` left join `imputacao_pagamento` `ip` on((`ip`.`id_obrigacao` = `o`.`id_obrigacao`))) group by `o`.`id_obrigacao`,`o`.`id_contrato`,`o`.`tipo`,`o`.`data_vencimento`,`o`.`valor_devido` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_pagamentos`
--

/*!50001 DROP VIEW IF EXISTS `v_pagamentos`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_pagamentos` AS select `p`.`id_pagamento` AS `id_pagamento`,`p`.`data_pagamento` AS `data_pagamento`,`p`.`valor` AS `valor`,`p`.`metodo` AS `metodo`,`q`.`id_inquilino` AS `id_inquilino`,`q`.`nome` AS `inquilino`,coalesce(sum(`ip`.`valor_imputado`),0) AS `valor_imputado`,(`p`.`valor` - coalesce(sum(`ip`.`valor_imputado`),0)) AS `por_imputar` from ((`pagamento` `p` join `inquilino` `q` on((`q`.`id_inquilino` = `p`.`id_inquilino`))) left join `imputacao_pagamento` `ip` on((`ip`.`id_pagamento` = `p`.`id_pagamento`))) group by `p`.`id_pagamento`,`p`.`data_pagamento`,`p`.`valor`,`p`.`metodo`,`q`.`id_inquilino`,`q`.`nome` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_reservas`
--

/*!50001 DROP VIEW IF EXISTS `v_reservas`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_unicode_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_reservas` AS select `r`.`id_reserva` AS `id_reserva`,`r`.`data_solicitacao` AS `data_solicitacao`,`r`.`data_check_in` AS `data_check_in`,`r`.`data_check_out` AS `data_check_out`,(to_days(`r`.`data_check_out`) - to_days(`r`.`data_check_in`)) AS `noites`,`r`.`preco_acordado` AS `preco_acordado`,round(((`r`.`preco_acordado` * (to_days(`r`.`data_check_out`) - to_days(`r`.`data_check_in`))) / 30),2) AS `custo_total`,`r`.`estado_reserva` AS `estado_reserva`,`i`.`id_imovel` AS `id_imovel`,`i`.`titulo` AS `imovel`,`i`.`tipologia` AS `tipologia`,`q`.`id_inquilino` AS `id_inquilino`,`q`.`nome` AS `inquilino`,`c`.`id_contrato` AS `id_contrato` from (((`reserva` `r` join `imovel` `i` on((`i`.`id_imovel` = `r`.`id_imovel`))) join `inquilino` `q` on((`q`.`id_inquilino` = `r`.`id_inquilino`))) left join `contrato` `c` on((`c`.`id_reserva` = `r`.`id_reserva`))) */;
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

-- Dump completed
