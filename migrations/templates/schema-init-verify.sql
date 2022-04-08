/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

DELIMITER $$

CREATE PROCEDURE `sp_fail`()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;  -- rollback any error in the transaction
    END;

    START TRANSACTION;


-- MySQL dump 10.13  Distrib 5.7.33, for Linux (x86_64)
--
-- Host: ota-field-db.cobodw8no5wx.us-east-1.rds.amazonaws.com    Database: ota_db
-- ------------------------------------------------------
-- Server version 5.7.22-log

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;


CREATE TABLE IF NOT EXISTS `DATABASECHANGELOG` (
  `ID` varchar(255) NOT NULL,
  `AUTHOR` varchar(255) NOT NULL,
  `FILENAME` varchar(255) NOT NULL,
  `DATEEXECUTED` datetime NOT NULL,
  `ORDEREXECUTED` int(11) NOT NULL,
  `EXECTYPE` varchar(10) NOT NULL,
  `MD5SUM` varchar(35) DEFAULT NULL,
  `DESCRIPTION` varchar(255) DEFAULT NULL,
  `COMMENTS` varchar(255) DEFAULT NULL,
  `TAG` varchar(255) DEFAULT NULL,
  `LIQUIBASE` varchar(20) DEFAULT NULL,
  `CONTEXTS` varchar(255) DEFAULT NULL,
  `LABELS` varchar(255) DEFAULT NULL,
  `DEPLOYMENT_ID` varchar(10) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `DATABASECHANGELOGLOCK` (
  `ID` int(11) NOT NULL,
  `LOCKED` bit(1) NOT NULL,
  `LOCKGRANTED` datetime DEFAULT NULL,
  `LOCKEDBY` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`ID`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `devices` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `oem` varchar(20) NOT NULL,
  `ota_id` int(20) unsigned NOT NULL,
  `dsn` varchar(255) NOT NULL COMMENT 'size 255 is copied from ADS DB schema dump',
  `status` varchar(30) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  `error_code` varchar(255) DEFAULT NULL COMMENT 'from ADS',
  PRIMARY KEY (`id`),
  UNIQUE KEY `unx_devices__oem_otaId_dsn` (`oem`,`ota_id`,`dsn`),
  KEY `idx_devices__dsn` (`dsn`)
) ENGINE=InnoDB AUTO_INCREMENT=494422 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `history` (
  `id` int(20) unsigned NOT NULL AUTO_INCREMENT,
  `oem` varchar(20) NOT NULL,
  `ota_id` int(20) unsigned NOT NULL,
  `actions` varchar(300) DEFAULT NULL,
  `timestamp` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `error` int(11) DEFAULT NULL,
  `device_processed` varchar(100) DEFAULT NULL COMMENT 'format inside code is "%s / %s" ',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=257976535 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `images` (
  `id` int(20) unsigned NOT NULL AUTO_INCREMENT,
  `model` varchar(64) NOT NULL,
  `hashed_version` varchar(128) DEFAULT NULL,
  `version` varchar(255) DEFAULT NULL,
  `file_location` varchar(500) DEFAULT NULL,
  `file_size` bigint(20) DEFAULT NULL,
  `check_sum` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `uploaded_at` datetime DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `user_id` varchar(40) DEFAULT NULL,
  `source` varchar(15) DEFAULT NULL,
  `base_mod_img_model` varchar(64) DEFAULT NULL,
  `base_mod_img_version` varchar(255) DEFAULT NULL,
  `from_mod_img_version` varchar(255) DEFAULT NULL,
  `semantic_version` varchar(64) DEFAULT NULL,
  `internal` tinyint(1) DEFAULT NULL,
  `homekit` tinyint(1) DEFAULT NULL,
  `oem` varchar(20) DEFAULT NULL,
  `type` varchar(30) DEFAULT NULL,
  `property_name` varchar(100) DEFAULT NULL,
  `is_full_image` tinyint(1) DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `unx_images__oem_type_model_hashedVersion_propertyName` (`oem`,`type`,`model`,`hashed_version`,`property_name`)
) ENGINE=InnoDB AUTO_INCREMENT=13629 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `oems` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `oem` varchar(20) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unx_oems__oem` (`oem`)
) ENGINE=InnoDB AUTO_INCREMENT=3017 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `otas` (
  `id` int(20) unsigned NOT NULL AUTO_INCREMENT,
  `legacy_id` int(20) unsigned DEFAULT NULL,
  `oem` varchar(20) NOT NULL,
  `type` varchar(30) NOT NULL,
  `model` varchar(64) NOT NULL,
  `oem_model` varchar(64) DEFAULT NULL,
  `version` varchar(255) DEFAULT NULL,
  `from_host_img_version` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `command` varchar(32) DEFAULT NULL,
  `intelligent` tinyint(1) DEFAULT NULL,
  `lan_ota` tinyint(1) DEFAULT NULL,
  `pending` int(11) DEFAULT '0',
  `errors` int(11) DEFAULT '0',
  `status` varchar(20) DEFAULT NULL,
  `batch_status` varchar(20) DEFAULT NULL,
  `started_on` datetime DEFAULT NULL,
  `stopped_on` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `spark_id` bigint(20) DEFAULT NULL,
  `rule_id` varchar(40) DEFAULT NULL,
  `user_id` varchar(40) DEFAULT NULL,
  `is_online` tinyint(1) DEFAULT NULL,
  `is_registered` tinyint(1) DEFAULT NULL,
  `check_version` tinyint(1) DEFAULT NULL,
  `property_name` varchar(100) DEFAULT NULL,
  `image_id` int(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unx_otas__legacyId_oem` (`legacy_id`,`oem`)
) ENGINE=InnoDB AUTO_INCREMENT=23384 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `rdb_migrations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(150) DEFAULT NULL,
  `total_target_size` bigint(20) DEFAULT NULL,
  `data_processed_count` bigint(20) DEFAULT NULL,
  `status` varchar(30) DEFAULT NULL,
  `note` varchar(50) DEFAULT NULL,
  `started_at` datetime DEFAULT NULL,
  `stopped_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=10498 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `throttles` (
  `id` int(20) unsigned NOT NULL AUTO_INCREMENT,
  `oem` varchar(20) NOT NULL,
  `threshold` int(11) DEFAULT NULL,
  `queued` int(11) DEFAULT NULL,
  `recount_queued_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `unx_throttles__oem` (`oem`)
) ENGINE=InnoDB AUTO_INCREMENT=3058 DEFAULT CHARSET=utf8;


/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

END$$

DELIMITER ;

DROP PROCEDURE sp_fail;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;
