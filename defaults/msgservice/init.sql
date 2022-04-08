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

CREATE TABLE IF NOT EXISTS `apns_destinations` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) NOT NULL,
  `provider` varchar(127) DEFAULT NULL,
  `device_key` varchar(255) DEFAULT NULL,
  `title` varchar(255) DEFAULT NULL,
  `body` text,
  `sound` varchar(255) DEFAULT NULL,
  `metadata` text,
  `created_at` datetime(6) DEFAULT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  `active` bit(1) DEFAULT b'1',
  `app_id` varchar(255) DEFAULT NULL,
  `oem_id` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `apns_destinations_uuid_index` (`uuid`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `email_bounces` (
  `id` int(11) NOT NULL,
  `bounce_sub_type` varchar(255) DEFAULT NULL,
  `bounce_type` varchar(255) DEFAULT NULL,
  `bounced_recipients` varchar(255) DEFAULT NULL,
  `created_at` datetime(6) DEFAULT NULL,
  `message_id` varchar(255) DEFAULT NULL,
  `sending_account_id` varchar(255) DEFAULT NULL,
  `source` varchar(255) DEFAULT NULL,
  `source_arn` varchar(255) DEFAULT NULL,
  `time_stamp` varchar(255) DEFAULT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `email_destinations` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) NOT NULL,
  `provider` varchar(127) DEFAULT NULL,
  `deliver_to` varchar(255) DEFAULT NULL,
  `message_template_id` varchar(100) DEFAULT NULL,
  `body` mediumtext,
  `title` varchar(255) DEFAULT NULL,
  `user_message` mediumtext,
  `created_at` datetime(6) DEFAULT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  `oem_id` varchar(255) DEFAULT NULL,
  `user_name` varchar(255) DEFAULT NULL,
  `created_by` varchar(127) DEFAULT NULL,
  `updated_by` varchar(127) DEFAULT NULL,
  `contact_id` int(11) DEFAULT NULL,
  `repeat_freq` int(11) DEFAULT NULL,
  `triggered_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `email_destinations_uuid_index` (`uuid`),
  KEY `idx_created_at` (`created_at`),
  KEY `email_destinations_contact_id_index` (`contact_id`),
  KEY `idx_created_by` (`created_by`)
) ENGINE=InnoDB AUTO_INCREMENT=457072 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `eventhub_metadata` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `destination_uuid` varchar(255) DEFAULT NULL,
  `eventhub_name` varchar(255) NOT NULL,
  `namespace_name` varchar(255) NOT NULL,
  `oem_id` varchar(255) DEFAULT NULL,
  `sas_key` varchar(255) NOT NULL,
  `sas_key_name` varchar(255) NOT NULL,
  `user_uuid` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT '2019-01-01 00:00:01',
  `updated_at` datetime DEFAULT '2019-01-01 00:00:01',
  `domain_name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `eventhub_metadata_updated_at_index` (`updated_at`)
) ENGINE=InnoDB AUTO_INCREMENT=5482 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `fcm_destinations` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) NOT NULL,
  `provider` varchar(127) DEFAULT NULL,
  `device_key` varchar(255) DEFAULT NULL,
  `title` varchar(255) DEFAULT NULL,
  `body` text,
  `sound` varchar(255) DEFAULT NULL,
  `metadata` text,
  `created_at` datetime(6) DEFAULT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  `active` bit(1) DEFAULT b'1',
  `app_id` varchar(255) DEFAULT NULL,
  `oem_id` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `fcm_destinations_uuid_index` (`uuid`)
) ENGINE=InnoDB AUTO_INCREMENT=1229 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `kinesis_metadata` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `arn` varchar(255) NOT NULL,
  `aws_access_key` varchar(255) NOT NULL,
  `aws_region` varchar(255) NOT NULL,
  `aws_secret_key` varchar(255) NOT NULL,
  `destination_uuid` varchar(255) NOT NULL,
  `kms_key_arn` varchar(255) DEFAULT NULL,
  `server_side_encryption` bit(1) DEFAULT NULL,
  `oem_id` varchar(255) DEFAULT NULL,
  `user_uuid` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT '2019-01-01 00:00:01',
  `updated_at` datetime DEFAULT '2019-01-01 00:00:01',
  PRIMARY KEY (`id`),
  KEY `kinesis_metadata_updated_at_index` (`updated_at`)
) ENGINE=InnoDB AUTO_INCREMENT=8482 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `push_destinations` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) NOT NULL,
  `provider` varchar(127) DEFAULT NULL,
  `deliver_to` varchar(255) DEFAULT NULL,
  `title` varchar(255) DEFAULT NULL,
  `body` mediumtext,
  `sound` varchar(255) DEFAULT NULL,
  `metadata` mediumtext,
  `created_at` datetime(6) DEFAULT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  `app_id` varchar(255) DEFAULT NULL,
  `oem_id` varchar(255) DEFAULT NULL,
  `created_by` varchar(127) DEFAULT NULL,
  `updated_by` varchar(127) DEFAULT NULL,
  `repeat_freq` int(11) DEFAULT NULL,
  `triggered_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `push_destinations_uuid_index` (`uuid`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_created_by` (`created_by`)
) ENGINE=InnoDB AUTO_INCREMENT=26575618 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `push_destinations_test` (
  `id` bigint(20) unsigned NOT NULL,
  `uuid` varchar(36) NOT NULL,
  `provider` varchar(127) DEFAULT NULL,
  `deliver_to` varchar(255) DEFAULT NULL,
  `title` varchar(255) DEFAULT NULL,
  `body` mediumtext,
  `sound` varchar(255) DEFAULT NULL,
  `metadata` mediumtext,
  `created_at` datetime(6) DEFAULT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  `app_id` varchar(255) DEFAULT NULL,
  `oem_id` varchar(255) DEFAULT NULL,
  `created_by` varchar(127) DEFAULT NULL,
  `updated_by` varchar(127) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `push_destinations_uuid_index` (`uuid`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_created_by` (`created_by`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `rocketmq_metadata` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `namesrv_addr` varchar(100) NOT NULL,
  `access_key` varchar(50) NOT NULL,
  `secret_key` varchar(50) NOT NULL,
  `topic` char(64) NOT NULL,
  `tag_type` char(100) DEFAULT NULL,
  `tag` char(64) DEFAULT NULL,
  `group_id` char(64) DEFAULT NULL,
  `oem_id` varchar(20) DEFAULT NULL,
  `user_uuid` varchar(50) DEFAULT NULL,
  `destination_uuid` varchar(50) NOT NULL,
  `created_at` datetime(6) DEFAULT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `rocketmq_metadata_updated_at_index` (`updated_at`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `sms_destinations` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) NOT NULL,
  `provider` varchar(127) DEFAULT NULL,
  `country_code` varchar(255) DEFAULT NULL,
  `deliver_to` varchar(31) DEFAULT NULL,
  `body` mediumtext,
  `created_at` datetime(6) DEFAULT NULL,
  `updated_at` datetime(6) DEFAULT NULL,
  `oem_id` varchar(255) DEFAULT NULL,
  `created_by` varchar(127) DEFAULT NULL,
  `updated_by` varchar(127) DEFAULT NULL,
  `contact_id` int(11) DEFAULT NULL,
  `repeat_freq` int(11) DEFAULT NULL,
  `triggered_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `sms_destinations_uuid_index` (`uuid`),
  KEY `idx_created_at` (`created_at`),
  KEY `sms_destinations_contact_id_index` (`contact_id`),
  KEY `idx_created_by` (`created_by`)
) ENGINE=InnoDB AUTO_INCREMENT=697596 DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `stream_uuid_to_type_mapping` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) NOT NULL,
  `type` varchar(36) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `uuid_to_type_mapping_uuid_index` (`uuid`)
) ENGINE=InnoDB AUTO_INCREMENT=6274 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `uuid_to_type_mapping` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) NOT NULL,
  `type` varchar(36) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `uuid_to_type_mapping_uuid_index` (`uuid`)
) ENGINE=InnoDB AUTO_INCREMENT=27730297 DEFAULT CHARSET=latin1;
