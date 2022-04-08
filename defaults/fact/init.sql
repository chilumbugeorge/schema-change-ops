CREATE TABLE IF NOT EXISTS `afs_jobs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `job_type` varchar(255) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `message` varchar(255) DEFAULT NULL,
  `count` int(11) DEFAULT NULL,
  `params` mediumtext,
  `logs` longtext,
  `file` longtext,
  `batch_id` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `start_time` datetime DEFAULT NULL,
  `end_time` datetime DEFAULT NULL,
  `created_by` varchar(255) DEFAULT NULL,
  `oem` varchar(255) DEFAULT NULL,
  `emails` varchar(255) DEFAULT NULL,
  `next_job_id` int(11) DEFAULT NULL,
  `errors_count` int(11) DEFAULT '0',
  `pushed_devices` int(11) DEFAULT NULL,
  `auto_start` tinyint(1) DEFAULT '0',
  `created_by_api` tinyint(1) DEFAULT '0',
  `dashboard_request` tinyint(1) DEFAULT '0',
  `uuid` varchar(255) DEFAULT 'unknown',
  `dsns` text,
  `created_with_file` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=524520 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `batches` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `last_action` varchar(255) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `last_job_id` int(11) DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9083 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `delayed_jobs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `priority` int(11) NOT NULL DEFAULT '0',
  `attempts` int(11) NOT NULL DEFAULT '0',
  `handler` longtext NOT NULL,
  `last_error` mediumtext,
  `run_at` datetime DEFAULT NULL,
  `locked_at` datetime DEFAULT NULL,
  `failed_at` datetime DEFAULT NULL,
  `locked_by` varchar(255) DEFAULT NULL,
  `queue` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `delayed_jobs_priority` (`priority`,`run_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `environments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `display_name` varchar(255) DEFAULT NULL,
  `push_url` varchar(255) DEFAULT NULL,
  `testing` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5011 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `f_devices` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `dsn` varchar(255) NOT NULL,
  `model` varchar(255) DEFAULT NULL,
  `private_key` text,
  `public_key` text,
  `mac` varchar(255) DEFAULT NULL,
  `manuf_model` varchar(255) DEFAULT NULL,
  `manuf_sn` varchar(255) DEFAULT NULL,
  `dom_at` datetime DEFAULT NULL,
  `adspushed_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `req_ip` varchar(255) DEFAULT NULL,
  `req_at` datetime DEFAULT NULL,
  `req_id` int(11) DEFAULT NULL,
  `hwsig` varchar(255) DEFAULT NULL,
  `pushed_to_list` varchar(255) DEFAULT NULL,
  `pushed_to_ads_dev` tinyint(1) DEFAULT '0',
  `pushed_to_ads_field` tinyint(1) DEFAULT '0',
  `pushed_to_ads_cn_dev` tinyint(1) DEFAULT '0',
  `oem_model` varchar(255) DEFAULT NULL,
  `module_sw_version` varchar(255) DEFAULT NULL,
  `oem_id_str` varchar(255) DEFAULT NULL,
  `oem_mfg_date` datetime DEFAULT NULL,
  `oem_host_version` varchar(255) DEFAULT NULL,
  `batch_id` int(11) DEFAULT NULL,
  `key_type` varchar(255) DEFAULT NULL,
  `ads_connect_flag` tinyint(1) DEFAULT NULL,
  `odm` varchar(255) DEFAULT NULL,
  `wifi_setup_key` varchar(255) DEFAULT NULL,
  `pushed_to_ads_cn_field` tinyint(1) DEFAULT '0',
  `pushed_to_ads_test` tinyint(1) DEFAULT '0',
  `pushed_to_ads_eu_field` tinyint(1) DEFAULT '0',
  `pub_priv_sha1_keys` varchar(255) DEFAULT NULL,
  `pullable` tinyint(1) DEFAULT '0',
  `reserve_oem_id_str` varchar(255) DEFAULT NULL,
  `processing` tinyint(1) DEFAULT '0',
  `status` varchar(255) DEFAULT NULL,
  `reserved_at` datetime DEFAULT NULL,
  `manufactured_at` datetime DEFAULT NULL,
  `provisioned_at` datetime DEFAULT NULL,
  `flow` varchar(255) DEFAULT NULL,
  `in_field_reserve_uuid` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_on_dsn` (`dsn`),
  UNIQUE KEY `index_f_devices_on_pub_priv_sha1_keys` (`pub_priv_sha1_keys`),
  KEY `index_on_batch_id` (`batch_id`),
  KEY `index_on_pushed_to_ads_dev` (`pushed_to_ads_dev`),
  KEY `index_on_pushed_to_ads_field` (`pushed_to_ads_field`),
  KEY `index_on_pushed_to_ads_cn_dev` (`pushed_to_ads_cn_dev`),
  KEY `index_f_devices_on_dsn` (`dsn`),
  KEY `index_f_devices_on_hwsig` (`hwsig`),
  KEY `index_f_devices_on_mac` (`mac`),
  KEY `index_f_devices_for_manufacture` (`req_id`,`oem_id_str`,`model`,`dsn`),
  KEY `index_f_devices_for_provision1` (`req_id`,`dom_at`,`model`,`mac`,`dsn`),
  KEY `index_f_devices_for_provision2` (`req_id`,`dom_at`,`model`,`oem_id_str`,`dsn`),
  KEY `index_f_devices_on_batch_id` (`batch_id`),
  KEY `index_f_devices_on_mac_and_hwsig` (`mac`,`hwsig`),
  KEY `index_f_devices_on_reserve_oem_id_str` (`reserve_oem_id_str`),
  KEY `index_f_devices_reservable` (`dom_at`,`req_id`,`processing`),
  KEY `index_f_devices_on_model` (`model`),
  KEY `index_f_devices_on_oem_mfg_date` (`oem_mfg_date`),
  KEY `index_f_devices_on_oem_id_str_and_dsn` (`oem_id_str`,`dsn`),
  KEY `index_f_devices_on_in_field_reserve_uuid` (`in_field_reserve_uuid`)
) ENGINE=InnoDB AUTO_INCREMENT=21452830 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `flogs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `ip` varchar(255) DEFAULT NULL,
  `version` int(11) DEFAULT NULL,
  `time` int(11) DEFAULT NULL,
  `timestamp` varchar(255) DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `err_code` int(11) DEFAULT NULL,
  `model` varchar(255) DEFAULT NULL,
  `dsn` varchar(255) DEFAULT NULL,
  `mac` varchar(255) DEFAULT NULL,
  `hwsig` varchar(255) DEFAULT NULL,
  `manuf_model` varchar(255) DEFAULT NULL,
  `manuf_sn` varchar(255) DEFAULT NULL,
  `extra` varchar(255) DEFAULT NULL,
  `original` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `warning` tinyint(1) DEFAULT NULL,
  `module_sw_version` varchar(255) DEFAULT NULL,
  `oem_id` varchar(255) DEFAULT NULL,
  `oem_model` varchar(255) DEFAULT NULL,
  `ads_connect_flag` tinyint(1) DEFAULT NULL,
  `odm` varchar(255) DEFAULT NULL,
  `wifi_setup_key` varchar(255) DEFAULT NULL,
  `oem_host_version` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_flogs_on_hwsig` (`hwsig`),
  KEY `index_flogs_on_dsn` (`dsn`)
) ENGINE=InnoDB AUTO_INCREMENT=4959530 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `macs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `current` int(11) DEFAULT NULL,
  `base` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `models` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `oem` varchar(255) DEFAULT NULL,
  `flow` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5085 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `operations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `dsn` varchar(255) DEFAULT NULL,
  `job_id` int(11) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `message` varchar(255) DEFAULT NULL,
  `user_uuid` varchar(255) DEFAULT NULL,
  `event_time` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_operations_on_dsn` (`dsn`),
  KEY `index_operations_on_job_id` (`job_id`),
  KEY `index_operations_on_event_time` (`event_time`)
) ENGINE=InnoDB AUTO_INCREMENT=28618129 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `push_records` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `f_device_id` int(11) DEFAULT NULL,
  `environment_id` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_push_records_on_f_device_id` (`f_device_id`),
  KEY `index_push_records_on_environment_id` (`environment_id`)
) ENGINE=InnoDB AUTO_INCREMENT=449283466 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `queue_jobs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `job_type` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `params` varchar(255) DEFAULT NULL,
  `sync` tinyint(1) DEFAULT '0',
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `queue_id` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=93576 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `schema_migrations` (
  `version` varchar(255) NOT NULL,
  UNIQUE KEY `unique_schema_migrations` (`version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `serial_nums` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `current` int(11) DEFAULT NULL,
  `base` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `email` varchar(255) NOT NULL DEFAULT '',
  `encrypted_password` varchar(128) NOT NULL DEFAULT '',
  `reset_password_token` varchar(255) DEFAULT NULL,
  `reset_password_sent_at` datetime DEFAULT NULL,
  `remember_created_at` datetime DEFAULT NULL,
  `sign_in_count` int(11) DEFAULT '0',
  `current_sign_in_at` datetime DEFAULT NULL,
  `last_sign_in_at` datetime DEFAULT NULL,
  `current_sign_in_ip` varchar(255) DEFAULT NULL,
  `last_sign_in_ip` varchar(255) DEFAULT NULL,
  `confirmation_token` varchar(255) DEFAULT NULL,
  `confirmed_at` datetime DEFAULT NULL,
  `confirmation_sent_at` datetime DEFAULT NULL,
  `firstname` varchar(255) DEFAULT NULL,
  `lastname` varchar(255) DEFAULT NULL,
  `admin` tinyint(1) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_users_on_email` (`email`),
  UNIQUE KEY `index_users_on_reset_password_token` (`reset_password_token`)
) ENGINE=InnoDB AUTO_INCREMENT=67 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `workers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `job_type` varchar(255) DEFAULT NULL,
  `file` longtext,
  `logs` longtext,
  `line` int(11) DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `job_id` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `processed_devices` int(11) DEFAULT '0',
  `params` text,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=316046 DEFAULT CHARSET=utf8;
