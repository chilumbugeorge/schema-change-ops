CREATE TABLE IF NOT EXISTS `access_grants` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `code` varchar(255) DEFAULT NULL,
  `access_token` varchar(255) DEFAULT NULL,
  `refresh_token` varchar(255) DEFAULT NULL,
  `access_token_expires_at` datetime DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL,
  `client_id` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `state` varchar(255) DEFAULT NULL,
  `provider` varchar(255) DEFAULT NULL,
  `role_id` int(11) DEFAULT NULL,
  `refresh_token_id` int(11) DEFAULT NULL,
  `provider_access_token` varchar(255) DEFAULT NULL,
  `provider_access_token_expires_at` datetime DEFAULT NULL,
  `is_mfa` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `by_access_token` (`access_token`),
  KEY `index_access_grants_on_user_id` (`user_id`),
  KEY `index_access_grants_on_client_id` (`client_id`),
  KEY `index_access_grants_on_role_id` (`role_id`),
  KEY `index_access_grants_on_refresh_token` (`refresh_token`),
  KEY `index_access_grants_on_code` (`code`),
  KEY `index_access_grants_on_refresh_token_id` (`refresh_token_id`),
  KEY `index_access_grants_on_access_token_expires_at` (`access_token_expires_at`)
) ENGINE=InnoDB AUTO_INCREMENT=675934360 DEFAULT CHARSET=utf8;

