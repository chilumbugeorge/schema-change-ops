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
INSERT INTO `DATABASECHANGELOG` VALUES ('1','VByelov','db.changelogs/db.changelog-1.0.xml','2020-03-11 11:06:03',1,'EXECUTED','7:fb8ded083f8c47da0d23e585b3b9d927','createTable tableName=feeds; createIndex indexName=idx_schedule, tableName=feeds; createIndex indexName=idx_property_id, tableName=feeds; createIndex indexName=idx_schedule_batch, tableName=feeds; createIndex indexName=idx_dsn_type, tableName=feeds','',NULL,'3.5.3',NULL,NULL,'3924763120'),('add table publisher_nodes','vbyelov','db.changelogs/db.changelog-1.1.xml','2020-03-11 11:06:03',2,'EXECUTED','7:937e16ddb5966f1b403800679b1b113a','createTable tableName=publisher_nodes; createIndex indexName=idx_nodes_updated, tableName=publisher_nodes; createIndex indexName=idx_nodes_uuid, tableName=publisher_nodes','',NULL,'3.5.3',NULL,NULL,'3924763120'),('create indexes on \'created_at\' and \'updated_at\' columns in table \'feeds\'','vbyelov','db.changelogs/db.changelog-1.3.xml','2020-03-11 11:06:03',3,'EXECUTED','7:a3af7cde306bdb5eabbb9dd659311839','createIndex indexName=idx_feeds_updated, tableName=feeds; createIndex indexName=idx_feeds_created, tableName=feeds','',NULL,'3.5.3',NULL,NULL,'3924763120'),('add column property name in table feeds','(generated)','db.changelogs/db.changelog-1.4.xml','2020-03-11 11:06:03',4,'EXECUTED','7:cba2eb1312d6c897e81ad00ef3a7f4db','addColumn tableName=feeds','',NULL,'3.5.3',NULL,NULL,'3924763120'),('remove index on property_id in table feeds','(generated)','db.changelogs/db.changelog-1.4.xml','2020-03-11 11:06:03',5,'EXECUTED','7:527a81a069e440b908ef1f10e69fc9c3','dropIndex indexName=idx_property_id, tableName=feeds','',NULL,'3.5.3',NULL,NULL,'3924763120'),('remove not null constraint on property_id in table feeds','(generated)','db.changelogs/db.changelog-1.4.xml','2020-03-11 11:06:03',6,'EXECUTED','7:b17e51b3c43689a020f9595372afb756','dropNotNullConstraint columnName=property_id, tableName=feeds','',NULL,'3.5.3',NULL,NULL,'3924763120'),('Remove column property id','(generated)','db.changelogs/db.changelog-1.5.xml','2020-03-11 11:06:03',7,'EXECUTED','7:303da5de145d35983f33afd177ed61f1','dropColumn columnName=property_id, tableName=feeds','',NULL,'3.5.3',NULL,NULL,'3924763120'),('Add column timezone','(generated)','db.changelogs/db.changelog-1.6.xml','2020-03-11 11:06:03',8,'EXECUTED','7:966033b3aef226724c5877343eaca4f5','addColumn tableName=feeds','',NULL,'3.5.3',NULL,NULL,'3924763120'),('create indexes on \'timezone\' columns in table \'feeds\'','(generated)','db.changelogs/db.changelog-1.6.xml','2020-03-11 11:06:03',9,'EXECUTED','7:7f79200048ed4acf8c6aa0bc0e173b81','createIndex indexName=idx_feeds_timezone, tableName=feeds','',NULL,'3.5.3',NULL,NULL,'3924763120');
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

CREATE TABLE IF NOT EXISTS `feeds` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `dsn` varchar(255) NOT NULL,
  `property_name` varchar(255) DEFAULT NULL,
  `timezone` varchar(255) DEFAULT NULL,
  `property_id` bigint(20) DEFAULT NULL,
  `feed_type` varchar(50) NOT NULL,
  `feed_data` varchar(50) NOT NULL,
  `feed_schedule` varchar(15) NOT NULL,
  `publish_batch` int(11) NOT NULL,
  `params` varchar(255) NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_dsn_type` (`dsn`,`feed_type`,`feed_data`),
  KEY `idx_schedule` (`feed_schedule`),
  KEY `idx_schedule_batch` (`feed_schedule`,`publish_batch`),
  KEY `idx_feeds_updated` (`updated_at`),
  KEY `idx_feeds_created` (`created_at`),
  KEY `idx_feeds_timezone` (`timezone`)
) ENGINE=InnoDB AUTO_INCREMENT=118644 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `publisher_nodes` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `uuid` varchar(50) NOT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_nodes_updated` (`updated_at`),
  KEY `idx_nodes_uuid` (`uuid`)
) ENGINE=InnoDB AUTO_INCREMENT=23762406 DEFAULT CHARSET=latin1;

/*!40000 ALTER TABLE `publisher_nodes` DISABLE KEYS */;
INSERT INTO `publisher_nodes` VALUES (5121,'0f0af809-eaa1-4605-80e2-6bfbc6b27a4d','2020-03-12 04:12:08','2020-03-12 04:12:08');
/*!40000 ALTER TABLE `publisher_nodes` ENABLE KEYS */;
