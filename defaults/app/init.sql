CREATE TABLE IF NOT EXISTS `data_forwardings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `device` varchar(255) DEFAULT NULL,
  `property` varchar(255) DEFAULT NULL,
  `service_name` varchar(255) DEFAULT NULL,
  `url` varchar(255) DEFAULT NULL,
  `data` mediumtext,
  `response` mediumtext,
  `error` tinyint(1) DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `sent_at` datetime DEFAULT NULL,
  `oem_id` varchar(8) DEFAULT NULL,
  `dsn` varchar(255) DEFAULT NULL,
  `property_name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_data_forwardings_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=12618226 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `email_bounces` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `bounce_type` varchar(255) DEFAULT NULL,
  `bounce_sub_type` varchar(255) DEFAULT NULL,
  `bounced_recipients` varchar(255) DEFAULT NULL,
  `source` varchar(255) DEFAULT NULL,
  `time_stamp` varchar(255) DEFAULT NULL,
  `message_id` varchar(255) DEFAULT NULL,
  `source_arn` varchar(255) DEFAULT NULL,
  `sending_account_id` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=62327 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `emails` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `to` varchar(255) DEFAULT NULL,
  `subject` varchar(255) DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `error` tinyint(1) DEFAULT NULL,
  `sent_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `oem_id` varchar(8) DEFAULT NULL,
  `dsn` varchar(255) DEFAULT NULL,
  `property_name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_emails_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=145654015 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `push_notifications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `reg_id` varchar(255) DEFAULT NULL,
  `message` mediumtext,
  `sent_at` varchar(255) DEFAULT NULL,
  `status` mediumtext,
  `error` tinyint(1) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `oem_id` varchar(8) DEFAULT NULL,
  `dsn` varchar(255) DEFAULT NULL,
  `property_name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_push_notifications_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8398596 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `queue_jobs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `job_type` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `args` mediumtext,
  `sync` tinyint(1) DEFAULT '0',
  `async` tinyint(1) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `queue_id` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `queue_rjobs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `worker_id` int(11) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `job_type` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `args` mediumtext,
  `sqs_id` varchar(255) DEFAULT NULL,
  `exception` mediumtext,
  `retries` int(11) DEFAULT '0',
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=167951821 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `queue_rstats` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `completed` int(11) DEFAULT '0',
  `failed` int(11) DEFAULT '0',
  `synced_at` datetime DEFAULT NULL,
  `sync_error` mediumtext,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `queue_rworkers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `host` varchar(255) DEFAULT NULL,
  `pid` varchar(255) DEFAULT NULL,
  `started_at` datetime DEFAULT NULL,
  `processed` int(11) DEFAULT '0',
  `failed` int(11) DEFAULT '0',
  `last_processed_at` datetime DEFAULT NULL,
  `poll_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=99521 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `schema_migrations` (
  `version` varchar(255) NOT NULL,
  UNIQUE KEY `unique_schema_migrations` (`version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

/*!40000 ALTER TABLE `schema_migrations` DISABLE KEYS */;
INSERT INTO `schema_migrations` VALUES ('20141103193926'),('20141121175823'),('20141121175824'),('20141121175825'),('20141217171002'),('20141217171538'),('20141217173217'),('20141217174928'),('20150827011952'),('20151002182042'),('20151006194549'),('20151007001158'),('20151007005749'),('20160530193943'),('20160531163916'),('20160617021825'),('20160621111026'),('20160622021848'),('20160702122309'),('20160702173002'),('20160708044625'),('20160714121952'),('20160719175444'),('20160804185909'),('20170619165121'),('20170619165739'),('20181214061203');
/*!40000 ALTER TABLE `schema_migrations` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `sms` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `country_code` varchar(255) DEFAULT NULL,
  `to` varchar(255) DEFAULT NULL,
  `message` varchar(255) DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `api_message_id` varchar(255) DEFAULT NULL,
  `sent_at` datetime DEFAULT NULL,
  `error` tinyint(1) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `oem_id` varchar(8) DEFAULT NULL,
  `dsn` varchar(255) DEFAULT NULL,
  `property_name` varchar(255) DEFAULT NULL,
  `provider_auth` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_sms_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=85251 DEFAULT CHARSET=utf8;