/*!40000 ALTER TABLE `access_grants` DISABLE KEYS */;
INSERT INTO `access_grants` VALUES (3,'0ca31152feb6479186157c0bacf41de4','a75c44a76b124ee4b706f2dac2c5bed9',NULL,'2020-03-11 16:33:09',1,1,'2020-03-10 16:33:09','2020-03-10 16:33:09','active',NULL,5,3,NULL,NULL,0),(4,'a05a44627d4742abb4e0383e7fc69078','e55c682ad30645d1b3ba386288a06c70',NULL,'2020-03-12 11:27:41',1,1,'2020-03-11 11:27:41','2020-03-11 11:27:41','active',NULL,5,4,NULL,NULL,0);
/*!40000 ALTER TABLE `access_grants` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `admin_oems` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `oem_id` int(11) DEFAULT NULL,
  `master` tinyint(1) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_admin_oems_on_user_id` (`user_id`),
  KEY `index_admin_oems_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=427918 DEFAULT CHARSET=latin1;

/*!40000 ALTER TABLE `admin_oems` DISABLE KEYS */;
INSERT INTO `admin_oems` VALUES (1,1,1,NULL);
/*!40000 ALTER TABLE `admin_oems` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `apple_oauth_configurations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `team_id` varchar(255) NOT NULL,
  `key_id` varchar(255) NOT NULL,
  `file_name` varchar(255) DEFAULT NULL,
  `bundle_id` varchar(255) DEFAULT NULL,
  `service_id` varchar(255) DEFAULT NULL,
  `ayla_application_id` varchar(255) NOT NULL,
  `encrypted_private_key` mediumblob NOT NULL,
  `oem_app_provider_id` int(11) NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=342 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `authentications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `provider` varchar(255) DEFAULT NULL,
  `uid` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_authentications_on_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `baidu_apps` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `oem_id` int(11) DEFAULT NULL,
  `api_key` varchar(255) DEFAULT NULL,
  `secret_key` varchar(255) DEFAULT NULL,
  `application_id` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_baidu_apps_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `client_oems` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `client_id` int(11) DEFAULT NULL,
  `oem_id` int(11) DEFAULT NULL,
  `is_approved` tinyint(1) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_client_oems_on_client_id` (`client_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1016 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `clients` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `app_id` varchar(255) DEFAULT NULL,
  `app_secret` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `oem_id` int(11) DEFAULT NULL,
  `models` varchar(255) DEFAULT NULL,
  `apn_sandbox` tinyint(1) DEFAULT '0',
  `field` tinyint(1) DEFAULT NULL,
  `shares_acceptance` tinyint(1) DEFAULT NULL,
  `triggers_acceptance` tinyint(1) DEFAULT NULL,
  `cloud_to_cloud` tinyint(1) DEFAULT NULL,
  `is_super_app` tinyint(1) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_clients_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=417409 DEFAULT CHARSET=utf8;

/*!40000 ALTER TABLE `clients` DISABLE KEYS */;
INSERT INTO `clients` VALUES (1,'dashboard','dashboard_id','dashboard_678123','2020-03-10 15:16:57','2020-03-10 15:16:57',1,NULL,0,NULL,NULL,NULL,NULL,NULL),(2,'devwebserver','devwebserver_id','devwebserver_secret','2020-03-10 15:16:57','2020-03-10 15:16:57',1,NULL,0,NULL,NULL,NULL,NULL,NULL),(3,'iMDA_BOX','iMDA_BOX-dw-id','iMDA_BOX-4rLcdG8NGwO-jCaGeiKLiOXQDg8','2020-03-10 15:16:57','2020-03-10 15:16:57',1,NULL,0,NULL,NULL,NULL,NULL,NULL),(4,'iMDA','iMDA-kA-id','iMDA-28g_AtSwU5geVzMXE1y47CN18Zg','2020-03-10 15:16:57','2020-03-10 15:16:57',1,NULL,0,NULL,NULL,NULL,NULL,NULL),(5,'aMDA','aMDA-Gw-id','aMDA-l5pNsUcM6yogKuGqboaYwwyDH2s','2020-03-10 15:16:57','2020-03-10 15:16:57',1,NULL,0,NULL,NULL,NULL,NULL,NULL),(6,'iAML','iAML-Og-id','iAML-PeSY4vo9OsUtpveaS9m3UCAEUjc','2020-03-10 15:16:57','2020-03-10 15:16:57',1,NULL,0,NULL,NULL,NULL,NULL,NULL),(7,'aAML','aAML-ig-id','aAML-kbeBzRrmBe6gIXg6ZkzEgD51rg4','2020-03-10 15:16:57','2020-03-10 15:16:57',1,NULL,0,NULL,NULL,NULL,NULL,NULL),(8,'ayla_home','ayla_home-_Q-id','ayla_home-Ftsx8e15W5vTDo1jMsnQkOo4_80','2020-03-10 15:16:57','2020-03-10 15:16:57',1,NULL,0,NULL,NULL,NULL,NULL,NULL),(9,'AgileLinkDev','AgileLinkDev-pg-id','AgileLinkDev-qf6vSKFWbZnFZPQ5coNF00gKNaU','2020-03-10 15:16:57','2020-03-10 15:16:57',1,NULL,0,NULL,NULL,NULL,NULL,NULL),(10,'AgileLinkProd','AgileLinkProd-CQ-id','AgileLinkProd-gnPRhgDlcMoltIr51lUulGNn6AI','2020-03-10 15:16:57','2020-03-10 15:16:57',1,NULL,0,NULL,NULL,NULL,NULL,NULL),(11,'iMCA','iMCA-_w-id','iMCA-Mh9UJ18nLrbguygspu36q7IFs6E','2020-03-10 15:16:57','2020-03-10 15:16:57',1,NULL,0,NULL,NULL,NULL,NULL,NULL),(12,'aMCA','aMCA-0Q-id','aMCA-YkGLJEEs-E-45tTY1rFf2oOgg9Q','2020-03-10 15:16:57','2020-03-10 15:16:57',1,NULL,0,NULL,NULL,NULL,NULL,NULL);
/*!40000 ALTER TABLE `clients` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `clients_roles` (
  `client_id` int(11) DEFAULT NULL,
  `role_id` int(11) DEFAULT NULL,
  KEY `index_clients_roles_on_client_id_and_role_id` (`client_id`,`role_id`),
  KEY `index_clients_roles_on_role_id_and_client_id` (`role_id`,`client_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

/*!40000 ALTER TABLE `clients_roles` DISABLE KEYS */;
INSERT INTO `clients_roles` VALUES (1,4),(1,8),(1,9),(1,10),(1,11),(1,12),(1,13),(1,14),(1,15),(1,16),(2,4),(2,8),(2,9),(2,10),(2,11),(2,12),(2,13),(2,14),(2,15),(2,16),(3,4),(3,8),(3,9),(3,10),(3,11),(3,12),(3,13),(3,14),(3,15),(3,16),(4,4),(4,8),(4,9),(4,10),(4,11),(4,12),(4,13),(4,14),(4,15),(4,16),(5,4),(5,8),(5,9),(5,10),(5,11),(5,12),(5,13),(5,14),(5,15),(5,16),(6,4),(6,8),(6,9),(6,10),(6,11),(6,12),(6,13),(6,14),(6,15),(6,16),(7,4),(7,8),(7,9),(7,10),(7,11),(7,12),(7,13),(7,14),(7,15),(7,16),(8,4),(8,8),(8,9),(8,10),(8,11),(8,12),(8,13),(8,14),(8,15),(8,16),(9,4),(9,8),(9,9),(9,10),(9,11),(9,12),(9,13),(9,14),(9,15),(9,16),(10,4),(10,8),(10,9),(10,10),(10,11),(10,12),(10,13),(10,14),(10,15),(10,16),(11,4),(11,8),(11,9),(11,10),(11,11),(11,12),(11,13),(11,14),(11,15),(11,16),(12,4),(12,8),(12,9),(12,10),(12,11),(12,12),(12,13),(12,14),(12,15),(12,16);
/*!40000 ALTER TABLE `clients_roles` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `contacts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `display_name` varchar(255) DEFAULT NULL,
  `firstname` varchar(255) DEFAULT NULL,
  `lastname` varchar(255) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `phone_country_code` varchar(255) DEFAULT NULL,
  `phone_number` varchar(255) DEFAULT NULL,
  `street_address` varchar(255) DEFAULT NULL,
  `zip_code` varchar(255) DEFAULT NULL,
  `country` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `metadata` text,
  `sms_notification` tinyint(1) DEFAULT '0',
  `email_notification` tinyint(1) DEFAULT '0',
  `push_notification` tinyint(1) DEFAULT '0',
  `sms_accept` varchar(255) DEFAULT 'not_req',
  `email_accept` varchar(255) DEFAULT 'not_req',
  `notes` varchar(255) DEFAULT NULL,
  `rejection_token` varchar(255) DEFAULT NULL,
  `acceptance_token` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_contacts_on_user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=807363 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `data` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `key` varchar(255) DEFAULT NULL,
  `value` mediumtext,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_data_on_user_id_and_key` (`user_id`,`key`),
  KEY `index_data_on_user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1954517 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `data_export_credentials` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `oem_id` int(11) DEFAULT NULL,
  `iam_user_name` varchar(255) DEFAULT NULL,
  `aws_access_key_id` varchar(255) DEFAULT NULL,
  `aws_secret_access_key` varchar(255) DEFAULT NULL,
  `s3_bucket_url` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=12736 DEFAULT CHARSET=utf8;

/*!40000 ALTER TABLE `data_export_credentials` DISABLE KEYS */;
INSERT INTO `data_export_credentials` VALUES (1,1,'thanos-data-export-0dfc7900','AKIAJRWPMICOWUKU4ICA','kSKhwo6xi2sAsp9DJfxqQhRnpjVaC43mp1NPsOb9','https://s3.us-east-1.amazonaws.com/thanos-data-export-0dfc7900');
/*!40000 ALTER TABLE `data_export_credentials` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `dealer_users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `dealer_uuid` varchar(255) DEFAULT NULL,
  `user_uuid` varchar(255) DEFAULT NULL,
  `user_id` varchar(255) DEFAULT NULL,
  `dealer_id` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_dealer_users_on_dealer_uuid` (`dealer_uuid`)
) ENGINE=InnoDB AUTO_INCREMENT=63 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `dealers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `street` varchar(255) DEFAULT NULL,
  `city` varchar(255) DEFAULT NULL,
  `state` varchar(255) DEFAULT NULL,
  `country` varchar(255) DEFAULT NULL,
  `zip` varchar(255) DEFAULT NULL,
  `phone` varchar(255) DEFAULT NULL,
  `phone_country_code` varchar(255) DEFAULT NULL,
  `oem_id` int(11) DEFAULT NULL,
  `uuid` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_dealers_on_uuid` (`uuid`)
) ENGINE=InnoDB AUTO_INCREMENT=202 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `domains` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `oem_id` int(11) DEFAULT NULL,
  `domain` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_domains_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=71536 DEFAULT CHARSET=utf8;

/*!40000 ALTER TABLE `domains` DISABLE KEYS */;
INSERT INTO `domains` VALUES (1,1,'aylanetworks.com');
/*!40000 ALTER TABLE `domains` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `email_templates` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `file_size` int(11) DEFAULT NULL,
  `template_zip` mediumblob,
  `unique_id` varchar(255) NOT NULL,
  `oem_id` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_email_templates_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8672 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `fcm_keys` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `oem_id` int(11) DEFAULT NULL,
  `application_id` varchar(255) DEFAULT NULL,
  `fcm_server_key` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_fcm_keys_on_oem_id_and_application_id` (`oem_id`,`application_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3237 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `impersonation_requests` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `oem_id` int(11) DEFAULT NULL,
  `role_id` int(11) DEFAULT NULL,
  `impersonated_token` varchar(255) DEFAULT NULL,
  `expiry_time` datetime DEFAULT NULL,
  `request_status` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_impersonation_requests_on_impersonated_token` (`impersonated_token`)
) ENGINE=InnoDB AUTO_INCREMENT=4862120 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `linked_oems` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `super_oem_id` int(11) DEFAULT NULL,
  `oem_id` int(11) DEFAULT NULL,
  `is_approved` tinyint(1) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `linked_users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `super_app_user_id` int(11) DEFAULT NULL,
  `client_id` int(11) DEFAULT NULL,
  `linked_user_id` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_linked_users_on_super_app_user_id` (`super_app_user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `mfa_configurations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `mfa_method` varchar(255) NOT NULL,
  `client_id` int(11) NOT NULL,
  `ttl` int(11) NOT NULL,
  `oem_id` int(11) NOT NULL,
  `role_id` int(11) NOT NULL,
  `is_active` tinyint(1) DEFAULT '1',
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_mfa_configurations_on_client_id` (`client_id`),
  KEY `index_mfa_configurations_on_oem_id` (`oem_id`),
  KEY `index_mfa_configurations_on_role_id` (`role_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1424 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `oauth_access_grants` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `resource_owner_id` int(11) NOT NULL,
  `application_id` int(11) NOT NULL,
  `token` varchar(255) NOT NULL,
  `expires_in` int(11) NOT NULL,
  `redirect_uri` text NOT NULL,
  `created_at` datetime NOT NULL,
  `revoked_at` datetime DEFAULT NULL,
  `scopes` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_oauth_access_grants_on_token` (`token`),
  KEY `index_oauth_access_grants_on_application_id` (`application_id`),
  KEY `index_oauth_access_grants_on_resource_owner_id` (`resource_owner_id`)
) ENGINE=InnoDB AUTO_INCREMENT=437161 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `oauth_access_tokens` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `resource_owner_id` int(11) DEFAULT NULL,
  `application_id` int(11) DEFAULT NULL,
  `token` varchar(255) NOT NULL,
  `refresh_token` varchar(255) DEFAULT NULL,
  `expires_in` int(11) DEFAULT NULL,
  `revoked_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `scopes` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_oauth_access_tokens_on_token` (`token`),
  UNIQUE KEY `index_oauth_access_tokens_on_refresh_token` (`refresh_token`),
  KEY `index_oauth_access_tokens_on_resource_owner_id` (`resource_owner_id`),
  KEY `index_oauth_access_tokens_on_application_id` (`application_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11237488 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `oauth_applications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `uid` varchar(255) NOT NULL,
  `secret` varchar(255) NOT NULL,
  `redirect_uri` text NOT NULL,
  `revoke_uri` text,
  `scopes` varchar(255) NOT NULL DEFAULT '',
  `oem_id` int(11) DEFAULT NULL,
  `logo` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `subdomain` varchar(255) DEFAULT NULL,
  `signin_text` varchar(255) DEFAULT NULL,
  `authorize_text` varchar(255) DEFAULT NULL,
  `company_name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_oauth_applications_on_uid` (`uid`),
  KEY `index_oauth_applications_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1878 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `oem_app_providers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `oem_id` int(11) DEFAULT NULL,
  `provider` varchar(255) DEFAULT NULL,
  `client_id` varchar(255) DEFAULT NULL,
  `client_secret` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_oem_app_providers_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1610 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `oem_configs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `oem_id` int(11) DEFAULT NULL,
  `trig_email_freq` int(11) DEFAULT NULL,
  `trig_sms_freq` int(11) DEFAULT NULL,
  `trig_forward_freq` int(11) DEFAULT NULL,
  `trig_push_ios_freq` int(11) DEFAULT NULL,
  `trig_push_android_freq` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `trig_push_baidu_freq` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_oem_configs_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=71476 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `oem_models` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `contact_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_oem_models_on_contact_id` (`contact_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6551 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `oems` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `address` varchar(255) DEFAULT NULL,
  `contact_info_name` varchar(255) DEFAULT NULL,
  `contact_info_phone` varchar(255) DEFAULT NULL,
  `contact_info_email` varchar(255) DEFAULT NULL,
  `admin_user` int(11) DEFAULT NULL,
  `oem_id` varchar(8) DEFAULT NULL,
  `oem_key` varchar(32) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `module_manufacturer` tinyint(1) DEFAULT '0',
  `phone_as_gateway` tinyint(1) NOT NULL DEFAULT '0',
  `homekit` tinyint(1) NOT NULL DEFAULT '0',
  `gdpr` tinyint(1) NOT NULL DEFAULT '0',
  `premium_reports` tinyint(1) NOT NULL DEFAULT '0',
  `modulemaker_oem_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_oems_on_name` (`name`),
  UNIQUE KEY `index_oems_on_oem_id` (`oem_id`),
  UNIQUE KEY `index_oems_on_oem_key` (`oem_key`),
  KEY `index_oems_on_modulemaker_oem_id` (`modulemaker_oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=71489 DEFAULT CHARSET=utf8;

/*!40000 ALTER TABLE `oems` DISABLE KEYS */;
INSERT INTO `oems` VALUES (1,'Ayla','Sunnyvale','Adrian Caceres','4088309844','adrian@aylanetworks.com',NULL,'0dfc7900','8bfd85d179d53077508feb77ed2ef6cb','2020-03-10 15:16:54','2020-03-10 15:16:54',0,0,0,0,0,NULL);
/*!40000 ALTER TABLE `oems` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `partner_access_grants` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `partner_token` varchar(255) DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL,
  `partner_id` int(11) DEFAULT NULL,
  `partner_token_expires_at` datetime DEFAULT NULL,
  `is_validated_by_partner` tinyint(1) DEFAULT '0',
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_partner_access_grants_on_partner_token` (`partner_token`),
  KEY `index_partner_access_grants_on_user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1410 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `partner_clients` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `client_id` int(11) DEFAULT NULL,
  `partner_id` int(11) DEFAULT NULL,
  `is_granted_by` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_partner_clients_on_partner_id` (`partner_id`),
  KEY `index_partner_clients_on_client_id` (`client_id`)
) ENGINE=InnoDB AUTO_INCREMENT=205 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `partner_events` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `partner_id` int(11) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `payload` text,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_partner_events_on_user_id` (`user_id`),
  KEY `index_partner_events_on_partner_id` (`partner_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `partner_oems` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `oem_id` int(11) DEFAULT NULL,
  `partner_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_partner_oems_on_partner_id` (`partner_id`),
  KEY `index_partner_oems_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=185 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `partners` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `partner_id` varchar(255) DEFAULT NULL,
  `provider_app_id` varchar(255) DEFAULT NULL,
  `provider_app_secret` varchar(255) DEFAULT NULL,
  `account_action_url` varchar(255) DEFAULT NULL,
  `scope` varchar(255) DEFAULT NULL,
  `salt` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_partners_on_partner_id` (`partner_id`)
) ENGINE=InnoDB AUTO_INCREMENT=874 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `pems` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `file` blob,
  `oem_id` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `key` varchar(255) DEFAULT NULL,
  `passphrase` blob,
  PRIMARY KEY (`id`),
  KEY `index_pems_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2144 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `permissions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `role_id` int(11) DEFAULT NULL,
  `operation` varchar(255) DEFAULT NULL,
  `scope` varchar(255) DEFAULT NULL,
  `resource_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_permissions_on_role_id` (`role_id`),
  KEY `index_permissions_on_resource_id` (`resource_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3235 DEFAULT CHARSET=utf8;

/*!40000 ALTER TABLE `permissions` DISABLE KEYS */;
INSERT INTO `permissions` VALUES (22,4,'write',NULL,14),(23,4,'write',NULL,13),(24,4,'write',NULL,16),(25,5,'write',NULL,13),(26,5,'write',NULL,15),(27,5,'write',NULL,16),(28,5,'write',NULL,17),(29,5,'write',NULL,14),(30,5,'write',NULL,18),(31,5,'write',NULL,19),(32,5,'write',NULL,20),(33,5,'write',NULL,21),(34,5,'write',NULL,22),(35,5,'write',NULL,23),(36,5,'write',NULL,24),(37,6,'write',NULL,13),(38,6,'read',NULL,15),(39,6,'read',NULL,16),(40,6,'read',NULL,17),(41,6,'read',NULL,14),(42,6,'read',NULL,18),(43,6,'read',NULL,19),(44,6,'read',NULL,20),(45,6,'read',NULL,21),(46,6,'read',NULL,22),(47,6,'read',NULL,23),(48,6,'read',NULL,24),(49,7,'read',NULL,13),(50,7,'write',NULL,15),(51,7,'read',NULL,16),(52,7,'read',NULL,17),(53,7,'read',NULL,14),(54,7,'read',NULL,18),(55,7,'read',NULL,19),(56,7,'read',NULL,20),(57,7,'read',NULL,21),(58,7,'read',NULL,22),(59,7,'read',NULL,23),(60,7,'read',NULL,24),(61,8,'write',NULL,13),(62,8,'read',NULL,15),(63,8,'write',NULL,16),(64,8,'write',NULL,17),(65,8,'write',NULL,14),(66,8,'write',NULL,19),(67,8,'write',NULL,20),(68,8,'write',NULL,18),(69,8,'write',NULL,24),(70,9,'write',NULL,13),(71,9,'write',NULL,15),(72,9,'read',NULL,16),(73,9,'read',NULL,17),(74,9,'read',NULL,14),(75,10,'advanced_support',NULL,13),(76,10,'read',NULL,15),(77,10,'read',NULL,16),(78,10,'read',NULL,17),(79,10,'advanced_support',NULL,14),(80,10,'write',NULL,19),(81,10,'write',NULL,20),(82,10,'write',NULL,24),(83,11,'support',NULL,13),(84,11,'read',NULL,15),(85,11,'read',NULL,16),(86,11,'read',NULL,17),(87,11,'support',NULL,14),(88,11,'read',NULL,19),(89,11,'read',NULL,20),(90,11,'read',NULL,24),(91,15,'write',NULL,13),(92,15,'read',NULL,15),(93,15,'write',NULL,16),(94,15,'read',NULL,17),(95,15,'read',NULL,14),(96,15,'write',NULL,19),(97,15,'write',NULL,20),(98,15,'write',NULL,24),(99,16,'write',NULL,13),(100,16,'write',NULL,16),(101,16,'write',NULL,21),(102,16,'write',NULL,22),(103,16,'write',NULL,19),(104,16,'read',NULL,15),(105,17,'write',NULL,13);
/*!40000 ALTER TABLE `permissions` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `provider_refresh_tokens` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` varchar(255) DEFAULT NULL,
  `client_id` varchar(255) DEFAULT NULL,
  `refresh_token` varchar(255) DEFAULT NULL,
  `issue_time` datetime NOT NULL DEFAULT '2017-04-08 17:10:21',
  `expire_time` datetime DEFAULT NULL,
  `valid_token` tinyint(1) NOT NULL DEFAULT '1',
  `provider` varchar(255) DEFAULT NULL,
  `session_count` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=17615 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `push_notification_registrations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `reg_id` varchar(255) NOT NULL,
  `user_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `device_type` varchar(255) NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_push_notification_registrations_on_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `queue_jobs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `job_type` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `params` text,
  `sync` tinyint(1) DEFAULT '0',
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `queue_id` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2472023 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `refresh_tokens` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` varchar(255) DEFAULT NULL,
  `client_id` varchar(255) DEFAULT NULL,
  `refresh_token` varchar(255) DEFAULT NULL,
  `issue_time` datetime NOT NULL DEFAULT '2017-04-08 17:10:20',
  `expire_time` datetime DEFAULT NULL,
  `valid_token` tinyint(1) NOT NULL DEFAULT '1',
  `provider_refresh_token_id` varchar(255) DEFAULT NULL,
  `role_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_refresh_tokens_on_refresh_token` (`refresh_token`),
  KEY `index_refresh_tokens_on_user_id` (`user_id`),
  KEY `index_refresh_tokens_on_expire_time` (`expire_time`)
) ENGINE=InnoDB AUTO_INCREMENT=597764010 DEFAULT CHARSET=utf8;

/*!40000 ALTER TABLE `refresh_tokens` DISABLE KEYS */;
INSERT INTO `refresh_tokens` VALUES (3,'1','1','c1df3c1c764e4a0a8f904ff2fc9b69b2','2020-03-10 16:33:08','2040-03-05 16:33:08',1,NULL,5),(4,'1','1','3a2a183f307540618d89da2d52abee2c','2020-03-11 11:27:41','2040-03-06 11:27:41',1,NULL,5);
/*!40000 ALTER TABLE `refresh_tokens` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `reports` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `reports_space_id` varchar(255) DEFAULT NULL,
  `reports_sso_id` varchar(255) DEFAULT NULL,
  `enable_reports` tinyint(1) DEFAULT NULL,
  `environment` varchar(255) DEFAULT NULL,
  `reporting_system` varchar(255) DEFAULT NULL,
  `oem_id` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `report_level` varchar(10) NOT NULL DEFAULT 'BASIC',
  `report_user` varchar(255) NOT NULL DEFAULT 'report_basic@aylanetworks.com',
  PRIMARY KEY (`id`),
  KEY `index_reports_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1053 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `resources` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=utf8;

/*!40000 ALTER TABLE `resources` DISABLE KEYS */;
INSERT INTO `resources` VALUES (13,'device'),(14,'user'),(15,'image'),(16,'template'),(17,'oem'),(18,'role'),(19,'group'),(20,'job'),(21,'pem'),(22,'email_template'),(23,'partner'),(24,'ota_task');
/*!40000 ALTER TABLE `resources` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `role_tag_hierarchies` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `key` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `role_name` varchar(255) DEFAULT NULL,
  `role_tag_id` int(11) DEFAULT NULL,
  `parent_hierarchy_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_role_tag_hierarchies_on_role_tag_id` (`role_tag_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1087 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `role_taggings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `role_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_role_taggings_on_user_id` (`user_id`),
  KEY `index_role_taggings_on_role_id` (`role_id`)
) ENGINE=InnoDB AUTO_INCREMENT=17671 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `role_tags` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `key` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `namespace` varchar(255) DEFAULT NULL,
  `tagging_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_role_tags_on_key_and_namespace_and_tagging_id` (`key`,`namespace`,`tagging_id`),
  KEY `index_role_tags_on_tagging_id` (`tagging_id`)
) ENGINE=InnoDB AUTO_INCREMENT=24097 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `roles` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `oem_id` int(11) DEFAULT NULL,
  `can_add_role_user` tinyint(1) DEFAULT '0',
  `group` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_roles_on_name` (`name`),
  KEY `index_roles_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1842 DEFAULT CHARSET=utf8;

/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES (4,'EndUser',1,0,NULL),(5,'Ayla::Admin',1,1,NULL),(6,'Ayla::Service',1,0,NULL),(7,'Ayla::Staff',1,0,NULL),(8,'OEM::Admin',1,1,NULL),(9,'OEM::Partner',1,0,NULL),(10,'OEM::SupportManager',1,0,NULL),(11,'OEM::SupportEngineer',1,0,NULL),(12,'OEM::ModuleManufacturer',1,0,NULL),(13,'OEM::SoftwareOEMManufacturer',1,0,NULL),(14,'OEM::ModuleOEMManufacturer',1,0,NULL),(15,'OEM::Staff',1,0,NULL),(16,'OEM::Developer',1,0,NULL),(17,'Ayla::Feed',1,0,NULL);
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `roles_users` (
  `user_id` int(11) DEFAULT NULL,
  `role_id` int(11) DEFAULT NULL,
  KEY `index_roles_users_on_role_id` (`role_id`),
  KEY `index_roles_users_on_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

/*!40000 ALTER TABLE `roles_users` DISABLE KEYS */;
INSERT INTO `roles_users` VALUES (1,5),(1,8),(2,4),(2,6),(3,4),(3,17),(4,4),(4,5);
/*!40000 ALTER TABLE `roles_users` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `schema_migrations` (
  `version` varchar(255) NOT NULL,
  UNIQUE KEY `unique_schema_migrations` (`version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

/*!40000 ALTER TABLE `schema_migrations` DISABLE KEYS */;
INSERT INTO `schema_migrations` VALUES ('20120713121508'),('20120713123751'),('20120713124425'),('20120713124637'),('20120713124925'),('20120724183628'),('20120725135927'),('20120815200217'),('20121012024253'),('20121022135629'),('20121102150328'),('20121106195244'),('20121112012549'),('20121119163733'),('20130115151801'),('20130129160616'),('20130319002138'),('20130404203836'),('20130405154700'),('20130503182602'),('20130510222231'),('20130520205440'),('20130522141945'),('20130531001105'),('20130617135148'),('20130703184857'),('20130704202438'),('20130726184016'),('20130729180628'),('20130801163451'),('20130806174545'),('20130910145304'),('20130920142001'),('20130926133707'),('20131002134608'),('20131004233332'),('20131009223511'),('20131018210501'),('20131018210555'),('20131024151422'),('20131028181924'),('20131031215144'),('20131101003135'),('20131101123302'),('20131111152252'),('20131122030659'),('20131122231734'),('20131123000509'),('20140104021527'),('20140112092331'),('20140122200856'),('20140124191042'),('20140124224859'),('20140131001516'),('20140208000723'),('20140208004304'),('20140227171558'),('20140319183257'),('20140327223127'),('20140425184333'),('20140429162951'),('20140516160854'),('20140619143913'),('20140624145954'),('20140707184536'),('20140722134823'),('20140908215428'),('20140916145426'),('20140924204814'),('20140925192516'),('20140930203419'),('20141029184837'),('20141224140540'),('20150128173744'),('20150224145407'),('20150302202133'),('20150316172728'),('20150331031202'),('20150401143212'),('20150402203727'),('20150420171436'),('20150424191021'),('20150428181232'),('20150430195600'),('20150518144925'),('20150522141714'),('20150608221659'),('20150627002931'),('20150627004433'),('20150708153450'),('20150803205326'),('20150902031034'),('20150917184920'),('20150923230105'),('20150923232644'),('20151001002658'),('20151012183036'),('20151119202912'),('20151125024000'),('20151210205901'),('20151221205705'),('20160128170004'),('20160226163414'),('20160426201400'),('20160503193450'),('20160607151634'),('20160705235125'),('20160718194748'),('20160913231517'),('20160923202524'),('20160923203144'),('20160926053015'),('20160927040216'),('20160928175311'),('20170103192107'),('20170109213645'),('20170123070138'),('20170209082533'),('20170209210409'),('20170222092148'),('20170222103143'),('20170222103709'),('20170222104422'),('20170223062003'),('20170223062126'),('20170223075420'),('20170223101904'),('20170302181210'),('20170303173354'),('20170310063421'),('20170310065408'),('20170310065751'),('20170310072208'),('20170406191950'),('20170412190427'),('20170412191038'),('20170417192934'),('20170426031509'),('20170426063213'),('20170501191723'),('20170504040805'),('20170612185520'),('20170621150703'),('20170712204439'),('20180417232420'),('20180529202439'),('20181113091929'),('20190319152205'),('20190319162507'),('20190319174201'),('20190321103416'),('20190515003228'),('20190816054802'),('20200221170318'),('20200221171334');
/*!40000 ALTER TABLE `schema_migrations` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `service_grants` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `service_token` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `role_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_service_grants_on_user_id` (`user_id`),
  KEY `index_service_grants_on_role_id` (`role_id`),
  KEY `index_service_grants_on_service_token` (`service_token`)
) ENGINE=InnoDB AUTO_INCREMENT=6934915 DEFAULT CHARSET=utf8;

/*!40000 ALTER TABLE `service_grants` DISABLE KEYS */;
INSERT INTO `service_grants` VALUES (1,1,'04123090a6e14507aca2a075eb452874','2020-03-10 15:16:57','2020-03-10 15:16:57',5),(2,2,'e1064558a8b54d1798b8be67e2df800b','2020-03-10 15:16:58','2020-03-10 15:16:59',6),(3,3,'905b7aebd2c6491fbfee4e51ea3070ed','2020-03-10 15:16:59','2020-03-10 15:17:00',17),(4,4,'9d501f3f79664e47af0e22f23d3e6855','2020-03-10 15:17:00','2020-03-10 15:17:01',5);
/*!40000 ALTER TABLE `service_grants` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `shares` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `owner_id` int(11) DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL,
  `resource_name` varchar(255) DEFAULT NULL,
  `resource_id` varchar(255) DEFAULT NULL,
  `operation` varchar(255) DEFAULT NULL,
  `end_date_at` datetime DEFAULT NULL,
  `start_date_at` datetime DEFAULT NULL,
  `conditions` mediumtext,
  `grant_id` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `accepted` tinyint(1) DEFAULT NULL,
  `acceptance_token` varchar(255) DEFAULT NULL,
  `acceptance_token_sent_at` datetime DEFAULT NULL,
  `accepted_at` datetime DEFAULT NULL,
  `role_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_shares_on_user_id_and_resource_name_and_resource_id` (`user_id`,`resource_name`,`resource_id`),
  KEY `index_shares_on_owner_id` (`owner_id`),
  KEY `index_shares_on_role_id` (`role_id`)
) ENGINE=InnoDB AUTO_INCREMENT=265001 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `sign_in_histories` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `last_sign_in_at` datetime DEFAULT NULL,
  `client_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `role_id` int(11) NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_sign_in_histories_on_client_id` (`client_id`),
  KEY `index_sign_in_histories_on_user_id` (`user_id`),
  KEY `index_sign_in_histories_on_role_id` (`role_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1084 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `sms_templates` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `unique_id` varchar(255) DEFAULT NULL,
  `text_message` varchar(255) DEFAULT NULL,
  `oem_id` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `smtp_settings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `address` varchar(255) DEFAULT NULL,
  `domain` varchar(255) DEFAULT NULL,
  `enable_starttls_auto` tinyint(1) DEFAULT NULL,
  `port` int(11) DEFAULT NULL,
  `user_name` varchar(255) DEFAULT NULL,
  `encrypted_password` varchar(255) DEFAULT NULL,
  `authentication` varchar(255) DEFAULT NULL,
  `oem_id` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `from_user_name` varchar(255) DEFAULT NULL,
  `is_primary` tinyint(1) NOT NULL,
  `name` varchar(255) DEFAULT '',
  PRIMARY KEY (`id`),
  KEY `index_smtp_settings_on_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5099 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `sso_context_params` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `sso_provider_id` varchar(255) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_sso_context_params_on_sso_provider_id` (`sso_provider_id`)
) ENGINE=InnoDB AUTO_INCREMENT=200 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `sso_providers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `provider_app_id` varchar(255) DEFAULT NULL,
  `provider_app_secret` varchar(255) DEFAULT NULL,
  `token_validation_url` varchar(255) DEFAULT NULL,
  `user_profile_url` varchar(255) DEFAULT NULL,
  `scope` varchar(255) DEFAULT NULL,
  `salt` varchar(255) DEFAULT NULL,
  `client_id` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `sso_provider_id` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_sso_providers_on_sso_provider_id` (`sso_provider_id`),
  KEY `index_sso_providers_on_client_id` (`client_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1519 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `tag_hierarchies` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `key` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `role_name` varchar(255) DEFAULT NULL,
  `tag_id` int(11) DEFAULT NULL,
  `parent_hierarchy_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_tag_hierarchies_on_tag_id` (`tag_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1959 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `taggings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `taggable_type` varchar(255) DEFAULT NULL,
  `taggable_id` int(11) DEFAULT NULL,
  `tag_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `index_taggings_on_tag_id` (`tag_id`),
  KEY `index_taggings_on_taggable_id_and_taggable_type` (`taggable_id`,`taggable_type`)
) ENGINE=InnoDB AUTO_INCREMENT=61920 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `tags` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `key` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `namespace` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=68702 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `username_verifications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `user_uuid` varchar(255) DEFAULT NULL,
  `phone_number` varchar(255) DEFAULT NULL,
  `phone_country_code` varchar(255) DEFAULT NULL,
  `username` varchar(255) DEFAULT NULL,
  `verification_code` varchar(255) DEFAULT NULL,
  `oem_id` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_username_verifications_on_user_id_and_verification_code` (`user_id`,`verification_code`),
  KEY `index_username_verifications_on_username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `email` varchar(255) DEFAULT '',
  `encrypted_password` varchar(255) NOT NULL DEFAULT '',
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
  `unconfirmed_email` varchar(255) DEFAULT NULL,
  `authentication_token` varchar(255) DEFAULT NULL,
  `firstname` varchar(255) DEFAULT NULL,
  `lastname` varchar(255) DEFAULT NULL,
  `company` varchar(255) DEFAULT NULL,
  `street` varchar(255) DEFAULT NULL,
  `city` varchar(255) DEFAULT NULL,
  `state` varchar(255) DEFAULT NULL,
  `zip` varchar(255) DEFAULT NULL,
  `zip2` varchar(255) DEFAULT NULL,
  `country` varchar(255) DEFAULT NULL,
  `phone` varchar(255) DEFAULT NULL,
  `secquestion1` varchar(255) DEFAULT NULL,
  `secanswer1` varchar(255) DEFAULT NULL,
  `secquestion2` varchar(255) DEFAULT NULL,
  `secanswer2` varchar(255) DEFAULT NULL,
  `secquestion3` varchar(255) DEFAULT NULL,
  `secanswer3` varchar(255) DEFAULT NULL,
  `logged_in_at` datetime DEFAULT NULL,
  `admin` tinyint(1) DEFAULT '0',
  `security_key` varchar(255) DEFAULT NULL,
  `approved` tinyint(1) DEFAULT '0',
  `oem_id` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  `auth_token` varchar(255) DEFAULT NULL,
  `ayla_dev_kit_num` varchar(255) DEFAULT NULL,
  `oem_approved` tinyint(1) DEFAULT '0',
  `terms_token` varchar(255) DEFAULT NULL,
  `terms_email_sent_at` datetime DEFAULT NULL,
  `terms_accepted_at` datetime DEFAULT NULL,
  `terms_accepted` tinyint(1) DEFAULT '0',
  `origin_oem_id` int(11) DEFAULT NULL,
  `phone_country_code` varchar(255) DEFAULT NULL,
  `uuid` varchar(255) DEFAULT NULL,
  `sso_provider_id` int(11) DEFAULT NULL,
  `nickname` varchar(255) DEFAULT NULL,
  `failed_attempts` int(11) DEFAULT '0',
  `unlock_token` varchar(255) DEFAULT NULL,
  `locked_at` datetime DEFAULT NULL,
  `encrypted_mfa_secret` varchar(255) DEFAULT NULL,
  `encrypted_mfa_secret_iv` varchar(255) DEFAULT NULL,
  `encrypted_mfa_secret_salt` varchar(255) DEFAULT NULL,
  `mfa_method` varchar(255) DEFAULT NULL,
  `last_mfa_token_at` datetime DEFAULT NULL,
  `username` varchar(255) DEFAULT '',
  `alternate_email` varchar(255) DEFAULT NULL,
  `alternate_phone` varchar(20) DEFAULT NULL,
  `phone_number` varchar(20) DEFAULT NULL,
  `primary_contact` varchar(20) NOT NULL DEFAULT 'email',
  PRIMARY KEY (`id`),
  UNIQUE KEY `index_users_on_reset_password_token` (`reset_password_token`),
  UNIQUE KEY `index_users_on_confirmation_token` (`confirmation_token`),
  UNIQUE KEY `index_users_on_terms_token` (`terms_token`),
  KEY `index_users_on_email_and_origin_oem_id` (`email`,`origin_oem_id`),
  KEY `by_uuid` (`uuid`),
  KEY `index_users_on_oem_id` (`oem_id`),
  KEY `index_users_on_username_and_origin_oem_id` (`username`,`origin_oem_id`),
  KEY `index_users_on_origin_oem_id` (`origin_oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6935005 DEFAULT CHARSET=utf8;

/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'aylasuperadmin@aylanetworks.com','$2a$10$rTsSoR8AwljGuLK8WaBDxOn8WeBVyeXiH6c0mPV99kVh/EuHwobl6',NULL,NULL,NULL,4,'2020-03-11 11:27:41','2020-03-10 16:33:09','10.8.1.66','10.8.1.65',NULL,'2020-03-10 15:16:54',NULL,NULL,NULL,'Ayla','SuperAdmin','AylaNetworks',NULL,'Sunnyvale',NULL,NULL,NULL,'United States',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,1,NULL,1,1,'2020-03-10 15:16:57','2020-03-11 11:27:41',NULL,NULL,0,'123123',NULL,'2020-03-10 15:16:55',0,1,NULL,'2e6252d2-62e2-11ea-915d-ce25cd19fb85',NULL,NULL,0,NULL,NULL,'gTj9Z/A1p0q6voOS/gNSJiBMVbN1IeI6F4w0IsOJKaE=\n','OMhXjh7Rzoisql6y9e8OAw==\n','68d1751f8bf314c6',NULL,NULL,'aylasuperadmin@aylanetworks.com',NULL,NULL,NULL,'email'),(2,'aylaservice@aylanetworks.com','$2a$10$LCphoN3yHVE56R6lHS9Bw.cpNRi.Cd8Zz7M3ZpJOuKCg93MINdAji',NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,NULL,'2020-03-10 15:16:57',NULL,NULL,NULL,'Service','Ayla','Ayla',NULL,'Sunnyvale',NULL,NULL,NULL,'United States',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,1,1,'2020-03-10 15:16:58','2020-03-10 15:16:58',NULL,NULL,0,NULL,NULL,'2020-03-10 15:16:58',0,1,NULL,'2f1c71b2-62e2-11ea-915d-ce25cd19fb85',NULL,NULL,0,NULL,NULL,'2Y8h1Z5WUZLkfm+4bcvhNSi9aaZXJf12WhX0vLd3Idg=\n','zjlqZts6d51HcveamJlU7g==\n','4db00ed4009b93be',NULL,NULL,'aylaservice@aylanetworks.com',NULL,NULL,NULL,'email'),(3,'aylafeed@aylanetworks.com','$2a$10$qkybxG9H4dumg8yNNaey9OGY7fbUYGVJUdQaTF1I3Luxu74wJkL1G',NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,NULL,'2020-03-10 15:16:59',NULL,NULL,NULL,'Feed','Feed','Ayla',NULL,'Sunnyvale',NULL,NULL,NULL,'United States',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,1,1,'2020-03-10 15:16:59','2020-03-10 15:16:59',NULL,NULL,0,NULL,NULL,'2020-03-10 15:16:59',0,1,NULL,'2fc235ca-62e2-11ea-915d-ce25cd19fb85',NULL,NULL,0,NULL,NULL,'edrLYo5q8kTbeqQIZPsPgAMdgGcwjU3aKNLb5l0AFV0=\n','aMqo7Ikmg2mPMthjlDai9g==\n','7fb3762674a6fbbd',NULL,NULL,'aylafeed@aylanetworks.com',NULL,NULL,NULL,'email'),(4,'rulesadmin@aylanetworks.com','$2a$10$KVU4B69IULR6jdV80MHR5O/4rWM.R5qCPy/0zupltxd6QjTws7UPy',NULL,NULL,NULL,0,NULL,NULL,NULL,NULL,NULL,'2020-03-10 15:17:00',NULL,NULL,NULL,'Rules','Admin','Ayla',NULL,'Sunnyvale',NULL,NULL,NULL,'United States',NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,0,NULL,1,1,'2020-03-10 15:17:00','2020-03-10 15:17:00',NULL,NULL,0,NULL,NULL,'2020-03-10 15:17:00',0,1,NULL,'306df810-62e2-11ea-915d-ce25cd19fb85',NULL,NULL,0,NULL,NULL,'vSueOBLRS4bvj+0VqPj7SrwmVCTWxzj/ZuDkKimb8nM=\n','XAfKx80sJRiIceI2tx4ZKg==\n','b87effb90a61bf3e',NULL,NULL,'rulesadmin@aylanetworks.com',NULL,NULL,NULL,'email');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
