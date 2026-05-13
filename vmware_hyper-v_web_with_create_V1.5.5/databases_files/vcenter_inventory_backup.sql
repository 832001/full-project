/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19  Distrib 10.11.10-MariaDB, for Linux (x86_64)
--
-- Host: localhost    Database: vcenter_inventory
-- ------------------------------------------------------
-- Server version	10.11.10-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `clusters`
--

DROP TABLE IF EXISTS `clusters`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `clusters` (
  `cluster_id` int(11) NOT NULL AUTO_INCREMENT,
  `run_id` int(11) NOT NULL,
  `vcenter_name` varchar(100) NOT NULL,
  `cluster_name` varchar(255) NOT NULL,
  `datacenter_name` varchar(255) NOT NULL,
  `ha_enabled` tinyint(1) NOT NULL,
  `drs_enabled` tinyint(1) NOT NULL,
  `vsan_enabled` tinyint(1) NOT NULL,
  `total_hosts` int(11) NOT NULL,
  `total_vms` int(11) DEFAULT 0,
  `cpu_capacity_ghz` decimal(10,2) DEFAULT NULL,
  `cpu_used_ghz` decimal(10,2) DEFAULT NULL,
  `cpu_usage_pct` decimal(5,2) DEFAULT NULL,
  `memory_capacity_gb` decimal(10,2) DEFAULT NULL,
  `memory_used_gb` decimal(10,2) DEFAULT NULL,
  `memory_usage_pct` decimal(5,2) DEFAULT NULL,
  `storage_capacity_gb` decimal(15,2) DEFAULT NULL,
  `storage_used_gb` decimal(15,2) DEFAULT NULL,
  `storage_usage_pct` decimal(5,2) DEFAULT NULL,
  `collection_time` datetime NOT NULL,
  `schema_version` varchar(20) NOT NULL,
  PRIMARY KEY (`cluster_id`),
  KEY `idx_run` (`run_id`),
  KEY `idx_cluster` (`cluster_name`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `clusters`
--

LOCK TABLES `clusters` WRITE;
/*!40000 ALTER TABLE `clusters` DISABLE KEYS */;
INSERT INTO `clusters` VALUES
(1,1,'CC_B7','Avaya-Cluster','ContactCenter-DC',1,1,0,3,0,452.42,21.42,4.73,574.69,231.35,40.26,125738.50,51445.35,40.91,'2026-01-24 17:07:08','1.1.0'),
(2,1,'CC_B7','CM_Cluster','ContactCenter-DC',1,0,0,2,0,102.14,4.06,3.97,127.26,20.53,16.13,1772.00,155.94,8.80,'2026-01-24 17:07:08','1.1.0'),
(3,1,'CC_B7','Contact Center-Cluster','ContactCenter-DC',1,1,0,5,0,1037.40,398.15,38.38,3832.31,2577.96,67.27,126281.00,51480.62,40.77,'2026-01-24 17:07:08','1.1.0'),
(4,2,'CC_DR','Avaya-Cluster','TE-CC-DR',1,0,0,3,0,452.48,17.77,3.93,574.69,205.40,35.74,49964.25,33858.94,67.77,'2026-01-24 17:07:08','1.1.0'),
(5,2,'CC_DR','TE-CC-DR-Cluster','TE-CC-DR',1,1,0,5,0,1037.40,101.31,9.77,3832.31,1382.85,36.08,50506.75,33894.23,67.11,'2026-01-24 17:07:08','1.1.0'),
(6,3,'D1','B7-UCSXD1-Cluster','B7-UCSXD1-DC',1,1,0,24,0,3486.34,2660.71,76.32,36849.78,21136.90,57.36,418735.00,278143.59,66.42,'2026-01-24 17:07:08','1.1.0'),
(7,4,'D2','MX-Cluster','DWH-D2-DC',1,1,0,6,0,689.47,4.58,0.66,9207.74,244.36,2.65,94702.50,715.62,0.76,'2026-01-24 17:07:08','1.1.0'),
(8,4,'D2','EXCH-D1','DWH-D2-DC',1,1,0,8,0,734.40,170.36,23.20,2045.26,1249.17,61.08,153573.00,96870.19,63.08,'2026-01-24 17:07:08','1.1.0'),
(9,4,'D2','DWH-D2-C2','DWH-D2-DC',1,1,0,11,0,1404.48,339.52,24.17,8185.73,4157.32,50.79,174798.75,109704.01,62.76,'2026-01-24 17:07:08','1.1.0'),
(10,4,'D2','DWH-D2-C1','DWH-D2-DC',1,1,0,14,0,1787.52,211.51,11.83,14331.20,3896.85,27.19,177093.75,109711.39,61.95,'2026-01-24 17:07:08','1.1.0'),
(11,5,'DR','MX-DRCLUSTER','MX-DR',1,1,0,4,0,459.65,68.61,14.93,6138.49,2269.58,36.97,54260.75,27485.23,50.65,'2026-01-24 17:07:09','1.1.0'),
(12,6,'HPSM','HPG9-Clus-2','B7',1,1,0,9,0,467.32,57.04,12.21,4606.89,1218.94,26.46,181393.25,130537.50,71.96,'2026-01-24 17:07:09','1.1.0'),
(13,6,'HPSM','HPG9-Clus','B7',1,1,0,13,0,955.55,357.41,37.40,6654.39,5010.09,75.29,185763.00,130620.60,70.32,'2026-01-24 17:07:09','1.1.0'),
(14,7,'Huawei','Teleco-Cluster','Huawei_B7',0,1,0,10,0,416.00,66.59,16.01,3583.67,558.46,15.58,82238.50,35171.59,42.77,'2026-01-24 17:07:09','1.1.0'),
(15,8,'HX','HX-Cluster2','B7-HXcloud',1,1,0,13,0,1040.00,215.84,20.75,6651.59,4303.63,64.70,68831.50,33696.45,48.95,'2026-01-24 17:07:09','1.1.0'),
(16,8,'HX','HX-Cluster1','B7-HXcloud',1,1,0,14,0,1120.00,221.72,19.80,7163.26,4508.16,62.93,73680.00,36416.06,49.42,'2026-01-24 17:07:09','1.1.0'),
(17,9,'UCS_DR','UCSXDR-C01','UCSXDR-DC',1,1,0,8,0,734.40,95.07,12.95,6139.26,3103.22,50.55,138213.50,104059.84,75.29,'2026-01-24 17:07:09','1.1.0'),
(18,10,'vxrail','VxRail-Virtual-SAN-Cluster-0c2675f4-e898-43a7-a4d2-b59741d0c492','VxRail-Datacenter',1,1,1,4,0,335.20,9.60,2.86,762.49,133.33,17.49,58005.56,12658.40,21.82,'2026-01-24 17:07:09','1.1.0');
/*!40000 ALTER TABLE `clusters` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `datacenters`
--

DROP TABLE IF EXISTS `datacenters`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `datacenters` (
  `datacenter_id` int(11) NOT NULL AUTO_INCREMENT,
  `run_id` int(11) NOT NULL,
  `vcenter_name` varchar(100) NOT NULL,
  `datacenter_name` varchar(255) NOT NULL,
  `total_hosts` int(11) DEFAULT 0,
  `total_vms` int(11) DEFAULT 0,
  `total_datastores` int(11) DEFAULT 0,
  `collection_time` datetime NOT NULL,
  `schema_version` varchar(20) DEFAULT '1.0.0',
  PRIMARY KEY (`datacenter_id`),
  KEY `idx_vcenter_dc` (`vcenter_name`,`datacenter_name`),
  KEY `idx_run` (`run_id`),
  KEY `idx_schema_version` (`schema_version`),
  CONSTRAINT `datacenters_ibfk_1` FOREIGN KEY (`run_id`) REFERENCES `inventory_runs` (`run_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `datacenters`
--

LOCK TABLES `datacenters` WRITE;
/*!40000 ALTER TABLE `datacenters` DISABLE KEYS */;
/*!40000 ALTER TABLE `datacenters` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `datastores`
--

DROP TABLE IF EXISTS `datastores`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `datastores` (
  `datastore_id` int(11) NOT NULL AUTO_INCREMENT,
  `run_id` int(11) NOT NULL,
  `vcenter_name` varchar(100) NOT NULL,
  `datastore_name` varchar(255) NOT NULL,
  `datacenter_name` varchar(255) DEFAULT NULL,
  `type` varchar(50) DEFAULT NULL,
  `capacity_gb` decimal(12,2) DEFAULT NULL,
  `free_space_gb` decimal(12,2) DEFAULT NULL,
  `used_space_gb` decimal(12,2) DEFAULT NULL,
  `accessible` tinyint(1) DEFAULT 1,
  `maintenance_mode` varchar(20) DEFAULT NULL,
  `collection_time` datetime NOT NULL,
  `schema_version` varchar(20) DEFAULT '1.0.0',
  PRIMARY KEY (`datastore_id`),
  KEY `idx_vcenter_ds` (`vcenter_name`,`datastore_name`),
  KEY `idx_run` (`run_id`),
  KEY `idx_schema_version` (`schema_version`),
  CONSTRAINT `datastores_ibfk_1` FOREIGN KEY (`run_id`) REFERENCES `inventory_runs` (`run_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `datastores`
--

LOCK TABLES `datastores` WRITE;
/*!40000 ALTER TABLE `datastores` DISABLE KEYS */;
/*!40000 ALTER TABLE `datastores` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hosts`
--

DROP TABLE IF EXISTS `hosts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `hosts` (
  `host_id` int(11) NOT NULL AUTO_INCREMENT,
  `run_id` int(11) NOT NULL,
  `vcenter_name` varchar(100) NOT NULL,
  `host_name` varchar(255) NOT NULL,
  `cluster_name` varchar(255) DEFAULT NULL,
  `datacenter_name` varchar(255) DEFAULT NULL,
  `ip_address` varchar(50) DEFAULT NULL,
  `vendor` varchar(100) DEFAULT NULL,
  `model` varchar(100) DEFAULT NULL,
  `cpu_model` varchar(255) DEFAULT NULL,
  `cpu_cores` int(11) DEFAULT 0,
  `cpu_threads` int(11) DEFAULT 0,
  `cpu_mhz` decimal(10,2) DEFAULT NULL,
  `memory_total_gb` decimal(12,2) DEFAULT NULL,
  `memory_used_gb` decimal(12,2) DEFAULT NULL,
  `power_state` varchar(20) DEFAULT NULL,
  `connection_state` varchar(50) DEFAULT NULL,
  `esxi_version` varchar(50) DEFAULT NULL,
  `esxi_build` varchar(50) DEFAULT NULL,
  `maintenance_mode` tinyint(1) DEFAULT 0,
  `collection_time` datetime NOT NULL,
  `schema_version` varchar(20) DEFAULT '1.0.0',
  PRIMARY KEY (`host_id`),
  KEY `idx_vcenter_host` (`vcenter_name`,`host_name`),
  KEY `idx_run` (`run_id`),
  KEY `idx_schema_version` (`schema_version`),
  CONSTRAINT `hosts_ibfk_1` FOREIGN KEY (`run_id`) REFERENCES `inventory_runs` (`run_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=157 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hosts`
--

LOCK TABLES `hosts` WRITE;
/*!40000 ALTER TABLE `hosts` DISABLE KEYS */;
INSERT INTO `hosts` VALUES
(1,1,'CC_B7','10.19.55.53','Avaya-Cluster','','10.19.55.53','Dell Inc.','PowerEdge MX740c','Intel(R) Xeon(R) Gold 6258R CPU @ 2.70GHz',56,112,0.00,191.56,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(2,1,'CC_B7','10.19.55.51','Avaya-Cluster','','10.19.55.51','Dell Inc.','PowerEdge MX740c','Intel(R) Xeon(R) Gold 6258R CPU @ 2.70GHz',56,112,0.00,191.56,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(3,1,'CC_B7','10.19.55.52','Avaya-Cluster','','10.19.55.52','Dell Inc.','PowerEdge MX740c','Intel(R) Xeon(R) Gold 6258R CPU @ 2.70GHz',56,112,0.00,191.56,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(4,1,'CC_B7','10.19.55.70','CM_Cluster','','10.19.55.70','Dell Inc.','PowerEdge R440','Intel(R) Xeon(R) Silver 4215R CPU @ 3.20GHz',16,32,0.00,63.63,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(5,1,'CC_B7','10.19.55.71','CM_Cluster','','10.19.55.71','Dell Inc.','PowerEdge R440','Intel(R) Xeon(R) Silver 4215R CPU @ 3.20GHz',16,32,0.00,63.63,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(6,1,'CC_B7','10.19.55.11','Contact Center-Cluster','','10.19.55.11','Dell Inc.','PowerEdge MX840c','Intel(R) Xeon(R) Platinum 8164 CPU @ 2.00GHz',104,208,0.00,766.46,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(7,1,'CC_B7','10.19.55.12','Contact Center-Cluster','','10.19.55.12','Dell Inc.','PowerEdge MX840c','Intel(R) Xeon(R) Platinum 8164 CPU @ 2.00GHz',104,208,0.00,766.46,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(8,1,'CC_B7','10.19.55.15','Contact Center-Cluster','','10.19.55.15','Dell Inc.','PowerEdge MX840c','Intel(R) Xeon(R) Platinum 8164 CPU @ 2.00GHz',104,208,0.00,766.46,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(9,1,'CC_B7','10.19.55.14','Contact Center-Cluster','','10.19.55.14','Dell Inc.','PowerEdge MX840c','Intel(R) Xeon(R) Platinum 8164 CPU @ 2.00GHz',104,208,0.00,766.46,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(10,1,'CC_B7','10.19.55.13','Contact Center-Cluster','','10.19.55.13','Dell Inc.','PowerEdge MX840c','Intel(R) Xeon(R) Platinum 8164 CPU @ 2.00GHz',104,208,0.00,766.46,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(11,2,'CC_DR','10.22.52.20','Avaya-Cluster','','10.22.52.20','Dell Inc.','PowerEdge MX740c','Intel(R) Xeon(R) Gold 6258R CPU @ 2.70GHz',56,112,0.00,191.56,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(12,2,'CC_DR','10.22.52.19','Avaya-Cluster','','10.22.52.19','Dell Inc.','PowerEdge MX740c','Intel(R) Xeon(R) Gold 6258R CPU @ 2.70GHz',56,112,0.00,191.56,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(13,2,'CC_DR','10.22.52.21','Avaya-Cluster','','10.22.52.21','Dell Inc.','PowerEdge MX740c','Intel(R) Xeon(R) Gold 6258R CPU @ 2.70GHz',56,112,0.00,191.56,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(14,2,'CC_DR','10.22.52.13','TE-CC-DR-Cluster','','10.22.52.13','Dell Inc.','PowerEdge MX840c','Intel(R) Xeon(R) Platinum 8164 CPU @ 2.00GHz',104,208,0.00,766.46,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(15,2,'CC_DR','10.22.52.12','TE-CC-DR-Cluster','','10.22.52.12','Dell Inc.','PowerEdge MX840c','Intel(R) Xeon(R) Platinum 8164 CPU @ 2.00GHz',104,208,0.00,766.46,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(16,2,'CC_DR','10.22.52.15','TE-CC-DR-Cluster','','10.22.52.15','Dell Inc.','PowerEdge MX840c','Intel(R) Xeon(R) Platinum 8164 CPU @ 2.00GHz',104,208,0.00,766.46,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(17,2,'CC_DR','10.22.52.11','TE-CC-DR-Cluster','','10.22.52.11','Dell Inc.','PowerEdge MX840c','Intel(R) Xeon(R) Platinum 8164 CPU @ 2.00GHz',104,208,0.00,766.46,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(18,2,'CC_DR','10.22.52.14','TE-CC-DR-Cluster','','10.22.52.14','Dell Inc.','PowerEdge MX840c','Intel(R) Xeon(R) Platinum 8164 CPU @ 2.00GHz',104,208,0.00,766.46,0.00,'poweredOn','connected','6.7.0','19195723',0,'2026-01-24 17:07:08','1.0.0'),
(19,3,'D1','ucsxd1-esxi-15.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.198','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(20,3,'D1','ucsxd1-esxi-09.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.187','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(21,3,'D1','ucsxd1-esxi-14.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.197','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(22,3,'D1','ucsxd1-esxi-19.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.214','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(23,3,'D1','ucsxd1-esxi-04.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.182','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(24,3,'D1','ucsxd1-esxi-07.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.185','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(25,3,'D1','ucsxd1-esxi-02.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.177','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(26,3,'D1','ucsxd1-esxi-18.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.213','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(27,3,'D1','ucsxd1-esxi-01.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.176','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(28,3,'D1','ucsxd1-esxi-12.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.192','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(29,3,'D1','ucsxd1-esxi-11.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.191','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(30,3,'D1','ucsxd1-esxi-24.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.233','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(31,3,'D1','ucsxd1-esxi-03.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.179','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(32,3,'D1','ucsxd1-esxi-10.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.189','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(33,3,'D1','ucsxd1-esxi-23.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.218','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(34,3,'D1','ucsxd1-esxi-06.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.184','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(35,3,'D1','ucsxd1-esxi-22.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.217','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(36,3,'D1','ucsxd1-esxi-20.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.215','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(37,3,'D1','ucsxd1-esxi-08.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.186','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(38,3,'D1','ucsxd1-esxi-21.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.216','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(39,3,'D1','ucsxd1-esxi-17.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.200','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(40,3,'D1','ucsxd1-esxi-13.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.196','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(41,3,'D1','ucsxd1-esxi-16.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.199','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(42,3,'D1','ucsxd1-esxi-05.cairo.telecomegypt.corp','B7-UCSXD1-Cluster','','10.19.170.183','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6348 CPU @ 2.60GHz',56,112,0.00,1535.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(43,4,'D2','mx-c1-esxi-01.cairo.telecomegypt.corp','MX-Cluster','','10.19.174.63','Dell Inc.','PowerEdge MX740c','Intel(R) Xeon(R) Gold 6240R CPU @ 2.40GHz',48,96,0.00,1534.62,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(44,4,'D2','mx-c1-esxi-02.cairo.telecomegypt.corp','MX-Cluster','','10.19.174.64','Dell Inc.','PowerEdge MX740c','Intel(R) Xeon(R) Gold 6240R CPU @ 2.40GHz',48,96,0.00,1534.62,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(45,4,'D2','mx-c1-esxi-03.cairo.telecomegypt.corp','MX-Cluster','','10.19.174.65','Dell Inc.','PowerEdge MX740c','Intel(R) Xeon(R) Gold 6240R CPU @ 2.40GHz',48,96,0.00,1534.62,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(46,4,'D2','mx-c1-esxi-04.cairo.telecomegypt.corp','MX-Cluster','','10.19.174.66','Dell Inc.','PowerEdge MX740c','Intel(R) Xeon(R) Gold 6240R CPU @ 2.40GHz',48,96,0.00,1534.62,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(47,4,'D2','mx-c2-esxi-01.cairo.telecomegypt.corp','MX-Cluster','','10.19.174.67','Dell Inc.','PowerEdge MX740c','Intel(R) Xeon(R) Gold 6240R CPU @ 2.40GHz',48,96,0.00,1534.62,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(48,4,'D2','mx-c2-esxi-02.cairo.telecomegypt.corp','MX-Cluster','','10.19.174.68','Dell Inc.','PowerEdge MX740c','Intel(R) Xeon(R) Gold 6240R CPU @ 2.40GHz',48,96,0.00,1534.62,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(49,4,'D2','ucsxd1-exch-08.cairo.telecomegypt.corp','EXCH-D1','','10.19.174.9','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Silver 4316 CPU @ 2.30GHz',40,80,0.00,255.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(50,4,'D2','ucsxd1-exch-07.cairo.telecomegypt.corp','EXCH-D1','','10.19.174.8','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Silver 4316 CPU @ 2.30GHz',40,80,0.00,255.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(51,4,'D2','ucsxd1-exch-01.cairo.telecomegypt.corp','EXCH-D1','','10.19.174.2','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Silver 4316 CPU @ 2.30GHz',40,80,0.00,255.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(52,4,'D2','ucsxd1-exch-03.cairo.telecomegypt.corp','EXCH-D1','','10.19.174.4','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Silver 4316 CPU @ 2.30GHz',40,80,0.00,255.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(53,4,'D2','ucsxd1-exch-02.cairo.telecomegypt.corp','EXCH-D1','','10.19.174.3','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Silver 4316 CPU @ 2.30GHz',40,80,0.00,255.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(54,4,'D2','ucsxd1-exch-04.cairo.telecomegypt.corp','EXCH-D1','','10.19.174.5','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Silver 4316 CPU @ 2.30GHz',40,80,0.00,255.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(55,4,'D2','ucsxd1-exch-05.cairo.telecomegypt.corp','EXCH-D1','','10.19.174.6','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Silver 4316 CPU @ 2.30GHz',40,80,0.00,255.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(56,4,'D2','ucsxd1-exch-06.cairo.telecomegypt.corp','EXCH-D1','','10.19.174.7','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Silver 4316 CPU @ 2.30GHz',40,80,0.00,255.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(57,4,'D2','dwh-d2-c2-esxi-6.cairo.telecomegypt.corp','DWH-D2-C2','','10.19.174.29','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(58,4,'D2','dwh-d2-c1-esxi-01.cairo.telecomegypt.corp','DWH-D2-C2','','10.19.174.11','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(59,4,'D2','dwh-d2-c1-esxi-02.cairo.telecomegypt.corp','DWH-D2-C2','','10.19.174.12','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(60,4,'D2','dwh-d2-c2-esxi-2.cairo.telecomegypt.corp','DWH-D2-C2','','10.19.174.25','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(61,4,'D2','dwh-d2-c1-esxi-03.cairo.telecomegypt.corp','DWH-D2-C2','','10.19.174.13','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(62,4,'D2','dwh-d2-c2-esxi-5.cairo.telecomegypt.corp','DWH-D2-C2','','10.19.174.28','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(63,4,'D2','dwh-d2-c2-esxi-9.cairo.telecomegypt.corp','DWH-D2-C2','','10.19.174.32','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(64,4,'D2','dwh-d2-c2-esxi-3.cairo.telecomegypt.corp','DWH-D2-C2','','10.19.174.26','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(65,4,'D2','dwh-d2-c2-esxi-7.cairo.telecomegypt.corp','DWH-D2-C2','','10.19.174.30','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(66,4,'D2','dwh-d2-c2-esxi-8.cairo.telecomegypt.corp','DWH-D2-C2','','10.19.174.31','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(67,4,'D2','dwh-d2-c2-esxi-4.cairo.telecomegypt.corp','DWH-D2-C2','','10.19.174.27','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(68,4,'D2','dwh-d2-c2-esxi-1.cairo.telecomegypt.corp','DWH-D2-C1','','10.19.174.24','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,1023.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(69,4,'D2','dwh-d2-c1-esxi-07.cairo.telecomegypt.corp','DWH-D2-C1','','10.19.174.17','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,1023.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(70,4,'D2','dwh-d2-c1-esxi-09.cairo.telecomegypt.corp','DWH-D2-C1','','10.19.174.19','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,1023.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(71,4,'D2','dwh-d2-c1-esxi-04.cairo.telecomegypt.corp','DWH-D2-C1','','10.19.174.14','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,1023.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(72,4,'D2','dwh-d2-c1-esxi-06.cairo.telecomegypt.corp','DWH-D2-C1','','10.19.174.16','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,1023.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(73,4,'D2','dwh-d2-c1-esxi-10.cairo.telecomegypt.corp','DWH-D2-C1','','10.19.174.20','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,1023.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(74,4,'D2','dwh-d2-c1-esxi-11.cairo.telecomegypt.corp','DWH-D2-C1','','10.19.174.21','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,1023.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(75,4,'D2','dwh-d2-c2-esxi-10.cairo.telecomegypt.corp','DWH-D2-C1','','10.19.174.33','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,1023.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(76,4,'D2','dwh-d2-c1-esxi-13.cairo.telecomegypt.corp','DWH-D2-C1','','10.19.174.23','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,1023.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(77,4,'D2','dwh-d2-c1-esxi-12.cairo.telecomegypt.corp','DWH-D2-C1','','10.19.174.22','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,1023.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:08','1.0.0'),
(78,4,'D2','dwh-d2-c2-esxi-11.cairo.telecomegypt.corp','DWH-D2-C1','','10.19.174.34','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,1023.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:09','1.0.0'),
(79,4,'D2','dwh-d2-c1-esxi-05.cairo.telecomegypt.corp','DWH-D2-C1','','10.19.174.15','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,1023.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:09','1.0.0'),
(80,4,'D2','dwh-d2-c1-esxi-08.cairo.telecomegypt.corp','DWH-D2-C1','','10.19.174.18','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,1023.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:09','1.0.0'),
(81,4,'D2','dwh-d2-c2-esxi-12.cairo.telecomegypt.corp','DWH-D2-C1','','10.19.174.35','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Gold 6338 CPU @ 2.00GHz',64,128,0.00,1023.66,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:09','1.0.0'),
(82,5,'DR','10.22.53.8','MX-DRCLUSTER','','10.22.53.8','Dell Inc.','PowerEdge MX740c','Intel(R) Xeon(R) Gold 6240R CPU @ 2.40GHz',48,96,0.00,1534.62,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:09','1.0.0'),
(83,5,'DR','10.22.53.7','MX-DRCLUSTER','','10.22.53.7','Dell Inc.','PowerEdge MX740c','Intel(R) Xeon(R) Gold 6240R CPU @ 2.40GHz',48,96,0.00,1534.62,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:09','1.0.0'),
(84,5,'DR','10.22.53.6','MX-DRCLUSTER','','10.22.53.6','Dell Inc.','PowerEdge MX740c','Intel(R) Xeon(R) Gold 6240R CPU @ 2.40GHz',48,96,0.00,1534.62,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:09','1.0.0'),
(85,5,'DR','10.22.53.11','MX-DRCLUSTER','','10.22.53.11','Dell Inc.','PowerEdge MX740c','Intel(R) Xeon(R) Gold 6240R CPU @ 2.40GHz',48,96,0.00,1534.62,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:09','1.0.0'),
(86,6,'HPSM','sm-esxi-08.cairo.telecomegypt.corp','HPG9-Clus-2','','10.19.170.115','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2660 v3 @ 2.60GHz',20,40,0.00,511.87,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(87,6,'HPSM','sm-esxi-09.cairo.telecomegypt.corp','HPG9-Clus-2','','10.19.170.116','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2660 v3 @ 2.60GHz',20,40,0.00,511.87,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(88,6,'HPSM','sm-esxi-10.cairo.telecomegypt.corp','HPG9-Clus-2','','10.19.170.117','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2660 v3 @ 2.60GHz',20,40,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(89,6,'HPSM','sm-esxi-12.cairo.telecomegypt.corp','HPG9-Clus-2','','10.19.170.119','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2660 v3 @ 2.60GHz',20,40,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(90,6,'HPSM','sm-esxi-16.cairo.telecomegypt.corp','HPG9-Clus-2','','10.19.170.239','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2660 v3 @ 2.60GHz',20,40,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(91,6,'HPSM','sm-esxi-17.cairo.telecomegypt.corp','HPG9-Clus-2','','10.19.170.240','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2660 v3 @ 2.60GHz',20,40,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(92,6,'HPSM','sm-esxi-18.cairo.telecomegypt.corp','HPG9-Clus-2','','10.19.170.241','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2660 v3 @ 2.60GHz',20,40,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(93,6,'HPSM','sm-esxi-14.cairo.telecomegypt.corp','HPG9-Clus-2','','10.19.170.221','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2660 v3 @ 2.60GHz',20,40,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(94,6,'HPSM','sm-esxi-15.cairo.telecomegypt.corp','HPG9-Clus-2','','10.19.170.222','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2660 v3 @ 2.60GHz',20,40,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(95,6,'HPSM','sm-esxi-03.cairo.telecomegypt.corp','HPG9-Clus','','10.19.170.145','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2698 v3 @ 2.30GHz',32,64,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(96,6,'HPSM','sm-esxi-06.cairo.telecomegypt.corp','HPG9-Clus','','10.19.170.148','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2698 v3 @ 2.30GHz',32,64,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(97,6,'HPSM','sm-esxi-02.cairo.telecomegypt.corp','HPG9-Clus','','10.19.170.144','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2698 v3 @ 2.30GHz',32,64,0.00,511.87,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(98,6,'HPSM','sm-esxi-19.cairo.telecomegypt.corp','HPG9-Clus','','10.19.170.244','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2698 v3 @ 2.30GHz',32,64,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(99,6,'HPSM','sm-esxi-04.cairo.telecomegypt.corp','HPG9-Clus','','10.19.170.149','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2698 v3 @ 2.30GHz',32,64,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(100,6,'HPSM','sm-esxi-01.cairo.telecomegypt.corp','HPG9-Clus','','10.19.170.143','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2698 v3 @ 2.30GHz',32,64,0.00,511.87,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(101,6,'HPSM','sm-esxi-21.cairo.telecomegypt.corp','HPG9-Clus','','10.19.170.236','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2698 v3 @ 2.30GHz',32,64,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(102,6,'HPSM','sm-esxi-13.cairo.telecomegypt.corp','HPG9-Clus','','10.19.170.220','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2698 v3 @ 2.30GHz',32,64,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(103,6,'HPSM','sm-esxi-20.cairo.telecomegypt.corp','HPG9-Clus','','10.19.170.151','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2698 v3 @ 2.30GHz',32,64,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(104,6,'HPSM','sm-esxi-05.cairo.telecomegypt.corp','HPG9-Clus','','10.19.170.147','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2698 v3 @ 2.30GHz',32,64,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(105,6,'HPSM','sm-esxi-22.cairo.telecomegypt.corp','HPG9-Clus','','10.19.170.237','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2698 v3 @ 2.30GHz',32,64,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(106,6,'HPSM','sm-esxi-07.cairo.telecomegypt.corp','HPG9-Clus','','10.19.170.152','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2698 v3 @ 2.30GHz',32,64,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(107,6,'HPSM','sm-esxi-11.cairo.telecomegypt.corp','HPG9-Clus','','10.19.170.118','HP','ProLiant BL460c Gen9','Intel(R) Xeon(R) CPU E5-2698 v3 @ 2.30GHz',32,64,0.00,511.88,0.00,'poweredOn','connected','7.0.3','24784741',0,'2026-01-24 17:07:09','1.0.0'),
(108,7,'Huawei','10.19.170.167','Teleco-Cluster','','10.19.170.167','HP','ProLiant BL460c Gen8','Intel(R) Xeon(R) CPU E5-2670 0 @ 2.60GHz',16,32,0.00,511.97,0.00,'poweredOn','connected','6.5.0','19997716',0,'2026-01-24 17:07:09','1.0.0'),
(109,7,'Huawei','10.19.170.168','Teleco-Cluster','','10.19.170.168','HP','ProLiant BL460c Gen8','Intel(R) Xeon(R) CPU E5-2670 0 @ 2.60GHz',16,32,0.00,511.97,0.00,'poweredOn','connected','6.5.0','19997716',0,'2026-01-24 17:07:09','1.0.0'),
(110,7,'Huawei','10.19.170.137','Teleco-Cluster','','10.19.170.137','HP','ProLiant BL460c Gen8','Intel(R) Xeon(R) CPU E5-2670 0 @ 2.60GHz',16,32,0.00,255.97,0.00,'poweredOn','connected','6.5.0','19997716',0,'2026-01-24 17:07:09','1.0.0'),
(111,7,'Huawei','10.19.170.138','Teleco-Cluster','','10.19.170.138','HP','ProLiant BL460c Gen8','Intel(R) Xeon(R) CPU E5-2670 0 @ 2.60GHz',16,32,0.00,255.97,0.00,'poweredOn','connected','6.5.0','19997716',0,'2026-01-24 17:07:09','1.0.0'),
(112,7,'Huawei','10.19.170.164','Teleco-Cluster','','10.19.170.164','HP','ProLiant BL460c Gen8','Intel(R) Xeon(R) CPU E5-2670 0 @ 2.60GHz',16,32,0.00,255.97,0.00,'poweredOn','connected','6.5.0','19997716',0,'2026-01-24 17:07:09','1.0.0'),
(113,7,'Huawei','10.19.170.165','Teleco-Cluster','','10.19.170.165','HP','ProLiant BL460c Gen8','Intel(R) Xeon(R) CPU E5-2670 0 @ 2.60GHz',16,32,0.00,511.97,0.00,'poweredOn','connected','6.5.0','19997716',0,'2026-01-24 17:07:09','1.0.0'),
(114,7,'Huawei','10.19.170.112','Teleco-Cluster','','10.19.170.112','HP','ProLiant BL460c Gen8','Intel(R) Xeon(R) CPU E5-2670 0 @ 2.60GHz',16,32,0.00,255.97,0.00,'poweredOn','connected','6.5.0','19997716',0,'2026-01-24 17:07:09','1.0.0'),
(115,7,'Huawei','10.19.170.139','Teleco-Cluster','','10.19.170.139','HP','ProLiant BL460c Gen8','Intel(R) Xeon(R) CPU E5-2670 0 @ 2.60GHz',16,32,0.00,255.97,0.00,'poweredOn','connected','6.5.0','19997716',0,'2026-01-24 17:07:09','1.0.0'),
(116,7,'Huawei','10.19.170.166','Teleco-Cluster','','10.19.170.166','HP','ProLiant BL460c Gen8','Intel(R) Xeon(R) CPU E5-2670 0 @ 2.60GHz',16,32,0.00,511.97,0.00,'poweredOn','connected','6.5.0','19997716',0,'2026-01-24 17:07:09','1.0.0'),
(117,7,'Huawei','10.19.170.113','Teleco-Cluster','','10.19.170.113','HP','ProLiant BL460c Gen8','Intel(R) Xeon(R) CPU E5-2670 0 @ 2.60GHz',16,32,0.00,255.97,0.00,'poweredOn','connected','6.5.0','19997716',0,'2026-01-24 17:07:09','1.0.0'),
(118,8,'HX','hx2-c27-esxi13.cairo.te-dc.corp','HX-Cluster2','','10.19.170.98','Cisco Systems Inc','UCSC-C220-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(119,8,'HX','hx2-s09-esxi02.cairo.te-dc.corp','HX-Cluster2','','10.19.170.82','Cisco Systems Inc','HXAF220C-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(120,8,'HX','hx2-c26-esxi12.cairo.te-dc.corp','HX-Cluster2','','10.19.170.97','Cisco Systems Inc','UCSC-C220-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(121,8,'HX','hx2-c23-esxi09.cairo.te-dc.corp','HX-Cluster2','','10.19.170.93','Cisco Systems Inc','UCSC-C220-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(122,8,'HX','hx2-c25-esxi11.cairo.te-dc.corp','HX-Cluster2','','10.19.170.96','Cisco Systems Inc','UCSC-C220-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(123,8,'HX','hx2-c22-esxi08.cairo.te-dc.corp','HX-Cluster2','','10.19.170.92','Cisco Systems Inc','UCSC-C220-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(124,8,'HX','hx2-s12-esxi05.cairo.te-dc.corp','HX-Cluster2','','10.19.170.85','Cisco Systems Inc','HXAF220C-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(125,8,'HX','hx2-s13-esxi06.cairo.te-dc.corp','HX-Cluster2','','10.19.170.90','Cisco Systems Inc','HXAF220C-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(126,8,'HX','hx2-s08-esxi01.cairo.te-dc.corp','HX-Cluster2','','10.19.170.81','Cisco Systems Inc','HXAF220C-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(127,8,'HX','hx2-c24-esxi10.cairo.te-dc.corp','HX-Cluster2','','10.19.170.95','Cisco Systems Inc','UCSC-C220-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(128,8,'HX','hx2-s10-esxi03.cairo.te-dc.corp','HX-Cluster2','','10.19.170.83','Cisco Systems Inc','HXAF220C-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(129,8,'HX','hx2-s14-esxi07.cairo.te-dc.corp','HX-Cluster2','','10.19.170.91','Cisco Systems Inc','HXAF220C-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(130,8,'HX','hx2-s11-esxi04.cairo.te-dc.corp','HX-Cluster2','','10.19.170.84','Cisco Systems Inc','HXAF220C-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(131,8,'HX','hx1-c21-esxi14.cairo.te-dc.corp','HX-Cluster1','','10.19.170.72','Cisco Systems Inc','UCSC-C220-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(132,8,'HX','hx1-s04-esxi04.cairo.te-dc.corp','HX-Cluster1','','10.19.170.61','Cisco Systems Inc','HXAF220C-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(133,8,'HX','hx1-c20-esxi13.cairo.te-dc.corp','HX-Cluster1','','10.19.170.71','Cisco Systems Inc','UCSC-C220-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(134,8,'HX','hx1-c15-esxi08.cairo.te-dc.corp','HX-Cluster1','','10.19.170.65','Cisco Systems Inc','UCSC-C220-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(135,8,'HX','hx1-c18-esxi11.cairo.te-dc.corp','HX-Cluster1','','10.19.170.68','Cisco Systems Inc','UCSC-C220-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(136,8,'HX','hx1-c16-esxi09.cairo.te-dc.corp','HX-Cluster1','','10.19.170.66','Cisco Systems Inc','UCSC-C220-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(137,8,'HX','hx1-s05-esxi05.cairo.te-dc.corp','HX-Cluster1','','10.19.170.62','Cisco Systems Inc','HXAF220C-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(138,8,'HX','hx1-s03-esxi03.cairo.te-dc.corp','HX-Cluster1','','10.19.170.60','Cisco Systems Inc','HXAF220C-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(139,8,'HX','hx1-s01-esxi01.cairo.te-dc.corp','HX-Cluster1','','10.19.170.58','Cisco Systems Inc','HXAF220C-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(140,8,'HX','hx1-s02-esxi02.cairo.te-dc.corp','HX-Cluster1','','10.19.170.59','Cisco Systems Inc','HXAF220C-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(141,8,'HX','hx1-c19-esxi12.cairo.te-dc.corp','HX-Cluster1','','10.19.170.69','Cisco Systems Inc','UCSC-C220-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(142,8,'HX','hx1-s07-esxi07.cairo.te-dc.corp','HX-Cluster1','','10.19.170.64','Cisco Systems Inc','HXAF220C-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(143,8,'HX','hx1-c17-esxi10.cairo.te-dc.corp','HX-Cluster1','','10.19.170.67','Cisco Systems Inc','UCSC-C220-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(144,8,'HX','hx1-s06-esxi06.cairo.te-dc.corp','HX-Cluster1','','10.19.170.63','Cisco Systems Inc','HXAF220C-M5SX','Intel(R) Xeon(R) Gold 6138 CPU @ 2.00GHz',40,80,0.00,511.66,0.00,'poweredOn','connected','8.0.3','24585383',0,'2026-01-24 17:07:09','1.0.0'),
(145,9,'UCS_DR','ucsxdr-esxi05.cairo.telecomegypt.corp','UCSXDR-C01','','10.22.53.28','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Silver 4316 CPU @ 2.30GHz',40,80,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:09','1.0.0'),
(146,9,'UCS_DR','ucsxdr-esxi04.cairo.telecomegypt.corp','UCSXDR-C01','','10.22.53.27','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Silver 4316 CPU @ 2.30GHz',40,80,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:09','1.0.0'),
(147,9,'UCS_DR','ucsxdr-esxi03.cairo.telecomegypt.corp','UCSXDR-C01','','10.22.53.26','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Silver 4316 CPU @ 2.30GHz',40,80,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:09','1.0.0'),
(148,9,'UCS_DR','ucsxdr-esxi02.cairo.telecomegypt.corp','UCSXDR-C01','','10.22.53.25','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Silver 4316 CPU @ 2.30GHz',40,80,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:09','1.0.0'),
(149,9,'UCS_DR','ucsxdr-esxi01.cairo.telecomegypt.corp','UCSXDR-C01','','10.22.53.24','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Silver 4316 CPU @ 2.30GHz',40,80,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:09','1.0.0'),
(150,9,'UCS_DR','ucsxdr-esxi08.cairo.telecomegypt.corp','UCSXDR-C01','','10.22.53.32','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Silver 4316 CPU @ 2.30GHz',40,80,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:09','1.0.0'),
(151,9,'UCS_DR','ucsxdr-esxi07.cairo.telecomegypt.corp','UCSXDR-C01','','10.22.53.31','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Silver 4316 CPU @ 2.30GHz',40,80,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:09','1.0.0'),
(152,9,'UCS_DR','ucsxdr-esxi06.cairo.telecomegypt.corp','UCSXDR-C01','','10.22.53.29','Cisco Systems Inc','UCSX-210C-M6','Intel(R) Xeon(R) Silver 4316 CPU @ 2.30GHz',40,80,0.00,767.41,0.00,'poweredOn','connected','8.0.3','24784735',0,'2026-01-24 17:07:09','1.0.0'),
(153,10,'vxrail','vxr-esxi-04.cairo.telecomegypt.corp','VxRail-Virtual-SAN-Cluster-0c2675f4-e898-43a7-a4d2-b59741d0c492','','10.19.170.228','Dell Inc.','VxRail E560F','Intel(R) Xeon(R) Gold 5218R CPU @ 2.10GHz',40,80,0.00,190.62,0.00,'poweredOn','connected','8.0.3','24674464',0,'2026-01-24 17:07:09','1.0.0'),
(154,10,'vxrail','vxr-esxi-03.cairo.telecomegypt.corp','VxRail-Virtual-SAN-Cluster-0c2675f4-e898-43a7-a4d2-b59741d0c492','','10.19.170.227','Dell Inc.','VxRail E560F','Intel(R) Xeon(R) Gold 5218R CPU @ 2.10GHz',40,80,0.00,190.62,0.00,'poweredOn','connected','8.0.3','24674464',0,'2026-01-24 17:07:09','1.0.0'),
(155,10,'vxrail','vxr-esxi-02.cairo.telecomegypt.corp','VxRail-Virtual-SAN-Cluster-0c2675f4-e898-43a7-a4d2-b59741d0c492','','10.19.170.226','Dell Inc.','VxRail E560F','Intel(R) Xeon(R) Gold 5218R CPU @ 2.10GHz',40,80,0.00,190.62,0.00,'poweredOn','connected','8.0.3','24674464',0,'2026-01-24 17:07:09','1.0.0'),
(156,10,'vxrail','vxr-esxi-01.cairo.telecomegypt.corp','VxRail-Virtual-SAN-Cluster-0c2675f4-e898-43a7-a4d2-b59741d0c492','','10.19.170.225','Dell Inc.','VxRail E560F','Intel(R) Xeon(R) Gold 5218R CPU @ 2.10GHz',40,80,0.00,190.62,0.00,'poweredOn','connected','8.0.3','24674464',0,'2026-01-24 17:07:09','1.0.0');
/*!40000 ALTER TABLE `hosts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inventory_runs`
--

DROP TABLE IF EXISTS `inventory_runs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `inventory_runs` (
  `run_id` int(11) NOT NULL AUTO_INCREMENT,
  `vcenter_name` varchar(100) NOT NULL,
  `collection_time` datetime NOT NULL,
  `data_path` varchar(500) NOT NULL,
  `total_vms` int(11) DEFAULT 0,
  `total_hosts` int(11) DEFAULT 0,
  `total_clusters` int(11) DEFAULT 0,
  `total_datastores` int(11) DEFAULT 0,
  `status` varchar(20) DEFAULT 'completed',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `schema_version` varchar(20) DEFAULT '1.0.0',
  PRIMARY KEY (`run_id`),
  KEY `idx_vcenter_time` (`vcenter_name`,`collection_time`),
  KEY `idx_status` (`status`),
  KEY `idx_schema_version` (`schema_version`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inventory_runs`
--

LOCK TABLES `inventory_runs` WRITE;
/*!40000 ALTER TABLE `inventory_runs` DISABLE KEYS */;
INSERT INTO `inventory_runs` VALUES
(1,'CC_B7','2026-01-24 17:07:08','/root/vcenter_inventory_parallel_20260124_164221/CC_B7',0,0,0,0,'completed','2026-01-24 15:07:08','1.0.0'),
(2,'CC_DR','2026-01-24 17:07:08','/root/vcenter_inventory_parallel_20260124_164221/CC_DR',0,0,0,0,'completed','2026-01-24 15:07:08','1.0.0'),
(3,'D1','2026-01-24 17:07:08','/root/vcenter_inventory_parallel_20260124_164221/D1',0,0,0,0,'completed','2026-01-24 15:07:08','1.0.0'),
(4,'D2','2026-01-24 17:07:08','/root/vcenter_inventory_parallel_20260124_164221/D2',0,0,0,0,'completed','2026-01-24 15:07:08','1.0.0'),
(5,'DR','2026-01-24 17:07:09','/root/vcenter_inventory_parallel_20260124_164221/DR',0,0,0,0,'completed','2026-01-24 15:07:09','1.0.0'),
(6,'HPSM','2026-01-24 17:07:09','/root/vcenter_inventory_parallel_20260124_164221/HPSM',0,0,0,0,'completed','2026-01-24 15:07:09','1.0.0'),
(7,'Huawei','2026-01-24 17:07:09','/root/vcenter_inventory_parallel_20260124_164221/Huawei',0,0,0,0,'completed','2026-01-24 15:07:09','1.0.0'),
(8,'HX','2026-01-24 17:07:09','/root/vcenter_inventory_parallel_20260124_164221/HX',0,0,0,0,'completed','2026-01-24 15:07:09','1.0.0'),
(9,'UCS_DR','2026-01-24 17:07:09','/root/vcenter_inventory_parallel_20260124_164221/UCS_DR',0,0,0,0,'completed','2026-01-24 15:07:09','1.0.0'),
(10,'vxrail','2026-01-24 17:07:09','/root/vcenter_inventory_parallel_20260124_164221/vxrail',0,0,0,0,'completed','2026-01-24 15:07:09','1.0.0');
/*!40000 ALTER TABLE `inventory_runs` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER tr_schema_version_check 
BEFORE INSERT ON inventory_runs
FOR EACH ROW
BEGIN
    DECLARE v_latest_version VARCHAR(20);
    
    
    SELECT version_number INTO v_latest_version
    FROM schema_version
    ORDER BY applied_at DESC
    LIMIT 1;
    
    
    IF NEW.schema_version IS NULL THEN
        SET NEW.schema_version = v_latest_version;
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `schema_migrations`
--

DROP TABLE IF EXISTS `schema_migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `schema_migrations` (
  `migration_id` int(11) NOT NULL AUTO_INCREMENT,
  `migration_name` varchar(255) NOT NULL,
  `applied_at` timestamp NULL DEFAULT current_timestamp(),
  `success` tinyint(1) DEFAULT 1,
  `error_message` text DEFAULT NULL,
  `executed_by` varchar(100) DEFAULT user(),
  PRIMARY KEY (`migration_id`),
  KEY `idx_migration_name` (`migration_name`),
  KEY `idx_applied_at` (`applied_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `schema_migrations`
--

LOCK TABLES `schema_migrations` WRITE;
/*!40000 ALTER TABLE `schema_migrations` DISABLE KEYS */;
/*!40000 ALTER TABLE `schema_migrations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `schema_version`
--

DROP TABLE IF EXISTS `schema_version`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `schema_version` (
  `version_id` int(11) NOT NULL AUTO_INCREMENT,
  `version_number` varchar(20) NOT NULL,
  `version_description` text DEFAULT NULL,
  `applied_at` timestamp NULL DEFAULT current_timestamp(),
  `applied_by` varchar(100) DEFAULT user(),
  PRIMARY KEY (`version_id`),
  KEY `idx_version` (`version_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `schema_version`
--

LOCK TABLES `schema_version` WRITE;
/*!40000 ALTER TABLE `schema_version` DISABLE KEYS */;
/*!40000 ALTER TABLE `schema_version` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary table structure for view `v_cluster_capacity`
--

DROP TABLE IF EXISTS `v_cluster_capacity`;
/*!50001 DROP VIEW IF EXISTS `v_cluster_capacity`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_cluster_capacity` AS SELECT
 1 AS `Cluster Name`,
  1 AS `Datacenter`,
  1 AS `HA Enabled`,
  1 AS `DRS Enabled`,
  1 AS `VSAN Enabled`,
  1 AS `Host Count`,
  1 AS `CPU Cores`,
  1 AS `CPU Threads`,
  1 AS `Total CPU Capacity (GHz)`,
  1 AS `Total CPU Used (GHz)`,
  1 AS `Host Memory (GB)`,
  1 AS `Cluster Memory Capacity (GB)`,
  1 AS `Cluster Memory Used (GB)`,
  1 AS `Total Storage Capacity (GB)`,
  1 AS `Total Storage Used (GB)`,
  1 AS `CPU Usage %`,
  1 AS `Memory Usage %`,
  1 AS `Storage Usage %`,
  1 AS `Hosts` */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `v_current_inventory`
--

DROP TABLE IF EXISTS `v_current_inventory`;
/*!50001 DROP VIEW IF EXISTS `v_current_inventory`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_current_inventory` AS SELECT
 1 AS `run_id`,
  1 AS `vcenter_name`,
  1 AS `collection_time`,
  1 AS `data_path`,
  1 AS `schema_version`,
  1 AS `total_vms`,
  1 AS `total_hosts`,
  1 AS `total_clusters`,
  1 AS `total_datastores`,
  1 AS `total_memory_gb`,
  1 AS `total_disk_gb` */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `v_inventory_trends`
--

DROP TABLE IF EXISTS `v_inventory_trends`;
/*!50001 DROP VIEW IF EXISTS `v_inventory_trends`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_inventory_trends` AS SELECT
 1 AS `collection_date`,
  1 AS `vcenter_name`,
  1 AS `schema_version`,
  1 AS `total_vms`,
  1 AS `total_hosts`,
  1 AS `total_clusters`,
  1 AS `total_memory_gb`,
  1 AS `total_disk_gb` */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `v_vm_summary`
--

DROP TABLE IF EXISTS `v_vm_summary`;
/*!50001 DROP VIEW IF EXISTS `v_vm_summary`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_vm_summary` AS SELECT
 1 AS `vcenter_name`,
  1 AS `vm_name`,
  1 AS `power_state`,
  1 AS `host_name`,
  1 AS `cluster_name`,
  1 AS `num_cpu`,
  1 AS `memory_gb`,
  1 AS `guest_os`,
  1 AS `tools_status`,
  1 AS `disk_count`,
  1 AS `total_disk_gb`,
  1 AS `largest_disk_gb`,
  1 AS `thin_provisioned_disks`,
  1 AS `thick_disks`,
  1 AS `collection_time`,
  1 AS `schema_version` */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `vcenter_cluster_summary`
--

DROP TABLE IF EXISTS `vcenter_cluster_summary`;
/*!50001 DROP VIEW IF EXISTS `vcenter_cluster_summary`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `vcenter_cluster_summary` AS SELECT
 1 AS `vCenter Name`,
  1 AS `Cluster Name`,
  1 AS `Datacenter`,
  1 AS `HA Enabled`,
  1 AS `DRS Enabled`,
  1 AS `VSAN Enabled`,
  1 AS `Host Count`,
  1 AS `CPU Cores`,
  1 AS `CPU Threads`,
  1 AS `Total CPU Capacity (GHz)`,
  1 AS `Total CPU Used (GHz)`,
  1 AS `Host Memory (GB)`,
  1 AS `Cluster Memory Capacity (GB)`,
  1 AS `Cluster Memory Used (GB)`,
  1 AS `Total Storage Capacity (GB)`,
  1 AS `Total Storage Used (GB)`,
  1 AS `CPU Usage %`,
  1 AS `Memory Usage %`,
  1 AS `Storage Usage %`,
  1 AS `Hosts` */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `vcenter_clusters_summary`
--

DROP TABLE IF EXISTS `vcenter_clusters_summary`;
/*!50001 DROP VIEW IF EXISTS `vcenter_clusters_summary`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `vcenter_clusters_summary` AS SELECT
 1 AS `cluster_id`,
  1 AS `vcenter_name`,
  1 AS `cluster_name`,
  1 AS `datacenter_name`,
  1 AS `ha_enabled`,
  1 AS `drs_enabled`,
  1 AS `vsan_enabled`,
  1 AS `total_hosts`,
  1 AS `total_vms`,
  1 AS `cpu_capacity_ghz`,
  1 AS `cpu_used_ghz`,
  1 AS `cpu_usage_pct`,
  1 AS `memory_capacity_gb`,
  1 AS `memory_used_gb`,
  1 AS `memory_usage_pct`,
  1 AS `storage_capacity_gb`,
  1 AS `storage_used_gb`,
  1 AS `storage_usage_pct`,
  1 AS `collection_time` */;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `vcenters`
--

DROP TABLE IF EXISTS `vcenters`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `vcenters` (
  `vcenter_id` int(11) NOT NULL AUTO_INCREMENT,
  `vcenter_name` varchar(100) NOT NULL,
  `hostname` varchar(255) NOT NULL,
  `version` varchar(50) DEFAULT NULL,
  `last_collection` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `schema_version` varchar(20) DEFAULT '1.0.0',
  PRIMARY KEY (`vcenter_id`),
  UNIQUE KEY `vcenter_name` (`vcenter_name`),
  KEY `idx_vcenter_name` (`vcenter_name`),
  KEY `idx_schema_version` (`schema_version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vcenters`
--

LOCK TABLES `vcenters` WRITE;
/*!40000 ALTER TABLE `vcenters` DISABLE KEYS */;
/*!40000 ALTER TABLE `vcenters` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `virtual_machines`
--

DROP TABLE IF EXISTS `virtual_machines`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `virtual_machines` (
  `vm_id` int(11) NOT NULL AUTO_INCREMENT,
  `run_id` int(11) NOT NULL,
  `vcenter_name` varchar(100) NOT NULL,
  `vm_name` varchar(255) NOT NULL,
  `uuid` varchar(100) DEFAULT NULL,
  `host_name` varchar(255) DEFAULT NULL,
  `cluster_name` varchar(255) DEFAULT NULL,
  `datacenter_name` varchar(255) DEFAULT NULL,
  `power_state` varchar(20) DEFAULT NULL,
  `num_cpu` int(11) DEFAULT 0,
  `num_sockets` int(11) DEFAULT 0,
  `cores_per_socket` int(11) DEFAULT 0,
  `memory_gb` decimal(12,2) DEFAULT 0.00,
  `guest_os` varchar(255) DEFAULT NULL,
  `ip_address` varchar(50) DEFAULT NULL,
  `tools_status` varchar(50) DEFAULT NULL,
  `tools_version` varchar(50) DEFAULT NULL,
  `datastore` varchar(255) DEFAULT NULL,
  `disk_count` int(11) DEFAULT 0,
  `total_disk_gb` decimal(12,2) DEFAULT 0.00,
  `largest_disk_gb` decimal(12,2) DEFAULT 0.00,
  `thin_provisioned_disks` int(11) DEFAULT 0,
  `thick_disks` int(11) DEFAULT 0,
  `collection_time` datetime NOT NULL,
  `schema_version` varchar(20) DEFAULT '1.0.0',
  PRIMARY KEY (`vm_id`),
  UNIQUE KEY `unique_vm_run` (`run_id`,`vm_name`,`vcenter_name`),
  KEY `idx_vcenter_vm` (`vcenter_name`,`vm_name`),
  KEY `idx_host` (`host_name`),
  KEY `idx_cluster` (`cluster_name`),
  KEY `idx_run` (`run_id`),
  KEY `idx_schema_version` (`schema_version`),
  CONSTRAINT `virtual_machines_ibfk_1` FOREIGN KEY (`run_id`) REFERENCES `inventory_runs` (`run_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `virtual_machines`
--

LOCK TABLES `virtual_machines` WRITE;
/*!40000 ALTER TABLE `virtual_machines` DISABLE KEYS */;
/*!40000 ALTER TABLE `virtual_machines` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vm_disks`
--

DROP TABLE IF EXISTS `vm_disks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `vm_disks` (
  `disk_id` int(11) NOT NULL AUTO_INCREMENT,
  `vm_id` int(11) NOT NULL,
  `run_id` int(11) NOT NULL,
  `vcenter_name` varchar(100) NOT NULL,
  `vm_name` varchar(255) NOT NULL,
  `disk_label` varchar(100) DEFAULT NULL,
  `capacity_gb` decimal(12,2) DEFAULT NULL,
  `thin_provisioned` tinyint(1) DEFAULT 0,
  `disk_mode` varchar(50) DEFAULT NULL,
  `unit_number` int(11) DEFAULT NULL,
  `controller_key` int(11) DEFAULT NULL,
  `datastore_name` varchar(255) DEFAULT NULL,
  `collection_time` datetime NOT NULL,
  `schema_version` varchar(20) DEFAULT '1.0.0',
  PRIMARY KEY (`disk_id`),
  KEY `run_id` (`run_id`),
  KEY `idx_vm_disks` (`vm_id`,`run_id`),
  KEY `idx_vm_name` (`vcenter_name`,`vm_name`),
  KEY `idx_schema_version` (`schema_version`),
  CONSTRAINT `vm_disks_ibfk_1` FOREIGN KEY (`vm_id`) REFERENCES `virtual_machines` (`vm_id`) ON DELETE CASCADE,
  CONSTRAINT `vm_disks_ibfk_2` FOREIGN KEY (`run_id`) REFERENCES `inventory_runs` (`run_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vm_disks`
--

LOCK TABLES `vm_disks` WRITE;
/*!40000 ALTER TABLE `vm_disks` DISABLE KEYS */;
/*!40000 ALTER TABLE `vm_disks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Final view structure for view `v_cluster_capacity`
--

/*!50001 DROP VIEW IF EXISTS `v_cluster_capacity`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb3 */;
/*!50001 SET character_set_results     = utf8mb3 */;
/*!50001 SET collation_connection      = utf8mb3_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_cluster_capacity` AS select `c`.`cluster_name` AS `Cluster Name`,`c`.`datacenter_name` AS `Datacenter`,`c`.`ha_enabled` AS `HA Enabled`,`c`.`drs_enabled` AS `DRS Enabled`,`c`.`vsan_enabled` AS `VSAN Enabled`,count(`h`.`host_id`) AS `Host Count`,sum(`h`.`cpu_cores`) AS `CPU Cores`,sum(`h`.`cpu_threads`) AS `CPU Threads`,round(sum(`h`.`cpu_cores`) * 2.0,2) AS `Total CPU Capacity (GHz)`,0 AS `Total CPU Used (GHz)`,round(avg(`h`.`memory_total_gb`),2) AS `Host Memory (GB)`,round(sum(`h`.`memory_total_gb`),2) AS `Cluster Memory Capacity (GB)`,round(sum(`h`.`memory_used_gb`),2) AS `Cluster Memory Used (GB)`,NULL AS `Total Storage Capacity (GB)`,NULL AS `Total Storage Used (GB)`,0 AS `CPU Usage %`,round(case when sum(`h`.`memory_total_gb`) > 0 then sum(`h`.`memory_used_gb`) / sum(`h`.`memory_total_gb`) * 100 else 0 end,2) AS `Memory Usage %`,NULL AS `Storage Usage %`,group_concat(`h`.`host_name` order by `h`.`host_name` ASC separator ', ') AS `Hosts` from (`clusters` `c` left join `hosts` `h` on(`c`.`cluster_name` = `h`.`cluster_name` and `c`.`vcenter_name` = `h`.`vcenter_name`)) group by `c`.`cluster_name`,`c`.`datacenter_name`,`c`.`ha_enabled`,`c`.`drs_enabled`,`c`.`vsan_enabled` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_current_inventory`
--

/*!50001 DROP VIEW IF EXISTS `v_current_inventory`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb3 */;
/*!50001 SET character_set_results     = utf8mb3 */;
/*!50001 SET collation_connection      = utf8mb3_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_current_inventory` AS select `vr`.`run_id` AS `run_id`,`vr`.`vcenter_name` AS `vcenter_name`,`vr`.`collection_time` AS `collection_time`,`vr`.`data_path` AS `data_path`,`vr`.`schema_version` AS `schema_version`,count(distinct `vm`.`vm_id`) AS `total_vms`,count(distinct `h`.`host_id`) AS `total_hosts`,count(distinct `c`.`cluster_id`) AS `total_clusters`,count(distinct `ds`.`datastore_id`) AS `total_datastores`,round(sum(`vm`.`memory_gb`),2) AS `total_memory_gb`,round(sum(`vm`.`total_disk_gb`),2) AS `total_disk_gb` from ((((`inventory_runs` `vr` left join `virtual_machines` `vm` on(`vr`.`run_id` = `vm`.`run_id`)) left join `hosts` `h` on(`vr`.`run_id` = `h`.`run_id`)) left join `clusters` `c` on(`vr`.`run_id` = `c`.`run_id`)) left join `datastores` `ds` on(`vr`.`run_id` = `ds`.`run_id`)) where `vr`.`collection_time` = (select max(`inventory_runs`.`collection_time`) from `inventory_runs` where `inventory_runs`.`vcenter_name` = `vr`.`vcenter_name`) group by `vr`.`run_id`,`vr`.`vcenter_name`,`vr`.`collection_time`,`vr`.`data_path`,`vr`.`schema_version` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_inventory_trends`
--

/*!50001 DROP VIEW IF EXISTS `v_inventory_trends`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb3 */;
/*!50001 SET character_set_results     = utf8mb3 */;
/*!50001 SET collation_connection      = utf8mb3_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_inventory_trends` AS select cast(`vr`.`collection_time` as date) AS `collection_date`,`vr`.`vcenter_name` AS `vcenter_name`,`vr`.`schema_version` AS `schema_version`,count(distinct `vm`.`vm_id`) AS `total_vms`,count(distinct `h`.`host_id`) AS `total_hosts`,count(distinct `c`.`cluster_id`) AS `total_clusters`,round(sum(`vm`.`memory_gb`),2) AS `total_memory_gb`,round(sum(`vm`.`total_disk_gb`),2) AS `total_disk_gb` from (((`inventory_runs` `vr` left join `virtual_machines` `vm` on(`vr`.`run_id` = `vm`.`run_id`)) left join `hosts` `h` on(`vr`.`run_id` = `h`.`run_id`)) left join `clusters` `c` on(`vr`.`run_id` = `c`.`run_id`)) group by cast(`vr`.`collection_time` as date),`vr`.`vcenter_name`,`vr`.`schema_version` order by cast(`vr`.`collection_time` as date) desc */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `v_vm_summary`
--

/*!50001 DROP VIEW IF EXISTS `v_vm_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb3 */;
/*!50001 SET character_set_results     = utf8mb3 */;
/*!50001 SET collation_connection      = utf8mb3_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `v_vm_summary` AS select `vm`.`vcenter_name` AS `vcenter_name`,`vm`.`vm_name` AS `vm_name`,`vm`.`power_state` AS `power_state`,`vm`.`host_name` AS `host_name`,`vm`.`cluster_name` AS `cluster_name`,`vm`.`num_cpu` AS `num_cpu`,`vm`.`memory_gb` AS `memory_gb`,`vm`.`guest_os` AS `guest_os`,`vm`.`tools_status` AS `tools_status`,`vm`.`disk_count` AS `disk_count`,`vm`.`total_disk_gb` AS `total_disk_gb`,`vm`.`largest_disk_gb` AS `largest_disk_gb`,`vm`.`thin_provisioned_disks` AS `thin_provisioned_disks`,`vm`.`thick_disks` AS `thick_disks`,`vm`.`collection_time` AS `collection_time`,`vm`.`schema_version` AS `schema_version` from `virtual_machines` `vm` where `vm`.`collection_time` = (select max(`virtual_machines`.`collection_time`) from `virtual_machines` where `virtual_machines`.`vcenter_name` = `vm`.`vcenter_name` and `virtual_machines`.`vm_name` = `vm`.`vm_name`) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vcenter_cluster_summary`
--

/*!50001 DROP VIEW IF EXISTS `vcenter_cluster_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb3 */;
/*!50001 SET character_set_results     = utf8mb3 */;
/*!50001 SET collation_connection      = utf8mb3_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vcenter_cluster_summary` AS select `c`.`vcenter_name` AS `vCenter Name`,`c`.`cluster_name` AS `Cluster Name`,`c`.`datacenter_name` AS `Datacenter`,`c`.`ha_enabled` AS `HA Enabled`,`c`.`drs_enabled` AS `DRS Enabled`,`c`.`vsan_enabled` AS `VSAN Enabled`,`c`.`total_hosts` AS `Host Count`,sum(`h`.`cpu_cores`) AS `CPU Cores`,sum(`h`.`cpu_threads`) AS `CPU Threads`,`c`.`cpu_capacity_ghz` AS `Total CPU Capacity (GHz)`,`c`.`cpu_used_ghz` AS `Total CPU Used (GHz)`,sum(`h`.`memory_total_gb`) AS `Host Memory (GB)`,`c`.`memory_capacity_gb` AS `Cluster Memory Capacity (GB)`,`c`.`memory_used_gb` AS `Cluster Memory Used (GB)`,`c`.`storage_capacity_gb` AS `Total Storage Capacity (GB)`,`c`.`storage_used_gb` AS `Total Storage Used (GB)`,`c`.`cpu_usage_pct` AS `CPU Usage %`,`c`.`memory_usage_pct` AS `Memory Usage %`,`c`.`storage_usage_pct` AS `Storage Usage %`,group_concat(distinct `h`.`host_name` order by `h`.`host_name` ASC separator ', ') AS `Hosts` from (`clusters` `c` left join `hosts` `h` on(`c`.`cluster_name` = `h`.`cluster_name` and `c`.`vcenter_name` = `h`.`vcenter_name`)) group by `c`.`cluster_id`,`c`.`vcenter_name`,`c`.`cluster_name`,`c`.`datacenter_name`,`c`.`ha_enabled`,`c`.`drs_enabled`,`c`.`vsan_enabled`,`c`.`total_hosts`,`c`.`cpu_capacity_ghz`,`c`.`cpu_used_ghz`,`c`.`memory_capacity_gb`,`c`.`memory_used_gb`,`c`.`storage_capacity_gb`,`c`.`storage_used_gb`,`c`.`cpu_usage_pct`,`c`.`memory_usage_pct`,`c`.`storage_usage_pct` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vcenter_clusters_summary`
--

/*!50001 DROP VIEW IF EXISTS `vcenter_clusters_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb3 */;
/*!50001 SET character_set_results     = utf8mb3 */;
/*!50001 SET collation_connection      = utf8mb3_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `vcenter_clusters_summary` AS select `clusters`.`cluster_id` AS `cluster_id`,`clusters`.`vcenter_name` AS `vcenter_name`,`clusters`.`cluster_name` AS `cluster_name`,`clusters`.`datacenter_name` AS `datacenter_name`,`clusters`.`ha_enabled` AS `ha_enabled`,`clusters`.`drs_enabled` AS `drs_enabled`,`clusters`.`vsan_enabled` AS `vsan_enabled`,`clusters`.`total_hosts` AS `total_hosts`,`clusters`.`total_vms` AS `total_vms`,`clusters`.`cpu_capacity_ghz` AS `cpu_capacity_ghz`,`clusters`.`cpu_used_ghz` AS `cpu_used_ghz`,`clusters`.`cpu_usage_pct` AS `cpu_usage_pct`,`clusters`.`memory_capacity_gb` AS `memory_capacity_gb`,`clusters`.`memory_used_gb` AS `memory_used_gb`,`clusters`.`memory_usage_pct` AS `memory_usage_pct`,`clusters`.`storage_capacity_gb` AS `storage_capacity_gb`,`clusters`.`storage_used_gb` AS `storage_used_gb`,`clusters`.`storage_usage_pct` AS `storage_usage_pct`,`clusters`.`collection_time` AS `collection_time` from `clusters` */;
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

-- Dump completed on 2026-03-25 10:07:08
