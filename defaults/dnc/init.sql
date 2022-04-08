-- MySQL dump 10.13  Distrib 5.7.33, for Linux (x86_64)
--
-- Host: ads-field-db-57.cobodw8no5wx.us-east-1.rds.amazonaws.com    Database: ads_field
-- ------------------------------------------------------
-- Server version   5.7.17-log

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

CREATE TABLE IF NOT EXISTS `access_tokens` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device_id` int(11) DEFAULT NULL,
  `token` varchar(255) DEFAULT NULL,
  `expires_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_access_tokens_on_token` (`token`),
  UNIQUE KEY `index_access_tokens_on_device_id` (`device_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1060594 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `access_tokens_backup` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device_id` int(11) DEFAULT NULL,
  `token` varchar(255) DEFAULT NULL,
  `expires_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_access_tokens_on_token` (`token`),
  KEY `index_access_tokens_on_token_and_device_id` (`token`,`device_id`),
  KEY `index_access_tokens_on_device_id` (`device_id`)
) ENGINE=InnoDB AUTO_INCREMENT=324314565 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `access_tokens_big` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device_id` int(11) DEFAULT NULL,
  `token` varchar(255) DEFAULT NULL,
  `expires_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_access_tokens_on_token` (`token`),
  KEY `index_access_tokens_on_token_and_device_id` (`token`,`device_id`),
  KEY `index_access_tokens_on_device_id` (`device_id`)
) ENGINE=InnoDB AUTO_INCREMENT=322978051 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `addrs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device_id` int(11) DEFAULT NULL,
  `street` varchar(255) DEFAULT NULL,
  `city` varchar(255) DEFAULT NULL,
  `state` varchar(255) DEFAULT NULL,
  `country` varchar(255) DEFAULT NULL,
  `zip` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_addrs_on_device_id` (`device_id`)
) ENGINE=InnoDB AUTO_INCREMENT=17971 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `alert_histories` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device_id` int(11) DEFAULT NULL,
  `property_id` int(11) DEFAULT NULL,
  `property_value` varchar(255) DEFAULT NULL,
  `property_data_updated_at_device_tz` datetime DEFAULT NULL,
  `property_data_updated_at` datetime DEFAULT NULL,
  `trigger_id` int(11) DEFAULT NULL,
  `trigger_triggered_at` datetime DEFAULT NULL,
  `trigger_app_id` int(11) DEFAULT NULL,
  `alert_type` varchar(255) DEFAULT NULL,
  `alert_content` text,
  `sent_at` datetime DEFAULT NULL,
  `raw_message` text,
  `user_id` int(11) DEFAULT NULL,
  `oem` varchar(255) DEFAULT NULL,
  `property_name` varchar(255) DEFAULT NULL,
  `property_description` varchar(255) DEFAULT NULL,
  `trigger_description` varchar(255) DEFAULT NULL,
  `trigger_app_description` varchar(255) DEFAULT NULL,
  `content_description` varchar(255) DEFAULT NULL,
  `source_type` varchar(255) DEFAULT NULL,
  `error` tinyint(1) DEFAULT NULL,
  `error_message` text,
  PRIMARY KEY (`id`),
  KEY `index_alert_histories_on_device_id` (`device_id`),
  KEY `idx_sent_at` (`sent_at`)
) ENGINE=InnoDB AUTO_INCREMENT=322813602 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `ch_device_watermarks` (
  `device_id` int(11) NOT NULL,
  `event_time` datetime NOT NULL,
  `num_rows` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `cmds` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `cmd_type` varchar(255) DEFAULT NULL,
  `resource` varchar(255) DEFAULT NULL,
  `uri` varchar(255) DEFAULT NULL,
  `method` varchar(255) DEFAULT NULL,
  `device_id` int(11) DEFAULT NULL,
  `ack` tinyint(1) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `data` varchar(512) DEFAULT NULL,
  `fetched_at` datetime DEFAULT NULL,
  `acked_at` datetime DEFAULT NULL,
  `ack_status` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_cmds_on_device_id_and_ack` (`device_id`,`ack`)
) ENGINE=InnoDB AUTO_INCREMENT=74235664 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `connection_history_time_shards` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `status` varchar(255) DEFAULT NULL,
  `event_time` datetime NOT NULL,
  `device_id` int(11) NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`,`event_time`),
  KEY `index_connection_history_time_shards_on_event_time` (`event_time`),
  KEY `index_connection_history_time_shards_on_device_id` (`device_id`),
  KEY `con_history_ts_composite` (`device_id`,`event_time`)
) ENGINE=InnoDB AUTO_INCREMENT=10634237644 DEFAULT CHARSET=utf8
/*!50100 PARTITION BY RANGE (MONTH(event_time))
(PARTITION p1 VALUES LESS THAN (2) ENGINE = InnoDB,
 PARTITION p2 VALUES LESS THAN (3) ENGINE = InnoDB,
 PARTITION p3 VALUES LESS THAN (4) ENGINE = InnoDB,
 PARTITION p4 VALUES LESS THAN (5) ENGINE = InnoDB,
 PARTITION p5 VALUES LESS THAN (6) ENGINE = InnoDB,
 PARTITION p6 VALUES LESS THAN (7) ENGINE = InnoDB,
 PARTITION p7 VALUES LESS THAN (8) ENGINE = InnoDB,
 PARTITION p8 VALUES LESS THAN (9) ENGINE = InnoDB,
 PARTITION p9 VALUES LESS THAN (10) ENGINE = InnoDB,
 PARTITION p10 VALUES LESS THAN (11) ENGINE = InnoDB,
 PARTITION p11 VALUES LESS THAN (12) ENGINE = InnoDB,
 PARTITION p12 VALUES LESS THAN (13) ENGINE = InnoDB) */;


