CREATE TABLE IF NOT EXISTS `devices` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `dsn` varchar(255) DEFAULT NULL,
  `sw_version` varchar(255) DEFAULT NULL,
  `host_sw_version` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `model` varchar(255) DEFAULT NULL,
  `oem_model` varchar(255) DEFAULT NULL,
  `module_sw_version` varchar(255) DEFAULT NULL,
  `oem` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_devices_on_dsn` (`dsn`),
  KEY `index_devices_on_host_sw_version` (`host_sw_version`)
) ENGINE=InnoDB AUTO_INCREMENT=5055131 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `devices_groups` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `group_id` int(11) DEFAULT NULL,
  `device_dsn` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_devices_groups_on_group_id` (`group_id`)
) ENGINE=InnoDB AUTO_INCREMENT=34513886 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `groups` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `oem` varchar(255) DEFAULT NULL,
  `last_ota_job` datetime DEFAULT NULL,
  `inconsistent` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `index_groups_on_user_id` (`user_id`),
  KEY `index_groups_on_oem` (`oem`)
) ENGINE=InnoDB AUTO_INCREMENT=62093 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `images` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `oem` text,
  `model` varchar(255) DEFAULT NULL,
  `ota_type` varchar(255) DEFAULT NULL,
  `ota_size` int(11) DEFAULT NULL,
  `ota_content` longblob,
  `sw_version` varchar(255) DEFAULT NULL,
  `min_sw_version` varchar(255) DEFAULT NULL,
  `checksum` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `description` text,
  `internal` tinyint(1) DEFAULT '0',
  `user_id` int(11) DEFAULT NULL,
  `source` varchar(255) DEFAULT NULL,
  `release_notes` varchar(255) DEFAULT NULL,
  `locked` tinyint(1) DEFAULT '0',
  `lan_ota` tinyint(1) DEFAULT NULL,
  `local_device` tinyint(1) NOT NULL DEFAULT '0',
  `homekit` tinyint(1) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `index_images_on_oem` (`oem`(10)),
  KEY `index_images_on_user_id` (`user_id`),
  KEY `index_images_on_ota_type` (`ota_type`)
) ENGINE=InnoDB AUTO_INCREMENT=12975 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `job_devices` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `job_id` int(11) DEFAULT NULL,
  `device_dsn` varchar(255) DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `last_updated_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `cmd_ack` tinyint(1) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_job_devices_on_job_id` (`job_id`),
  KEY `index_job_devices_on_device_dsn` (`device_dsn`),
  KEY `index_job_devices_on_job_id_and_status` (`job_id`,`status`)
) ENGINE=InnoDB AUTO_INCREMENT=9208486 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `jobs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `status` varchar(255) DEFAULT NULL,
  `creation_date` datetime DEFAULT NULL,
  `last_updated_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `version` varchar(255) DEFAULT NULL,
  `image_id` int(11) DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL,
  `oem` varchar(255) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `group_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_jobs_on_image_id` (`image_id`),
  KEY `index_jobs_on_user_id` (`user_id`),
  KEY `index_jobs_on_oem` (`oem`)
) ENGINE=InnoDB AUTO_INCREMENT=85596 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `schema_migrations` (
  `version` varchar(255) NOT NULL,
  UNIQUE KEY `unique_schema_migrations` (`version`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

/*!40000 ALTER TABLE `schema_migrations` DISABLE KEYS */;
INSERT INTO `schema_migrations` VALUES ('20121130184242'),('20121211025149'),('20130108020922'),('20130116133635'),('20130116134157'),('20130116134323'),('20130116134420'),('20130116134507'),('20130121194838'),('20130406145604'),('20130417205213'),('20130801202507'),('20130927000739'),('20131011230328'),('20131015005812'),('20140430005908'),('20140501230628'),('20140513034913'),('20140813193323'),('20150121012716'),('20150608190100'),('20151209182503'),('20151212011309'),('20160125200234'),('20160322161744'),('20160328181913'),('20160425081928'),('20160425104359'),('20160426014224'),('20160721145636'),('20160722191552'),('20160808141834'),('20160817153016'),('20160921045551'),('20160926093309'),('20161007184406'),('20161101141053'),('20170227193805'),('20170503055915');
/*!40000 ALTER TABLE `schema_migrations` ENABLE KEYS */;
