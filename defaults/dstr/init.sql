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

/*!40000 ALTER TABLE `DATABASECHANGELOG` DISABLE KEYS */;
INSERT INTO `DATABASECHANGELOG` VALUES ('1','wquan','db.changelogs/db.changelog-1.0.xml','2020-03-11 09:12:19',1,'EXECUTED','7:172ce5d9ac31362010015270eedd0331','createTable tableName=subscriptions','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.1','wquan','db.changelogs/db.changelog-1.1.xml','2020-03-11 09:12:19',2,'EXECUTED','7:f411b9d86916769d3dabb98502758a52','dropColumn columnName=api-key, tableName=subscriptions','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.2','wquan','db.changelogs/db.changelog-1.2.xml','2020-03-11 09:12:19',3,'EXECUTED','7:e4379686f68be9956ded6d4c86341142','addColumn tableName=subscriptions','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.3','wquan','db.changelogs/db.changelog-1.3.xml','2020-03-11 09:12:19',4,'EXECUTED','7:ac152dd9a9f41e50008fb32dbdccb571','addColumn tableName=subscriptions; addColumn tableName=subscriptions; addColumn tableName=subscriptions','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.4','wquan','db.changelogs/db.changelog-1.4.xml','2020-03-11 09:12:19',5,'EXECUTED','7:9b82e7102bc0a3d2d00cf6827ad1c934','addColumn tableName=subscriptions; addColumn tableName=subscriptions','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.5','wquan','db.changelogs/db.changelog-1.5.xml','2020-03-11 09:12:19',6,'EXECUTED','7:69e4be3c2c64eeefd2c8dda3af2ec41c','addColumn tableName=subscriptions','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.6','wquan','db.changelogs/db.changelog-1.6.xml','2020-03-11 09:12:19',7,'EXECUTED','7:b4092af9c0f46a1c083eabb2770807b0','createIndex indexName=idx_stream_key, tableName=subscriptions','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.7','wquan','db.changelogs/db.changelog-1.7.xml','2020-03-11 09:12:19',8,'EXECUTED','7:05f66052ab5bf31cd959299a72ecde58','dropColumn columnName=connection_count_max, tableName=subscriptions; addColumn tableName=subscriptions; addColumn tableName=subscriptions','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.8','wquan','db.changelogs/db.changelog-1.8.xml','2020-03-11 09:12:19',9,'EXECUTED','7:12d606a2fbe4a3b26009f6b4be80f1b8','createTable tableName=datastream_connection_logs','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.9','wquan','db.changelogs/db.changelog-1.9.xml','2020-03-11 09:12:19',10,'EXECUTED','7:24b0ca738fdc5a89adcfafb466e8a8c4','dropTable tableName=datastream_connection_logs; createTable tableName=datastream_connection_logs','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.10','wquan','db.changelogs/db.changelog-1.10.xml','2020-03-11 09:12:19',11,'EXECUTED','7:cd5c42884b465f3d6e46f7b5a4330a71','dropColumn columnName=date_suspended, tableName=subscriptions; dropColumn columnName=created_at, tableName=subscriptions; dropColumn columnName=updated_at, tableName=subscriptions','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.11','wquan','db.changelogs/db.changelog-1.11.xml','2020-03-11 09:12:20',12,'EXECUTED','7:e466477166e1d001d7bfb1ac966713d2','addColumn tableName=subscriptions; addColumn tableName=subscriptions; addColumn tableName=subscriptions; addColumn tableName=datastream_connection_logs','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.12','wquan','db.changelogs/db.changelog-1.12.xml','2020-03-11 09:12:20',13,'EXECUTED','7:fdf0316945ec8fa1efa2e767cef44ad2','addColumn tableName=subscriptions','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.13','wquan','db.changelogs/db.changelog-1.13.xml','2020-03-11 09:12:20',14,'EXECUTED','7:cbde5bf30150f1d3489223ec18a51af7','createTable tableName=oem_access_rules','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.14','wquan','db.changelogs/db.changelog-1.14.xml','2020-03-11 09:12:20',15,'EXECUTED','7:a29f82c9823af93a8a36eb8593539484','modifyDataType columnName=message_routing_key, tableName=subscriptions; modifyDataType columnName=description, tableName=subscriptions','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.15','wquan','db.changelogs/db.changelog-1.15.xml','2020-03-11 09:12:20',16,'EXECUTED','7:792433b4ca5a324f73422bc023e86deb','modifyDataType columnName=message_routing_key, tableName=datastream_connection_logs','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.16','wquan','db.changelogs/db.changelog-1.16.xml','2020-03-11 09:12:20',17,'EXECUTED','7:7149d57fa6eb89f70efb4ccae8ea30e9','dropTable tableName=datastream_connection_logs; createTable tableName=datastream_connection_logs','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.17','wquan','db.changelogs/db.changelog-1.17.xml','2020-03-11 09:12:20',18,'EXECUTED','7:587b3395a273deaa3c5619c2ab2d5b09','createIndex indexName=idx_stream_key, tableName=datastream_connection_logs','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.18','wquan','db.changelogs/db.changelog-1.18.xml','2020-03-11 09:12:20',19,'EXECUTED','7:ae88cf819f01a3b601164948933cbe08','addColumn tableName=subscriptions','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.19','wquan','db.changelogs/db.changelog-1.19.xml','2020-03-11 09:12:20',20,'EXECUTED','7:f5add8bc77c5d95d029dec6273a0c01b','addColumn tableName=datastream_connection_logs; addColumn tableName=datastream_connection_logs','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.20','wquan','db.changelogs/db.changelog-1.20.xml','2020-03-11 09:12:20',21,'EXECUTED','7:3c389b625c627b9eaca586b855819132','sql; sql; sql; sql; sql','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.21','wquan','db.changelogs/db.changelog-1.21.xml','2020-03-11 09:12:20',22,'EXECUTED','7:17692237610503032d3a229e3d83052e','addColumn tableName=subscriptions','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.22','wquan','db.changelogs/db.changelog-1.22.xml','2020-03-11 09:12:20',23,'EXECUTED','7:a2766ba95aa78a948465b55b3496c2b2','createTable tableName=oem_quotas','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.22','wquan','db.changelogs/db.changelog-1.23.xml','2020-03-11 09:12:20',24,'EXECUTED','7:896ba7eda0bf6da2c2a9ad79af588b9d','createIndex indexName=idx_oem_id, tableName=oem_quotas','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.24','wquan','db.changelogs/db.changelog-1.24.xml','2020-03-11 09:12:20',25,'EXECUTED','7:40340aaa67db5c9e10acc9f1934da0cc','addColumn tableName=oem_quotas; sql','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.25','wquan','db.changelogs/db.changelog-1.25.xml','2020-03-11 09:12:20',26,'EXECUTED','7:225853eeb137e6a3c1d56b6220e93e9a','addColumn tableName=subscriptions','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.26','wquan','db.changelogs/db.changelog-1.26.xml','2020-03-11 09:12:20',27,'EXECUTED','7:ada47cf9db28b7223450f152ebf2e385','createTable tableName=mobile_dsn_subscriptions; createIndex indexName=idx_user_id, tableName=mobile_dsn_subscriptions; createIndex indexName=idx_dsn_id, tableName=mobile_dsn_subscriptions; createIndex indexName=idx_subscription_id, tableName=mobil...','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.27','wquan','db.changelogs/db.changelog-1.27.xml','2020-03-11 09:12:21',28,'EXECUTED','7:f454c8649c183040109381a8b9665654','createIndex indexName=idx_oem_id, tableName=subscriptions','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.28','wquan','db.changelogs/db.changelog-1.28.xml','2020-03-11 09:12:21',29,'EXECUTED','7:9d9fb04f3a68d566c31c3a9ae290347b','addColumn tableName=datastream_connection_logs','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.29','wquan','db.changelogs/db.changelog-1.29.xml','2020-03-11 09:12:21',30,'EXECUTED','7:f61424daf61ddd53d30090ae2580884c','modifyDataType columnName=property_name, tableName=subscriptions','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.30','wquan','db.changelogs/db.changelog-1.30.xml','2020-03-11 09:12:21',31,'EXECUTED','7:97bef8be8f8e7556a00ede33fea052d4','modifyDataType columnName=dsn, tableName=subscriptions; modifyDataType columnName=oem_model, tableName=subscriptions','',NULL,'3.5.1',NULL,NULL,'3917939186'),('1.31','wquan','db.changelogs/db.changelog-1.31.xml','2020-03-11 09:12:21',32,'EXECUTED','7:3610bc865b71d6a12ad81047903a3e3d','addColumn tableName=oem_quotas','',NULL,'3.5.1',NULL,NULL,'3917939186');
/*!40000 ALTER TABLE `DATABASECHANGELOG` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `DATABASECHANGELOGLOCK` (
  `ID` int(11) NOT NULL,
  `LOCKED` bit(1) NOT NULL,
  `LOCKGRANTED` datetime DEFAULT NULL,
  `LOCKEDBY` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`ID`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

/*!40000 ALTER TABLE `DATABASECHANGELOGLOCK` DISABLE KEYS */;
INSERT INTO `DATABASECHANGELOGLOCK` VALUES (1,'\0',NULL,NULL);
/*!40000 ALTER TABLE `DATABASECHANGELOGLOCK` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `datastream_connection_logs` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `oem` varchar(255) DEFAULT NULL,
  `client_type` varchar(255) DEFAULT NULL,
  `subscription_type` varchar(255) DEFAULT NULL,
  `remote_host` varchar(255) DEFAULT NULL,
  `local_host` varchar(255) DEFAULT NULL,
  `batch_size` bigint(20) DEFAULT NULL,
  `connect_date` datetime DEFAULT NULL,
  `disconnect_date` datetime DEFAULT NULL,
  `message_count_tx` bigint(20) DEFAULT NULL,
  `message_count_rx` bigint(20) DEFAULT NULL,
  `message_bytes_tx` bigint(20) DEFAULT NULL,
  `message_bytes_rx` bigint(20) DEFAULT NULL,
  `stream_key` varchar(255) DEFAULT NULL,
  `transport` varchar(255) DEFAULT NULL,
  `message_routing_key` text,
  `message_queue_name` varchar(255) DEFAULT NULL,
  `correlation_id` varchar(255) DEFAULT NULL,
  `is_connect_log` bit(1) DEFAULT NULL,
  `seconds_connected` bigint(20) DEFAULT NULL,
  `log_type` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `disconnect_reason` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_stream_key` (`stream_key`)
) ENGINE=InnoDB AUTO_INCREMENT=12158615 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `mobile_dsn_subscriptions` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) NOT NULL,
  `dsn` varchar(255) NOT NULL,
  `subscription_id` bigint(20) NOT NULL,
  `stream_key` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_dsn_id` (`dsn`),
  KEY `idx_subscription_id` (`subscription_id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `oem_access_rules` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) NOT NULL,
  `oem` varchar(255) NOT NULL,
  `role` varchar(255) NOT NULL,
  `oem_model` varchar(255) NOT NULL,
  `property_name` varchar(255) DEFAULT NULL,
  `client_type` varchar(255) DEFAULT NULL,
  `subscription_type` varchar(255) DEFAULT NULL,
  `access_grant` bit(1) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1573 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `oem_quotas` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `oem_id` varchar(255) NOT NULL,
  `created_at` datetime NOT NULL,
  `max_subscriptions` int(11) NOT NULL,
  `max_queue_size` int(11) NOT NULL,
  `max_replay_buffer_size` int(11) DEFAULT NULL,
  `mobileDss` bit(1) DEFAULT b'1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_oem_id` (`oem_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1003 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `queue_jobs` (
  `queue_name` varchar(255) NOT NULL,
  `host_name` varchar(255) NOT NULL,
  `created_at` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `subscriptions` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `oem` varchar(255) NOT NULL,
  `dsn` text,
  `property_name` text,
  `filter` varchar(255) DEFAULT NULL,
  `batch_size` bigint(20) DEFAULT NULL,
  `is_suspended` bit(1) DEFAULT NULL,
  `api_key` varchar(255) DEFAULT NULL,
  `oem_model` text,
  `message_queue_name` varchar(255) DEFAULT NULL,
  `message_routing_key` text,
  `client_type` varchar(255) DEFAULT NULL,
  `subscription_type` varchar(255) DEFAULT NULL,
  `stream_key` varchar(255) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `description` text,
  `date_suspended` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `user_id` bigint(20) DEFAULT NULL,
  `resource_tags` text,
  `user_uuid` text,
  `role_name` text,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_stream_key` (`stream_key`),
  KEY `idx_oem_id` (`oem`)
) ENGINE=InnoDB AUTO_INCREMENT=17478 DEFAULT CHARSET=latin1;