CREATE TABLE IF NOT EXISTS `connection_info` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device_id` int(11) DEFAULT NULL,
  `technology` varchar(255) DEFAULT NULL,
  `network_operator` varchar(255) DEFAULT NULL,
  `network_name` varchar(255) DEFAULT NULL,
  `subscription_id` varchar(255) DEFAULT NULL,
  `base_station` varchar(255) DEFAULT NULL,
  `rssi` int(11) DEFAULT NULL,
  `last_cell_connection_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `transport_type` varchar(255) NOT NULL DEFAULT 'http',
  `message_version` int(11) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_connection_info_on_device_id` (`device_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2615104 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `data` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device_id` int(11) DEFAULT NULL,
  `key` varchar(255) DEFAULT NULL,
  `value` longtext,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `from_template` tinyint(1) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_data_on_device_id_and_key` (`device_id`,`key`),
  KEY `index_data_on_device_id` (`device_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2029836 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `datapoint_data` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `datapoint_id` int(11) DEFAULT NULL,
  `key` varchar(255) DEFAULT NULL,
  `value` mediumtext,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_datapoint_data_on_datapoint_id` (`datapoint_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `datapoints` (
  `id` varchar(255) NOT NULL,
  `property_id` int(11) DEFAULT NULL,
  `trigger_id` int(11) DEFAULT NULL,
  `val_int` int(11) DEFAULT NULL,
  `val_string` mediumtext,
  `val_decimal` decimal(20,2) DEFAULT NULL,
  `val_float` float DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `val_stream` longblob,
  `fetched_at` datetime DEFAULT NULL,
  `closed` tinyint(1) DEFAULT NULL,
  `discarded` tinyint(1) DEFAULT '0',
  `echo` tinyint(1) DEFAULT '0',
  `user_id` int(11) DEFAULT NULL,
  `ack_message` int(11) DEFAULT NULL,
  `ack_status` int(11) DEFAULT NULL,
  `acked_at` datetime DEFAULT NULL,
  `ack_timeUUID` text,
  `created_at_from_device` datetime DEFAULT NULL,
  `user_uuid` varchar(255) DEFAULT NULL,
  `post_user_uuid` varchar(255) DEFAULT NULL,
  `property_name` varchar(255) DEFAULT NULL,
  `dsn` varchar(255) DEFAULT NULL,
  `generated_at` varchar(255) DEFAULT NULL,
  `generated_from` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_datapoints_on_property_id` (`property_id`),
  KEY `index_datapoints_on_fetched_at_and_closed` (`fetched_at`,`closed`),
  KEY `index_datapoints_on_created_at_and_updated_at` (`created_at`,`updated_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `datapoints_old` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `property_id` int(11) DEFAULT NULL,
  `trigger_id` int(11) DEFAULT NULL,
  `val_int` int(11) DEFAULT NULL,
  `val_string` text CHARACTER SET latin1,
  `val_decimal` decimal(20,2) DEFAULT NULL,
  `val_float` float DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `val_stream` longblob,
  `fetched_at` datetime DEFAULT NULL,
  `closed` tinyint(1) DEFAULT NULL,
  `discarded` tinyint(1) DEFAULT '0',
  `echo` tinyint(1) DEFAULT '0',
  `user_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_datapoints_on_property_id` (`property_id`),
  KEY `index_datapoints_on_fetched_at_and_closed` (`fetched_at`,`closed`),
  KEY `index_datapoints_on_created_at_and_updated_at` (`created_at`,`updated_at`)
) ENGINE=InnoDB AUTO_INCREMENT=379697048 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `delayed_jobs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `priority` int(11) DEFAULT '0',
  `attempts` int(11) DEFAULT '0',
  `handler` mediumtext,
  `last_error` mediumtext,
  `run_at` datetime DEFAULT NULL,
  `locked_at` datetime DEFAULT NULL,
  `failed_at` datetime DEFAULT NULL,
  `locked_by` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `delayed_jobs_priority` (`priority`,`run_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `devices` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `product_name` varchar(255) DEFAULT NULL,
  `registered` tinyint(1) DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL,
  `last_post_at` datetime DEFAULT NULL,
  `model` varchar(255) DEFAULT NULL,
  `sw_version` varchar(255) DEFAULT NULL,
  `api_major` int(11) DEFAULT NULL,
  `api_minor` int(11) DEFAULT NULL,
  `last_get_at` datetime DEFAULT NULL,
  `pinged_at` datetime DEFAULT NULL,
  `ping_attempted_at` datetime DEFAULT NULL,
  `ip` varchar(255) DEFAULT NULL,
  `time_offset` int(11) DEFAULT NULL,
  `dsn` varchar(255) DEFAULT NULL,
  `authenticated` tinyint(1) DEFAULT NULL,
  `enable_ssl` tinyint(1) DEFAULT NULL,
  `todo_pending` tinyint(1) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `regtoken` varchar(255) DEFAULT NULL,
  `lan_ip` varchar(255) DEFAULT NULL,
  `ans_server` varchar(255) DEFAULT NULL,
  `ads_server` varchar(255) DEFAULT NULL,
  `ans_enabled` tinyint(1) DEFAULT NULL,
  `dom_at` datetime DEFAULT NULL,
  `mac` varchar(255) DEFAULT NULL,
  `manuf_model` varchar(255) DEFAULT NULL,
  `manuf_sn` varchar(255) DEFAULT NULL,
  `oem_model` varchar(255) DEFAULT NULL,
  `ans_cipher_key` mediumtext,
  `ans_key_expires_at` datetime DEFAULT NULL,
  `setup_token` varchar(255) DEFAULT NULL,
  `template_id` int(11) DEFAULT NULL,
  `oem` varchar(32) DEFAULT NULL,
  `log_enabled` tinyint(1) DEFAULT '0',
  `ssid` varchar(255) DEFAULT NULL,
  `force_location` tinyint(1) DEFAULT '0',
  `registration_type` varchar(255) DEFAULT NULL,
  `reg_start_time` datetime DEFAULT NULL,
  `provisional` tinyint(1) DEFAULT '0',
  `module_updated_at` datetime DEFAULT NULL,
  `encrypted_private_key` mediumtext,
  `enable_ip_loc` tinyint(1) DEFAULT NULL,
  `enable_wifi_loc` tinyint(1) DEFAULT NULL,
  `setup_mode` tinyint(1) DEFAULT NULL,
  `setup_mode_fetched_at` datetime DEFAULT NULL,
  `connected_at` datetime DEFAULT NULL,
  `current_location_id` int(11) DEFAULT NULL,
  `enable_setup_loc` tinyint(1) DEFAULT NULL,
  `do_not_track_loc` tinyint(1) DEFAULT NULL,
  `connection_status` varchar(255) DEFAULT NULL,
  `registrable` tinyint(1) DEFAULT '1',
  `regtoken_created_at` datetime DEFAULT NULL,
  `as_device_id` int(11) DEFAULT NULL,
  `as_device_type` varchar(255) DEFAULT NULL,
  `hwsig` varchar(255) DEFAULT NULL,
  `homekit` varchar(255) DEFAULT NULL,
  `last_fetched_dp_id` varchar(255) DEFAULT NULL,
  `wifi_setup_key` varchar(255) DEFAULT NULL,
  `ans_internal_server` varchar(255) DEFAULT NULL,
  `previous_location_id` int(11) DEFAULT NULL,
  `activated_at` datetime DEFAULT NULL,
  `registered_at` datetime DEFAULT NULL,
  `unregistered_at` datetime DEFAULT NULL,
  `user_uuid` varchar(255) DEFAULT NULL,
  `oem_authentication_failed_at` datetime DEFAULT NULL,
  `connect_path` varchar(255) DEFAULT NULL,
  `unique_hardware_id` varchar(255) DEFAULT NULL,
  `connection_status_updated_at` datetime DEFAULT NULL,
  `connectivity` varchar(255) DEFAULT NULL,
  `imei` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_unique_devices_on_dsn` (`dsn`),
  KEY `index_devices_on_user_id` (`user_id`),
  KEY `index_devices_on_regtoken` (`regtoken`),
  KEY `index_devices_on_as_device_type` (`as_device_type`),
  KEY `index_devices_on_as_device_id` (`as_device_id`),
  KEY `index_devices_on_mac` (`mac`),
  KEY `index_devices_on_template_id` (`template_id`),
  KEY `index_devices_on_oem_and_hardware_address` (`oem`(8),`unique_hardware_id`),
  KEY `reg_devices` (`ip`,`reg_start_time`,`registration_type`),
  KEY `reg_devices_last_get` (`ip`,`registered`,`last_get_at`,`registration_type`),
  KEY `index_devices_on_setup_token` (`setup_token`),
  KEY `index_devices_on_imei` (`imei`),
  KEY `index_devices_on_oem` (`oem`(8)),
  KEY `index_devices_on_oem_and_oem_model` (`oem`,`oem_model`)
) ENGINE=InnoDB AUTO_INCREMENT=28570533 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `devices_groups` (
  `device_id` int(11) DEFAULT NULL,
  `group_id` int(11) DEFAULT NULL,
  KEY `index_devices_groups_on_group_id_and_device_id` (`group_id`,`device_id`),
  KEY `index_devices_groups_on_device_id_and_group_id` (`device_id`,`group_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `discoveries` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device_id` int(11) NOT NULL,
  `oem` text NOT NULL,
  `last_discovered_by` int(11) NOT NULL,
  `last_discovered_at` datetime NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_discoveries_on_device_id` (`device_id`),
  KEY `index_discoveries_on_last_discovered_by_and_oem` (`last_discovered_by`,`oem`(8))
) ENGINE=InnoDB AUTO_INCREMENT=1089 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `feed_types` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `feed_type` varchar(50) NOT NULL,
  `feed_type_description` varchar(255) DEFAULT NULL,
  `feed_data` varchar(50) NOT NULL,
  `feed_data_description` varchar(255) DEFAULT NULL,
  `base_type` varchar(25) NOT NULL,
  `unit` varchar(10) NOT NULL,
  `intervals_in_minutes` varchar(255) NOT NULL,
  `params` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_feed_types_on_feed_type_and_feed_data` (`feed_type`,`feed_data`)
) ENGINE=InnoDB AUTO_INCREMENT=1018 DEFAULT CHARSET=utf8;

--
-- Dumping data for table `feed_types`
--

/*!40000 ALTER TABLE `feed_types` DISABLE KEYS */;
INSERT INTO `feed_types` VALUES (1,'weather_condition','Current weather','temp_f','Temperature in Fahrenheit','decimal','F','2,5,30,60,120','ZIP'),(2,'weather_condition','Current weather','temp_c','Temperature in Celsius','decimal','C','2,5,30,60,120','ZIP'),(3,'weather_condition','Current weather','relative_humidity','Relative humidity','decimal','%','2,5,30,60,120','ZIP'),(4,'weather_condition','Current weather','weather_condition','Weather Condition','string','Unknown','2,5,30,60,120','ZIP'),(5,'weather_forecast','Weather forecast','temp_f','Temperature in Fahrenheit','decimal','F','2,5,360,720,1440','ZIP'),(6,'weather_forecast','Weather forecast','temp_c','Temperature in Celsius','decimal','C','2,5,360,720,1440','ZIP'),(7,'weather_forecast','Weather forecast','relative_humidity','Relative humidity','decimal','%','2,5,360,720,1440','ZIP'),(8,'air_quality','Air Quality','pm2.5','PM2.5','decimal','µg/m3','2,5,360,720,1440','ZIP'),(9,'air_quality','Air Quality','pm10','PM10','decimal','µg/m3','2,5,360,720,1440','ZIP'),(10,'air_quality','Air Quality','co','Carbon Monoxide (CO)','decimal','ppm','2,5,360,720,1440','ZIP'),(11,'air_quality','Air Quality','o3','Ozone (O3)','decimal','ppm','2,5,360,720,1440','ZIP'),(12,'air_quality','Air Quality','no2','Nitrogen Dioxide (NO2)','decimal','ppm','2,5,360,720,1440','ZIP'),(13,'air_quality','Air Quality','so2','Sulphur Dioxide (SO2)','decimal','ppm','2,5,360,720,1440','ZIP'),(14,'weather_condition','Current weather','sunrise','Sunrise Time','string','24H','1440','ZIP'),(15,'weather_condition','Current weather','sunset','Sunset Time','string','24H','1440','ZIP');
/*!40000 ALTER TABLE `feed_types` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `gateways` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `as_gateway_id` int(11) DEFAULT NULL,
  `as_gateway_type` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_gateways_on_as_gateway_id_and_as_gateway_type` (`as_gateway_id`,`as_gateway_type`)
) ENGINE=InnoDB AUTO_INCREMENT=425553 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `groups` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `user_uuid` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=19330 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `lan_ota` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device_id` int(11) DEFAULT NULL,
  `ota_type` varchar(255) DEFAULT NULL,
  `ota_size` int(11) DEFAULT NULL,
  `ota_deploy_url` varchar(255) DEFAULT NULL,
  `ota_checksum` int(11) DEFAULT NULL,
  `ota_source` varchar(255) DEFAULT NULL,
  `encrypted_image_url` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `version` varchar(255) DEFAULT NULL,
  `secure_image` longblob,
  `status` tinyint(1) DEFAULT '0',
  `reason` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `lan_shared_secrets` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device_id` int(11) DEFAULT NULL,
  `lanip_key_id` int(11) DEFAULT '0',
  `lanip_key` varchar(255) DEFAULT NULL,
  `lanip_key_lifetime` int(11) DEFAULT NULL,
  `keep_alive` int(11) DEFAULT NULL,
  `fetched_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `prev_lanip_key` varchar(255) DEFAULT NULL,
  `auto_sync` tinyint(1) DEFAULT NULL,
  `prev_lanip_key_id` int(11) DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `index_lan_shared_secrets_on_device_id` (`device_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2045600 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `locations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device_id` int(11) DEFAULT NULL,
  `provider` varchar(255) DEFAULT NULL,
  `lat` decimal(10,6) DEFAULT NULL,
  `long` decimal(10,6) DEFAULT NULL,
  `ip` varchar(255) DEFAULT NULL,
  `wifi_scan` mediumtext,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `ap_ssid` varchar(255) DEFAULT NULL,
  `locality` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_locations_on_device_id_and_provider` (`device_id`,`provider`)
) ENGINE=InnoDB AUTO_INCREMENT=256326555 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `locations_temp_new` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device_id` int(11) DEFAULT NULL,
  `provider` varchar(255) DEFAULT NULL,
  `lat` decimal(10,6) DEFAULT NULL,
  `long` decimal(10,6) DEFAULT NULL,
  `ip` varchar(255) DEFAULT NULL,
  `wifi_scan` mediumtext,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `ap_ssid` varchar(255) DEFAULT NULL,
  `locality` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_locations_on_device_id_and_provider` (`device_id`,`provider`)
) ENGINE=InnoDB AUTO_INCREMENT=4450 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `log_levels` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device_id` int(11) NOT NULL,
  `all_debug` tinyint(1) DEFAULT '0',
  `all_debug2` tinyint(1) DEFAULT '0',
  `all_metric` tinyint(1) DEFAULT '0',
  `client_debug` tinyint(1) DEFAULT '0',
  `client_debug2` tinyint(1) DEFAULT '0',
  `client_metric` tinyint(1) DEFAULT '0',
  `conf_debug` tinyint(1) DEFAULT '0',
  `conf_debug2` tinyint(1) DEFAULT '0',
  `conf_metric` tinyint(1) DEFAULT '0',
  `dnss_debug` tinyint(1) DEFAULT '0',
  `dnss_debug2` tinyint(1) DEFAULT '0',
  `dnss_metric` tinyint(1) DEFAULT '0',
  `mod_debug` tinyint(1) DEFAULT '0',
  `mod_debug2` tinyint(1) DEFAULT '0',
  `mod_metric` tinyint(1) DEFAULT '0',
  `netsim_debug` tinyint(1) DEFAULT '0',
  `netsim_debug2` tinyint(1) DEFAULT '0',
  `netsim_metric` tinyint(1) DEFAULT '0',
  `server_debug` tinyint(1) DEFAULT '0',
  `server_debug2` tinyint(1) DEFAULT '0',
  `server_metric` tinyint(1) DEFAULT '0',
  `ssl_debug` tinyint(1) DEFAULT '0',
  `ssl_debug2` tinyint(1) DEFAULT '0',
  `ssl_metric` tinyint(1) DEFAULT '0',
  `wifi_debug` tinyint(1) DEFAULT '0',
  `wifi_debug2` tinyint(1) DEFAULT '0',
  `wifi_metric` tinyint(1) DEFAULT '0',
  `log_client_debug` tinyint(1) DEFAULT '0',
  `log_client_debug2` tinyint(1) DEFAULT '0',
  `log_client_metric` tinyint(1) DEFAULT '0',
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `all_info` tinyint(1) DEFAULT '1',
  `client_info` tinyint(1) DEFAULT '1',
  `conf_info` tinyint(1) DEFAULT '1',
  `dnss_info` tinyint(1) DEFAULT '1',
  `mod_info` tinyint(1) DEFAULT '1',
  `netsim_info` tinyint(1) DEFAULT '1',
  `server_info` tinyint(1) DEFAULT '1',
  `ssl_info` tinyint(1) DEFAULT '1',
  `wifi_info` tinyint(1) DEFAULT '1',
  `log_client_info` tinyint(1) DEFAULT '1',
  PRIMARY KEY (`id`),
  KEY `index_log_levels_on_device_id` (`device_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4846690 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `nodes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `power` int(11) DEFAULT NULL,
  `ntwkaddr` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `gateway_id` int(11) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `interface` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_nodes_on_gateway_id` (`gateway_id`)
) ENGINE=InnoDB AUTO_INCREMENT=256952 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `notification_app_parameters` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `notification_app_id` int(11) NOT NULL,
  `param_name` varchar(255) NOT NULL,
  `param_value` varchar(255) NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_notification_app_parameters_on_notification_app_id` (`notification_app_id`),
  KEY `idx_napp_param_name_value` (`param_name`,`param_value`)
) ENGINE=InnoDB AUTO_INCREMENT=19830094 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `notification_apps` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `notification_id` int(11) NOT NULL,
  `app_type` varchar(255) NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `nickname` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_notification_apps_on_notification_id` (`notification_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4022267 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `notifications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device_id` int(11) DEFAULT NULL,
  `url` varchar(255) DEFAULT NULL,
  `username` varchar(255) DEFAULT NULL,
  `password` varchar(255) DEFAULT NULL,
  `notification_type` varchar(255) NOT NULL,
  `message` mediumtext,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `threshold` int(11) DEFAULT '0',
  `last_status_id` bigint(20) DEFAULT NULL,
  `device_nickname` varchar(255) DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL,
  `template_key` text,
  `subdevice_key` text,
  `user_uuid` varchar(255) DEFAULT NULL,
  `active` tinyint(1) DEFAULT '1',
  PRIMARY KEY (`id`),
  KEY `index_notifications_on_device_id` (`device_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1282345 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `oem_settings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `oem_id` varchar(255) DEFAULT NULL,
  `trigger_apps` tinyint(1) DEFAULT NULL,
  `notifications` tinyint(1) DEFAULT '0',
  `created_by` varchar(255) DEFAULT NULL,
  `updated_by` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_oem_settings_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=90 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `permit_denied_roles` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `scopeable_type` varchar(255) DEFAULT NULL,
  `scopeable_id` int(11) DEFAULT NULL,
  `operation` varchar(255) DEFAULT NULL,
  `role` varchar(255) DEFAULT NULL,
  `oem_id` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `scopeable_unique_by_role` (`scopeable_type`,`scopeable_id`,`role`),
  KEY `scopeable_key` (`scopeable_type`,`scopeable_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3542 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `properties` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `type` varchar(255) DEFAULT NULL,
  `base_type` varchar(255) DEFAULT NULL,
  `read_only` tinyint(1) DEFAULT NULL,
  `sampled` tinyint(1) DEFAULT NULL,
  `unit` varchar(255) DEFAULT NULL,
  `device_id` int(11) DEFAULT NULL,
  `scope` varchar(255) DEFAULT NULL,
  `last_data_id` int(11) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `direction` varchar(255) DEFAULT NULL,
  `track_only_changes` tinyint(1) DEFAULT '0',
  `publish` int(11) DEFAULT '0',
  `display_name` varchar(255) DEFAULT NULL,
  `host_sw_version` tinyint(1) DEFAULT '0',
  `time_series` tinyint(1) DEFAULT '0',
  `publish_rtp` int(11) DEFAULT '0',
  `derived` tinyint(1) DEFAULT '0',
  `subdevice_key` varchar(255) DEFAULT NULL,
  `template_key` varchar(255) DEFAULT NULL,
  `feed_type` varchar(255) DEFAULT NULL,
  `feed_interval` int(11) DEFAULT NULL,
  `feed_params` varchar(255) DEFAULT NULL,
  `feed_data` varchar(255) DEFAULT NULL,
  `scheduled_at` datetime DEFAULT NULL,
  `ack_enabled` tinyint(1) DEFAULT '0',
  `last_fetch_id` varchar(255) DEFAULT NULL,
  `retention_days` int(11) DEFAULT NULL,
  `smart_home_skill` varchar(255) DEFAULT NULL,
  `mime_type` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_unique_prop_name` (`name`,`device_id`,`direction`),
  KEY `index_properties_on_base_type_and_data_updated_at` (`base_type`),
  KEY `index_properties_on_device_id` (`device_id`),
  KEY `index_properties_on_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=334578451 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `property_data` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `property_id` int(11) DEFAULT NULL,
  `key` varchar(255) DEFAULT NULL,
  `value` mediumtext,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_property_data_on_property_id` (`property_id`)
) ENGINE=InnoDB AUTO_INCREMENT=15289316 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `provisioned_devices` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `provision_key` varchar(255) DEFAULT NULL,
  `dsn` varchar(255) DEFAULT NULL,
  `signature_random` varchar(8) DEFAULT NULL,
  `modulemaker_model` varchar(255) DEFAULT NULL,
  `modulemaker_version` varchar(255) DEFAULT NULL,
  `allow_provision` tinyint(1) DEFAULT '0',
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_provisioned_devices_on_dsn` (`dsn`),
  KEY `modulemaker_model_version` (`modulemaker_model`,`modulemaker_version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `provisions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `oem` varchar(255) DEFAULT NULL,
  `public_key` text,
  `provision_key` varchar(255) DEFAULT NULL,
  `provisioned_count` int(11) DEFAULT '0',
  `user_uuid` varchar(255) DEFAULT NULL,
  `modulemaker_oem_id` int(11) DEFAULT NULL,
  `disabled` tinyint(1) DEFAULT '0',
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_provisions_on_provision_key` (`provision_key`),
  KEY `index_provisions_on_oem` (`oem`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `queue_jobs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `job_type` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `params` mediumtext,
  `sync` tinyint(1) DEFAULT '0',
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `queue_id` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_queue_jobs_on_name_and_params` (`name`,`params`(30))
) ENGINE=InnoDB AUTO_INCREMENT=44540012 DEFAULT CHARSET=utf8;

--
-- Dumping data for table `queue_jobs`
--

/*!40000 ALTER TABLE `queue_jobs` DISABLE KEYS */;
INSERT INTO `queue_jobs` VALUES (1,'LanSupport::ScheduledExpireSharedSecret','every','1d','{}',1,'2020-03-11 13:07:37','2020-03-11 13:07:37',NULL);
/*!40000 ALTER TABLE `queue_jobs` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `revisions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device_id` int(11) DEFAULT NULL,
  `hw` varchar(16) DEFAULT '',
  `om` varchar(16) DEFAULT '',
  `sw` varchar(16) DEFAULT '',
  `rg` varchar(16) DEFAULT '',
  `ls` varchar(16) DEFAULT '',
  `ln` varchar(16) DEFAULT '',
  `tz` varchar(16) DEFAULT '',
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `mm` varchar(255) NOT NULL DEFAULT '',
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_revisions_on_device_id` (`device_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3881218 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `role_label_hierarchies` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `key` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `role_name` varchar(255) DEFAULT NULL,
  `role_label_id` int(11) DEFAULT NULL,
  `parent_hierarchy_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_role_label_hierarchies_on_role_label_id` (`role_label_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `role_labels` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `role_name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `key` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `device_id` int(11) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `namespace` varchar(255) DEFAULT NULL,
  `template_key` text,
  `subdevice_key` text,
  `from_template` tinyint(1) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_role_labels_on_device_id` (`device_id`)
) ENGINE=InnoDB AUTO_INCREMENT=170489 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `schedule_actions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `base_type` varchar(255) DEFAULT NULL,
  `val_int` int(11) DEFAULT NULL,
  `val_string` varchar(255) DEFAULT NULL,
  `val_decimal` decimal(8,2) DEFAULT NULL,
  `val_float` float DEFAULT NULL,
  `val_stream` blob,
  `schedule_id` int(11) NOT NULL,
  `property_id` int(11) DEFAULT NULL,
  `in_range` tinyint(1) DEFAULT '0',
  `at_start` tinyint(1) DEFAULT '0',
  `at_end` tinyint(1) DEFAULT '0',
  `type` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `property_name` varchar(255) DEFAULT NULL,
  `active` tinyint(1) DEFAULT '1',
  PRIMARY KEY (`id`),
  KEY `index_schedule_actions_on_schedule_id` (`schedule_id`)
) ENGINE=InnoDB AUTO_INCREMENT=43941171 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `schedule_data` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `schedule_id` int(11) DEFAULT NULL,
  `key` varchar(255) DEFAULT NULL,
  `value` mediumtext,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_schedule_data_on_schedule_id` (`schedule_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3949 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `schedules` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `version` varchar(255) DEFAULT '1',
  `name` varchar(255) DEFAULT NULL,
  `utc` tinyint(1) DEFAULT '0',
  `start_date` varchar(255) DEFAULT '',
  `end_date` varchar(255) DEFAULT '',
  `days_of_week` varchar(255) DEFAULT '---\n- 1\n- 2\n- 3\n- 4\n- 5\n- 6\n- 7\n',
  `days_of_month` varchar(255) DEFAULT '---\n- 1\n- 2\n- 3\n- 4\n- 5\n- 6\n- 7\n- 8\n- 9\n- 10\n- 11\n- 12\n- 13\n- 14\n- 15\n- 16\n- 17\n- 18\n- 19\n- 20\n- 21\n- 22\n- 23\n- 24\n- 25\n- 26\n- 27\n- 28\n- 29\n- 30\n- 31\n',
  `months_of_year` varchar(255) DEFAULT '---\n- 1\n- 2\n- 3\n- 4\n- 5\n- 6\n- 7\n- 8\n- 9\n- 10\n- 11\n- 12\n',
  `day_occur_of_month` varchar(255) DEFAULT NULL,
  `start_time_each_day` varchar(255) NOT NULL,
  `end_time_each_day` varchar(255) DEFAULT '',
  `duration` int(11) DEFAULT NULL,
  `time_before_end` varchar(255) DEFAULT NULL,
  `interval` int(11) DEFAULT NULL,
  `direction` varchar(255) NOT NULL,
  `active` tinyint(1) DEFAULT '1',
  `device_id` int(11) NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `fetched_at` datetime DEFAULT NULL,
  `cleared` tinyint(1) DEFAULT '0',
  `fixed_actions` tinyint(1) DEFAULT '0',
  `display_name` varchar(255) DEFAULT NULL,
  `template_key` text,
  `subdevice_key` text,
  PRIMARY KEY (`id`),
  KEY `index_schedules_on_device_id` (`device_id`),
  KEY `index_schedules_on_direction` (`direction`),
  KEY `index_schedules_on_fetched_at` (`fetched_at`)
) ENGINE=InnoDB AUTO_INCREMENT=20602459 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `schema_migrations` (
  `version` varchar(255) NOT NULL,
  UNIQUE KEY `unique_schema_migrations` (`version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

/*!40000 ALTER TABLE `schema_migrations` DISABLE KEYS */;
INSERT INTO `schema_migrations` VALUES ('20110702011143'),('20110703160735'),('20110703162615'),('20110703174129'),('20110727025134'),('20110728204144'),('20110730214420'),('20110804225218'),('20110814201557'),('20110820170703'),('20110916201106'),('20111006223711'),('20120114203454'),('20120114205100'),('20120606190637'),('20120625152202'),('20120628154643'),('20120702150211'),('20120702150229'),('20120703004122'),('20120703191856'),('20120703195333'),('20120708022425'),('20120827161218'),('20120829235322'),('20120905181435'),('20120910163237'),('20120911205114'),('20120919003546'),('20120919141918'),('20120919183612'),('20120919185631'),('20120927225236'),('20121002185508'),('20121003205009'),('20121016010914'),('20121018142624'),('20121019171048'),('20121023040247'),('20121025223247'),('20121030142924'),('20121031202031'),('20121101142027'),('20121102010745'),('20121102174229'),('20121107182754'),('20121114194813'),('20121119144444'),('20121122022209'),('20121122144844'),('20121122172439'),('20121130193828'),('20121203025528'),('20121207170036'),('20121210145813'),('20121211000635'),('20121214065410'),('20121217203313'),('20121217223012'),('20121219025136'),('20130119003320'),('20130123143818'),('20130123175721'),('20130127022744'),('20130213214346'),('20130219210953'),('20130221001512'),('20130318205932'),('20130405193249'),('20130412194325'),('20130416164611'),('20130417221414'),('20130507232328'),('20130509162443'),('20130509215050'),('20130515143835'),('20130520145514'),('20130522194409'),('20130525071633'),('20130528214350'),('20130529234551'),('20130604003553'),('20130604210148'),('20130611184210'),('20130612202652'),('20130614205841'),('20130618141857'),('20130619133327'),('20130619133351'),('20130619173636'),('20130708190110'),('20130708190736'),('20130708224635'),('20130709012743'),('20130711210735'),('20130711212117'),('20130711212147'),('20130722202443'),('20130723213637'),('20130724005420'),('20130726054702'),('20130726203045'),('20130802175908'),('20130802212158'),('20130807061626'),('20130813213148'),('20130820010540'),('20130820195515'),('20130820200259'),('20130822002108'),('20130823230821'),('20130905232948'),('20130910203109'),('20130917150307'),('20130918134251'),('20130920214016'),('20131002182025'),('20131003223440'),('20131022163333'),('20131106131525'),('20131106132348'),('20131109002735'),('20131116013423'),('20131119232114'),('20131120230623'),('20131122140953'),('20131126192206'),('20131127222251'),('20131210213603'),('20131211014932'),('20131211015153'),('20131217225253'),('20131218183633'),('20131223144514'),('20140111003043'),('20140111003519'),('20140111003734'),('20140217181336'),('20140219150425'),('20140220193040'),('20140220193115'),('20140225170001'),('20140304222245'),('20140313194359'),('20140320180517'),('20140409180433'),('20140411215421'),('20140430213544'),('20140501005752'),('20140515013826'),('20140523202229'),('20140602235254'),('20140603144732'),('20140603152829'),('20140606030014'),('20140606030043'),('20140612163708'),('20140701234333'),('20140703200755'),('20140703224151'),('20140708213839'),('20140710184319'),('20140711022731'),('20140714180437'),('20140715211421'),('20140717154226'),('20140725231634'),('20140801191133'),('20140808195156'),('20140809170518'),('20140820014414'),('20140820182508'),('20140904185619'),('20140908221430'),('20140912162340'),('20140917195542'),('20141001202355'),('20141002200819'),('20141003165014'),('20141003204752'),('20141027151536'),('20141027151604'),('20141104233625'),('20141106015144'),('20141119005147'),('20141127143018'),('20141127150353'),('20141216202805'),('20141219050854'),('20141230184452'),('20141230184533'),('20150115221256'),('20150116191023'),('20150123184406'),('20150202150833'),('20150202183012'),('20150210012617'),('20150213175213'),('20150213180126'),('20150219204707'),('20150219204932'),('20150224002210'),('20150226160415'),('20150227131834'),('20150313203601'),('20150313223158'),('20150316224715'),('20150319175309'),('20150319233849'),('20150326222342'),('20150326224545'),('20150326225252'),('20150408224524'),('20150410222627'),('20150410224255'),('20150413182111'),('20150413182146'),('20150413235548'),('20150420014408'),('20150420143122'),('20150429201202'),('20150429201252'),('20150504231700'),('20150504231903'),('20150511160739'),('20150511214910'),('20150601231114'),('20150602181640'),('20150602204337'),('20150602205322'),('20150602230543'),('20150603221823'),('20150604202840'),('20150604212908'),('20150605201145'),('20150609232459'),('20150610011421'),('20150615181940'),('20150622191415'),('20150623011018'),('20150629232027'),('20150629232142'),('20150630174213'),('20150701003027'),('20150701043253'),('20150702204232'),('20150716153604'),('20150720204416'),('20150720220127'),('20150721184221'),('20150722151531'),('20150727184944'),('20150728224051'),('20150803154743'),('20150803215305'),('20150813184458'),('20150818231405'),('20150819173054'),('20150827172243'),('20150901191329'),('20151027201918'),('20151209011244'),('20151210212554'),('20151222232015'),('20160111171745'),('20160114142714'),('20160122193819'),('20160122194047'),('20160122194207'),('20160218154512'),('20160218155243'),('20160222044658'),('20160225213924'),('20160226100108'),('20160226154832'),('20160227044946'),('20160229063145'),('20160229084948'),('20160317203344'),('20160425191716'),('20160505215747'),('20160518224651'),('20160520235801'),('20160621211246'),('20160624185536'),('20160715071017'),('20160718152844'),('20160719180509'),('20160721143949'),('20160724123953'),('20160805190816'),('20160823212906'),('20160826215508'),('20160912215729'),('20160914112403'),('20160920055434'),('20160921002912'),('20160926205548'),('20161010009418'),('20161024021421'),('20161025009418'),('20161108011614'),('20161108153053'),('20161112200444'),('20170107100645'),('20170112043417'),('20170120000211'),('20170126195410'),('20170316183922'),('20170407212019'),('20170516230053'),('20170606204738'),('20170620214304'),('20170621161436'),('20170711010203'),('20170726010101'),('20170728010101'),('20171109165122'),('20171109200530'),('20171109203431'),('20180530130154'),('20180801102052'),('20180918210807'),('20181112181427'),('20181116211946'),('20181121112239'),('20181207103907'),('20181207124753'),('20190222095407'),('20190226083208'),('20190309061543'),('20190422075806'),('20190516082559'),('20190711071900'),('20190717101718'),('20190816194020'),('20191004194030'),('20191025160251'),('20191125065134'),('20200221092108');
/*!40000 ALTER TABLE `schema_migrations` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `serial_nums` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `current` int(11) DEFAULT NULL,
  `base` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=132 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `smart_home_skills` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  `intents` varchar(255) NOT NULL,
  `base_type` varchar(25) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_smart_home_skills_on_intents` (`intents`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8;

/*!40000 ALTER TABLE `smart_home_skills` DISABLE KEYS */;
INSERT INTO `smart_home_skills` VALUES (1,'on_off','turnOn,turnOff','integer','to turn on, and turn off a targer device property'),(2,'variable_percentage','setPercentage,incrementPercentage,decrementPercentage','decimal','to set, increment, and decrement a target device property by a percentage'),(3,'variable_temperature','setTargetTemperature,incrementTargetTemperature,decrementTargetTemperature','decimal','to set, increment, and decrement a target device temperature property');
/*!40000 ALTER TABLE `smart_home_skills` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `subdevice_data` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `subdevice_id` int(11) DEFAULT NULL,
  `key` varchar(255) DEFAULT NULL,
  `value` mediumtext,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_subdevice_data_on_subdevice_id` (`subdevice_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `subdevice_templates` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device_id` int(11) DEFAULT NULL,
  `subdevice_id` int(11) DEFAULT NULL,
  `template_id` int(11) DEFAULT NULL,
  `template_key` varchar(255) DEFAULT NULL,
  `version` varchar(255) DEFAULT NULL,
  `subdevice_key` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_subdevice_templates_on_device_id` (`device_id`),
  KEY `index_subdevice_templates_on_subdevice_key` (`subdevice_key`),
  KEY `index_subdevice_templates_on_subdevice_id` (`subdevice_id`),
  KEY `index_subdevice_templates_on_template_key` (`template_key`)
) ENGINE=InnoDB AUTO_INCREMENT=1276100 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `subdevices` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `node_id` int(11) DEFAULT NULL,
  `address` text,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_subdevices_on_node_id` (`node_id`)
) ENGINE=InnoDB AUTO_INCREMENT=329983 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `tag_hierarchies` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `key` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `role_name` varchar(255) DEFAULT NULL,
  `tag_id` int(11) DEFAULT NULL,
  `parent_hierarchy_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_tag_hierarchies_on_tag_id` (`tag_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `taggings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `taggable_type` varchar(255) DEFAULT NULL,
  `taggable_id` int(11) DEFAULT NULL,
  `tag_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_taggings_on_tag_id` (`tag_id`),
  KEY `index_taggings_on_taggable_id_and_taggable_type` (`taggable_id`,`taggable_type`)
) ENGINE=InnoDB AUTO_INCREMENT=79909 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `tags` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `key` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `namespace` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_tags_on_key` (`key`)
) ENGINE=InnoDB AUTO_INCREMENT=79909 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `template_data` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `template_id` int(11) DEFAULT NULL,
  `key` varchar(255) DEFAULT NULL,
  `value` mediumtext,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_template_data_on_template_id` (`template_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `template_denied_roles` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `template_property_id` int(11) DEFAULT NULL,
  `operation` varchar(255) DEFAULT NULL,
  `role` varchar(255) DEFAULT NULL,
  `oem_id` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_template_role_scopes_on_template_property_id` (`template_property_id`),
  KEY `index_template_denied_roles_on_template_property_id` (`template_property_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2268 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `template_notification_app_parameters` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `template_notification_app_id` int(11) DEFAULT NULL,
  `param_name` varchar(255) DEFAULT NULL,
  `param_value` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_template_notif_app_params_on_template_notification_app_id` (`template_notification_app_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1167 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `template_notification_apps` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `template_notification_id` int(11) DEFAULT NULL,
  `app_type` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `nickname` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_template_notification_apps_on_template_notification_id` (`template_notification_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1067 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `template_notifications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `template_id` int(11) DEFAULT NULL,
  `url` varchar(255) DEFAULT NULL,
  `username` varchar(255) DEFAULT NULL,
  `password` varchar(255) DEFAULT NULL,
  `notification_type` varchar(255) DEFAULT NULL,
  `message` mediumtext,
  `threshold` int(11) DEFAULT NULL,
  `last_status_id` int(11) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `device_nickname` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_template_notifications_on_template_id` (`template_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1157 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `template_properties` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `template_id` int(11) NOT NULL,
  `type` varchar(255) DEFAULT NULL,
  `base_type` varchar(255) DEFAULT NULL,
  `data_updated_at` datetime DEFAULT NULL,
  `direction` varchar(255) DEFAULT NULL,
  `last_data_id` int(11) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `read_only` tinyint(1) DEFAULT NULL,
  `sampled` tinyint(1) DEFAULT NULL,
  `scope` varchar(255) DEFAULT NULL,
  `unit` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `track_only_changes` tinyint(1) DEFAULT '0',
  `display_name` varchar(255) DEFAULT NULL,
  `host_sw_version` tinyint(1) DEFAULT '0',
  `time_series` tinyint(1) DEFAULT '0',
  `feed_type` varchar(255) DEFAULT NULL,
  `feed_data` varchar(255) DEFAULT NULL,
  `feed_interval` int(11) DEFAULT NULL,
  `feed_params` varchar(255) DEFAULT NULL,
  `ack_enabled` tinyint(1) DEFAULT NULL,
  `comment` varchar(255) DEFAULT NULL,
  `template_retention_days` int(11) DEFAULT NULL,
  `smart_home_skill` varchar(255) DEFAULT NULL,
  `mime_type` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_template_properties_on_template_id` (`template_id`)
) ENGINE=InnoDB AUTO_INCREMENT=885123 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `template_property_data` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `template_property_id` int(11) DEFAULT NULL,
  `key` varchar(255) DEFAULT NULL,
  `value` mediumtext,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_template_property_data_on_template_property_id` (`template_property_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `template_role_label_hierarchies` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `key` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `role_name` varchar(255) DEFAULT NULL,
  `template_role_label_id` int(11) DEFAULT NULL,
  `parent_hierarchy_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_template_role_label_hierarchies_on_template_role_label_id` (`template_role_label_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `template_role_labels` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `role_name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `template_id` int(11) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `key` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_template_role_labels_on_template_id` (`template_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1301 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `template_schedule_actions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `base_type` varchar(255) DEFAULT NULL,
  `val_int` int(11) DEFAULT NULL,
  `val_string` varchar(255) DEFAULT NULL,
  `val_decimal` decimal(8,2) DEFAULT NULL,
  `val_float` float DEFAULT NULL,
  `val_stream` blob,
  `template_schedule_id` int(11) NOT NULL,
  `property_id` int(11) DEFAULT NULL,
  `property_name` varchar(255) DEFAULT NULL,
  `in_range` tinyint(1) DEFAULT '0',
  `at_start` tinyint(1) DEFAULT '0',
  `at_end` tinyint(1) DEFAULT '0',
  `active` tinyint(1) DEFAULT '1',
  `type` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_template_schedule_actions_on_template_schedule_id` (`template_schedule_id`)
) ENGINE=InnoDB AUTO_INCREMENT=22138 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `template_schedule_data` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `template_schedule_id` int(11) DEFAULT NULL,
  `key` varchar(255) DEFAULT NULL,
  `value` mediumtext,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_template_schedule_data_on_template_schedule_id` (`template_schedule_id`)
) ENGINE=InnoDB AUTO_INCREMENT=161 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `template_schedules` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `version` varchar(255) DEFAULT '1',
  `name` varchar(255) DEFAULT NULL,
  `utc` tinyint(1) DEFAULT '0',
  `start_date` varchar(255) DEFAULT '',
  `end_date` varchar(255) DEFAULT '',
  `days_of_week` varchar(255) DEFAULT '---\n- 1\n- 2\n- 3\n- 4\n- 5\n- 6\n- 7\n',
  `days_of_month` varchar(255) DEFAULT '---\n- 1\n- 2\n- 3\n- 4\n- 5\n- 6\n- 7\n- 8\n- 9\n- 10\n- 11\n- 12\n- 13\n- 14\n- 15\n- 16\n- 17\n- 18\n- 19\n- 20\n- 21\n- 22\n- 23\n- 24\n- 25\n- 26\n- 27\n- 28\n- 29\n- 30\n- 31\n',
  `months_of_year` varchar(255) DEFAULT '---\n- 1\n- 2\n- 3\n- 4\n- 5\n- 6\n- 7\n- 8\n- 9\n- 10\n- 11\n- 12\n',
  `day_occur_of_month` varchar(255) DEFAULT NULL,
  `start_time_each_day` varchar(255) NOT NULL,
  `end_time_each_day` varchar(255) DEFAULT '',
  `duration` int(11) DEFAULT NULL,
  `time_before_end` varchar(255) DEFAULT '',
  `interval` int(11) DEFAULT NULL,
  `direction` varchar(255) NOT NULL,
  `template_id` int(11) NOT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `fixed_actions` tinyint(1) DEFAULT '0',
  `active` tinyint(1) DEFAULT '1',
  PRIMARY KEY (`id`),
  KEY `index_template_schedules_on_template_id` (`template_id`)
) ENGINE=InnoDB AUTO_INCREMENT=12678 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `template_trigger_apps` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `template_trigger_id` int(11) DEFAULT NULL,
  `username` varchar(255) DEFAULT NULL,
  `param1` varchar(255) DEFAULT NULL,
  `param2` varchar(255) DEFAULT NULL,
  `param3` varchar(255) DEFAULT NULL,
  `param4` varchar(255) DEFAULT NULL,
  `param5` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `repeat_freq` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_template_trigger_apps_on_template_trigger_id` (`template_trigger_id`)
) ENGINE=InnoDB AUTO_INCREMENT=37 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `template_triggers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `template_property_id` int(11) DEFAULT NULL,
  `device_nickname` varchar(255) DEFAULT NULL,
  `property_nickname` varchar(255) DEFAULT NULL,
  `app_name` varchar(255) DEFAULT NULL,
  `app_id` int(11) DEFAULT NULL,
  `compare_type` varchar(255) DEFAULT NULL,
  `period` varchar(255) DEFAULT NULL,
  `trigger_type` varchar(255) DEFAULT NULL,
  `trigger_service` varchar(255) DEFAULT NULL,
  `trigger_params` varchar(255) DEFAULT NULL,
  `app_service` varchar(255) DEFAULT NULL,
  `app_params` varchar(255) DEFAULT NULL,
  `datapoint_id` int(11) DEFAULT NULL,
  `base_type` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `triggered_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_template_triggers_on_property_id_and_nickname` (`template_property_id`,`property_nickname`)
) ENGINE=InnoDB AUTO_INCREMENT=1407 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `templates` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `visibility` varchar(255) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `tags` varchar(255) DEFAULT NULL,
  `model` varchar(255) DEFAULT NULL,
  `product_class` varchar(255) DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL,
  `oem` mediumtext,
  `url` varchar(255) DEFAULT NULL,
  `username` varchar(255) DEFAULT NULL,
  `password` varchar(255) DEFAULT NULL,
  `on_connect` tinyint(1) DEFAULT NULL,
  `ip_change` tinyint(1) DEFAULT NULL,
  `registration_type` varchar(255) DEFAULT NULL,
  `lanip_enabled` tinyint(1) DEFAULT NULL,
  `lanip_keep_alive` int(11) DEFAULT NULL,
  `lanip_lifetime` int(11) DEFAULT NULL,
  `lanip_auto_sync` tinyint(1) DEFAULT NULL,
  `version` varchar(255) DEFAULT '*',
  `product_name` varchar(255) DEFAULT NULL,
  `template_type` varchar(255) DEFAULT NULL,
  `gateway_type` varchar(255) DEFAULT NULL,
  `cluster_id` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `homekit` varchar(255) DEFAULT NULL,
  `template_key` varchar(255) DEFAULT NULL,
  `sunrise_sunset_supported` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=70080 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `temporary_access_tokens` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device_id` int(11) DEFAULT NULL,
  `token` varchar(255) DEFAULT NULL,
  `expires_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_access_tokens_on_token` (`token`),
  UNIQUE KEY `index_access_tokens_on_device_id` (`device_id`)
) ENGINE=InnoDB AUTO_INCREMENT=677954 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `time_zones` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `utc_offset` varchar(255) DEFAULT NULL,
  `dst` tinyint(1) DEFAULT '0',
  `dst_active` tinyint(1) DEFAULT '0',
  `dst_next_change_date` varchar(255) DEFAULT NULL,
  `device_id` int(11) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `dst_next_change_time` varchar(255) DEFAULT NULL,
  `tz_id` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_time_zones_on_device_id` (`device_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3776484 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `trigger_apps` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `trigger_id` int(11) DEFAULT NULL,
  `username` varchar(255) DEFAULT NULL,
  `param1` varchar(255) DEFAULT NULL,
  `param2` varchar(255) DEFAULT NULL,
  `param3` varchar(255) DEFAULT NULL,
  `param4` varchar(255) DEFAULT NULL,
  `param5` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `email_template_id` varchar(255) DEFAULT NULL,
  `email_subject` varchar(255) DEFAULT NULL,
  `email_body_html` varchar(10000) DEFAULT NULL,
  `triggered_at` datetime DEFAULT NULL,
  `push_sound` varchar(255) DEFAULT NULL,
  `push_mdata` varchar(255) DEFAULT NULL,
  `nickname` varchar(255) DEFAULT NULL,
  `contact_id` int(11) DEFAULT NULL,
  `acceptance_token` varchar(255) DEFAULT NULL,
  `accepted` tinyint(1) DEFAULT NULL,
  `acceptance_at` datetime DEFAULT NULL,
  `requires_acceptance` tinyint(1) DEFAULT NULL,
  `rejection_token` varchar(255) DEFAULT NULL,
  `repeat_freq` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_trigger_apps_on_trigger_id` (`trigger_id`),
  KEY `index_trigger_apps_on_contact_id` (`contact_id`)
) ENGINE=InnoDB AUTO_INCREMENT=61525849 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `triggers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `property_id` int(11) DEFAULT NULL,
  `device_nickname` varchar(255) DEFAULT NULL,
  `property_nickname` varchar(255) DEFAULT NULL,
  `app_name` varchar(255) DEFAULT NULL,
  `app_id` int(11) DEFAULT NULL,
  `compare_type` varchar(255) DEFAULT NULL,
  `period` varchar(255) DEFAULT NULL,
  `trigger_type` varchar(255) DEFAULT NULL,
  `trigger_service` varchar(255) DEFAULT NULL,
  `trigger_params` varchar(255) DEFAULT NULL,
  `app_service` varchar(255) DEFAULT NULL,
  `app_params` varchar(255) DEFAULT NULL,
  `datapoint_id` int(11) DEFAULT NULL,
  `base_type` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `triggered_at` datetime DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL,
  `active` tinyint(1) DEFAULT '1',
  `user_uuid` varchar(255) DEFAULT NULL,
  `property_name` varchar(255) DEFAULT NULL,
  `dsn` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_triggers_on_property_id_and_property_nickname` (`property_id`,`property_nickname`),
  KEY `index_triggers_on_property_id` (`property_id`),
  KEY `index_triggers_on_dsn_and_property_name` (`dsn`,`property_name`),
  KEY `index_triggers_on_user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=45254486 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `user_grants` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `end_date_at` datetime DEFAULT NULL,
  `start_date_at` datetime DEFAULT NULL,
  `operation` varchar(255) DEFAULT NULL,
  `grantable_type` varchar(255) DEFAULT NULL,
  `grantable_id` int(11) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `role` varchar(255) DEFAULT NULL,
  `oem_id` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_user_grants_on_grantable_id` (`grantable_id`),
  KEY `index_user_grants_on_user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=254018 DEFAULT CHARSET=utf8;


CREATE TABLE IF NOT EXISTS `workers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `run_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `data` longtext,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8;

/*!40000 ALTER TABLE `workers` DISABLE KEYS */;
INSERT INTO `workers` VALUES (1,'TriggerDeviceNotification','2020-03-12 05:00:13','2020-03-11 13:07:39','2020-03-12 05:00:13',''),(2,'FetchDeviceWorker',NULL,'2020-03-11 13:07:43','2020-03-11 13:07:43',NULL);
/*!40000 ALTER TABLE `workers` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `zigbees` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=23441 DEFAULT CHARSET=utf8;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;
