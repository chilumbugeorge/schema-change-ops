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
INSERT INTO `DATABASECHANGELOG` VALUES ('1481843662961-1','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:24',1,'EXECUTED','7:e30322cf1e3af707b566e79b8d44222f','createTable tableName=rules','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-2','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:24',2,'EXECUTED','7:641ab0e0e1712961ca484f91fc0754e3','createTable tableName=rule_subjects','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-6','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:24',3,'EXECUTED','7:19b2024ce7d1d2e60afcaf30e4745903','createIndex indexName=rule_subjects_indx, tableName=rule_subjects','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-7','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:24',4,'EXECUTED','7:283d82f6a9e698e8c961fd1de45e08a7','createIndex indexName=rule_subjects_name_indx, tableName=rule_subjects','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843663961-1','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:24',5,'EXECUTED','7:716a638309d18fa3d8a0037ed748f557','createIndex indexName=rule_subjects_origin_indx, tableName=rule_subjects','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843663961-2','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:24',6,'EXECUTED','7:47907d1c81179f11aded134b8ae767d3','createIndex indexName=rule_subjects_details_indx, tableName=rule_subjects','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-8','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:24',7,'EXECUTED','7:f5b16c10daee7e0b2a20562a71e7c2a3','addUniqueConstraint constraintName=rule_subjects_rule_id_slot_indx, tableName=rule_subjects','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-9','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:24',8,'EXECUTED','7:c5d2b3bdf8943b31082f0fe9875e79c2','addUniqueConstraint constraintName=rule_uuid_indx, tableName=rules','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-10','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:24',9,'EXECUTED','7:e8849a3839be160f410ffce85d7b7541','createIndex indexName=rule_user_uuid_indx, tableName=rules','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-11','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:24',10,'EXECUTED','7:0c487493627fd6d96a048506ef680fbe','createTable tableName=actions','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-12','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:24',11,'EXECUTED','7:f716d7a1af7f20c6c0c5e30064a7716c','createIndex indexName=action_name_indx, tableName=actions','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-13','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:25',12,'EXECUTED','7:607053c4059838f8e7fc1be73b07452f','addUniqueConstraint constraintName=action_uuid_indx, tableName=actions','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-14','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:25',13,'EXECUTED','7:8843742c8c0906840e388309fa962433','createIndex indexName=action_user_uuid_indx, tableName=actions','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-15','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:25',14,'EXECUTED','7:cf907c5f1f9338d6ade9d382a7f45600','createTable tableName=rule_actions','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-16','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:25',15,'EXECUTED','7:165afac97b3542879f460b5a81d8d9f7','createIndex indexName=rule_actions_rule_uuid_indx, tableName=rule_actions','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-17','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:25',16,'EXECUTED','7:cb512edc4cb9a05edc2dd6867a0bb844','createIndex indexName=rule_actions_action_uuid_indx, tableName=rule_actions','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-18','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:25',17,'EXECUTED','7:9247f29e6771039a8cae86d33e92a5e6','createTable tableName=action_parameters','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-19','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:25',18,'EXECUTED','7:3a8a2c2c9a38b313c1ce92a13a1f571d','createIndex indexName=action_params_action_id_indx, tableName=action_parameters','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-20','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:25',19,'EXECUTED','7:6b51c7794e7986e0323c8b7692b4d967','addUniqueConstraint constraintName=rule_actions_rule_id_action_id_indx, tableName=rule_actions','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-21','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:25',20,'EXECUTED','7:1fd3fd0851ed56e8267eeccbab288329','createIndex indexName=action_params_action_uuid_indx, tableName=action_parameters','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-22','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:25',21,'EXECUTED','7:feea85068f89fd43793c6ff8aac842fc','createIndex indexName=rule_actions_rule_id_indx, tableName=rule_actions','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-23','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:25',22,'EXECUTED','7:9f4e4a69e26c4b684c94d00b3ef8b5e4','createIndex indexName=rule_actions_action_id_indx, tableName=rule_actions','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-24','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:25',23,'EXECUTED','7:1f91dff6efa9ca16bcfb971dbd803564','addUniqueConstraint constraintName=rule_actions_rule_uuid_action_uuid_indx, tableName=rule_actions','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-26','(generated)','classpath:liquibase-createdb.xml','2020-03-11 12:08:25',24,'EXECUTED','7:6edd99185922d6cbb5dc6b364dbd7867','addColumn tableName=rule_subjects','',NULL,'3.5.4',NULL,NULL,'3928504357'),('1481843662961-1001','(generated)','classpath:liquibase-updatedb-01.xml','2020-03-11 12:10:41',25,'EXECUTED','7:27478b7a8ffc7840b307c67907b81d8c','addColumn tableName=rule_subjects','',NULL,'3.5.4',NULL,NULL,'3928640974'),('1481843662961-1006','(generated)','classpath:liquibase-updatedb-01.xml','2020-03-11 12:10:41',26,'EXECUTED','7:dd289bfd859641a03a7446e34950011e','addColumn tableName=rule_subjects; createIndex indexName=rule_subjects_is_abstract_indx, tableName=rule_subjects','',NULL,'3.5.4',NULL,NULL,'3928640974'),('1481843662961-1011','(generated)','classpath:liquibase-updatedb-01.xml','2020-03-11 12:10:41',27,'EXECUTED','7:9bc543fa15c58d55b27975538796f6b7','addColumn tableName=rule_subjects','',NULL,'3.5.4',NULL,NULL,'3928640974'),('1481843662961-1016','(generated)','classpath:liquibase-updatedb-01.xml','2020-03-11 12:10:41',28,'EXECUTED','7:912f97cf220e680efc444cd03e3f1a21','createTable tableName=rule_parameters','',NULL,'3.5.4',NULL,NULL,'3928640974'),('1481843662961-1021','(generated)','classpath:liquibase-updatedb-01.xml','2020-03-11 12:10:41',29,'EXECUTED','7:c8625befbc69bef02d5cd5c29e141a37','createIndex indexName=rule_params_rule_id_indx, tableName=rule_parameters','',NULL,'3.5.4',NULL,NULL,'3928640974'),('1481843662961-1026','(generated)','classpath:liquibase-updatedb-01.xml','2020-03-11 12:10:41',30,'EXECUTED','7:fcb22df718e39849a8b8116f4d25fabe','createIndex indexName=rule_params_rule_uuid_indx, tableName=rule_parameters','',NULL,'3.5.4',NULL,NULL,'3928640974'),('1481843662961-1031','(generated)','classpath:liquibase-updatedb-01.xml','2020-03-11 12:10:41',31,'EXECUTED','7:b96dcc7b8d8e5ae044f5da2c9459fada','addColumn tableName=rules','',NULL,'3.5.4',NULL,NULL,'3928640974'),('1481843662961-1036','(generated)','classpath:liquibase-updatedb-01.xml','2020-03-11 12:10:41',32,'EXECUTED','7:1ddc45434fc75b77068f55baf2cc38e1','addColumn tableName=rules','',NULL,'3.5.4',NULL,NULL,'3928640974'),('1481843662961-1041','(generated)','classpath:liquibase-updatedb-01.xml','2020-03-11 12:10:41',33,'EXECUTED','7:e02a39020af147ae22036a6fb4b52152','createTable tableName=action_types','',NULL,'3.5.4',NULL,NULL,'3928640974'),('1481843662961-1046','(generated)','classpath:liquibase-updatedb-01.xml','2020-03-11 12:10:41',34,'EXECUTED','7:afb71673c6620b2f5ceb51e496060300','addUniqueConstraint constraintName=action_types_name_indx, tableName=action_types','',NULL,'3.5.4',NULL,NULL,'3928640974'),('1481843662961-1051','(generated)','classpath:liquibase-updatedb-01.xml','2020-03-11 12:10:41',35,'EXECUTED','7:4773a8295a435da9b5c46eb2f0d10e8b','addUniqueConstraint constraintName=action_types_uuid_indx, tableName=action_types','',NULL,'3.5.4',NULL,NULL,'3928640974'),('1481843662961-1056','(generated)','classpath:liquibase-updatedb-01.xml','2020-03-11 12:10:42',36,'EXECUTED','7:0081eeeea3bced7b7573d58cf5a175b3','modifyDataType columnName=predicate, tableName=rule_subjects; modifyDataType columnName=id, tableName=action_parameters; addAutoIncrement columnName=id, tableName=action_parameters; modifyDataType columnName=action_id, tableName=action_parameters;...','',NULL,'3.5.4',NULL,NULL,'3928640974'),('1481843662961-1061','(generated)','classpath:liquibase-updatedb-01.xml','2020-03-11 12:10:42',37,'EXECUTED','7:2aff9978b7f247a6960a13fc8a57ba88','createTable tableName=rule_permissions; addUniqueConstraint constraintName=pk_rule_permission, tableName=rule_permissions; createIndex indexName=rule_perm_rule_uuid_indx, tableName=rule_permissions','',NULL,'3.5.4',NULL,NULL,'3928640974'),('1481843662961-1066','(generated)','classpath:liquibase-updatedb-01.xml','2020-03-11 12:10:42',38,'EXECUTED','7:04c2965479520ac06034c6cdbd24604e','createTable tableName=action_permissions; addUniqueConstraint constraintName=pk_action_permission, tableName=action_permissions; createIndex indexName=action_perm_action_uuid_indx, tableName=action_permissions','',NULL,'3.5.4',NULL,NULL,'3928640974'),('1481843662961-1071','(generated)','classpath:liquibase-updatedb-01.xml','2020-03-11 12:10:42',39,'EXECUTED','7:90fa2e5c372a3ef66ce9397824ae8265','addColumn tableName=actions; addColumn tableName=actions','',NULL,'3.5.4',NULL,NULL,'3928640974'),('1481843662961-1076','(generated)','classpath:liquibase-updatedb-02.xml','2020-03-11 12:13:23',40,'EXECUTED','7:cbfefd5ae35c8950745e63405e093269','addColumn tableName=actions; createIndex indexName=actions_is_abstract_indx, tableName=actions','',NULL,'3.5.4',NULL,NULL,'3928803684'),('1481843662961-1081','(generated)','classpath:liquibase-updatedb-02.xml','2020-03-11 12:13:23',41,'EXECUTED','7:cee834d1ecb42ebcb910cc9df7b453d6','createTable tableName=proxy_states; createIndex indexName=proxy_states_rule_uuid_dsn_indx, tableName=proxy_states; createIndex indexName=proxy_states_dsn_indx, tableName=proxy_states; createIndex indexName=proxy_states_rule_uuid_indx, tableName=pr...','',NULL,'3.5.4',NULL,NULL,'3928803684'),('1481843662961-1086','(generated)','classpath:liquibase-updatedb-02.xml','2020-03-11 12:13:24',42,'EXECUTED','7:ea5a98e81f13b017cf7182e30c84f2d4','createTable tableName=proxy_states_history; createIndex indexName=proxy_states_hist_rule_uuid_indx, tableName=proxy_states_history; createIndex indexName=proxy_states_hist_dsn_indx, tableName=proxy_states_history','',NULL,'3.5.4',NULL,NULL,'3928803684'),('1481843662961-1076','(generated)','classpath:liquibase-updatedb-03.xml','2020-03-11 12:15:42',43,'MARK_RAN','7:cbfefd5ae35c8950745e63405e093269','addColumn tableName=actions; createIndex indexName=actions_is_abstract_indx, tableName=actions','',NULL,'3.5.4',NULL,NULL,'3928941966'),('1481843662961-1091','(generated)','classpath:liquibase-updatedb-03.xml','2020-03-11 12:15:42',44,'EXECUTED','7:fa04a0fafe152721a5ea5784662c6ae3','dropTable tableName=proxy_states','',NULL,'3.5.4',NULL,NULL,'3928941966'),('1481843662961-1096','(generated)','classpath:liquibase-updatedb-03.xml','2020-03-11 12:15:42',45,'EXECUTED','7:5f6029c1befea0414b85884fc505bc7c','dropTable tableName=proxy_states_history','',NULL,'3.5.4',NULL,NULL,'3928941966'),('1481843662961-1101','(generated)','classpath:liquibase-updatedb-04.xml','2020-03-11 12:17:57',46,'EXECUTED','7:ae973af7d8cbe4d2e876ec3137b1723f','addColumn tableName=actions','',NULL,'3.5.4',NULL,NULL,'3929077200'),('1481843662961-1106','(generated)','classpath:liquibase-updatedb-04.xml','2020-03-11 12:17:57',47,'EXECUTED','7:5468035a1f44aca9cd13117c9d6616f1','addColumn tableName=actions; createIndex indexName=actions_oem_indx, tableName=actions','',NULL,'3.5.4',NULL,NULL,'3929077200'),('1481843662961-1111','(generated)','classpath:liquibase-updatedb-04.xml','2020-03-11 12:17:57',48,'EXECUTED','7:be0959bd499a857ea2819805502398a3','addColumn tableName=rules; createIndex indexName=rules_oem_indx, tableName=rules','',NULL,'3.5.4',NULL,NULL,'3929077200'),('1481843662961-1116','(generated)','classpath:liquibase-updatedb-04.xml','2020-03-11 12:17:57',49,'EXECUTED','7:acb568cc79eac5736570664dc8904e5b','addColumn tableName=rules','',NULL,'3.5.4',NULL,NULL,'3929077200'),('1481843662961-1121','(generated)','classpath:liquibase-updatedb-04.xml','2020-03-11 12:17:57',50,'EXECUTED','7:77e4d855c11480afebaeb8a33add7914','addColumn tableName=rules; createIndex indexName=rules_is_deleted_uuid_indx, tableName=rules','',NULL,'3.5.4',NULL,NULL,'3929077200'),('1481843662961-1126','(generated)','classpath:liquibase-updatedb-04.xml','2020-03-11 12:17:57',51,'EXECUTED','7:3673219a327e1b1bab56f11f480b89e8','addColumn tableName=rules; createIndex indexName=rules_template_uuid_indx, tableName=rules','',NULL,'3.5.4',NULL,NULL,'3929077200'),('1481843662961-1131','(generated)','classpath:liquibase-updatedb-04.xml','2020-03-11 12:17:57',52,'EXECUTED','7:ac942d58975b792332b85e72084c8753','addColumn tableName=rule_subjects','',NULL,'3.5.4',NULL,NULL,'3929077200'),('1481843662961-1136','(generated)','classpath:liquibase-updatedb-05.xml','2020-03-11 12:20:16',53,'EXECUTED','7:9b5c78e63f9ac9008b4ca6c1afdddcae','addColumn tableName=rule_subjects','',NULL,'3.5.4',NULL,NULL,'3929216346'),('1481843662961-1137','(generated)','classpath:liquibase-updatedb-06.xml','2020-03-11 12:22:33',54,'EXECUTED','7:cd9261a0480f3d8ff1a37a3b4c0d11c0','modifyDataType columnName=value, tableName=action_parameters','',NULL,'3.5.4',NULL,NULL,'3929353300'),('1481843662962-1150','(generated)','classpath:liquibase-updatedb-07.xml','2020-03-11 12:25:11',55,'EXECUTED','7:452e014eb4f7783865074737bd2c780a','modifyDataType columnName=user_uuid, tableName=actions; modifyDataType columnName=created_by, tableName=actions; modifyDataType columnName=updated_by, tableName=actions; modifyDataType columnName=updated_by, tableName=action_types; modifyDataType ...','',NULL,'3.5.4',NULL,NULL,'3929510953'),('1481843662962-1160','(generated)','classpath:liquibase-updatedb-07.xml','2020-03-11 12:25:11',56,'EXECUTED','7:0b18acb90d86434279728201abd483d9','addColumn tableName=rules','',NULL,'3.5.4',NULL,NULL,'3929510953'),('1481843662963-1150','(generated)','classpath:liquibase-updatedb-08.xml','2020-03-11 12:27:28',57,'EXECUTED','7:f84b59adafba45e1536d2f26de50acdd','modifyDataType columnName=rule_id, tableName=rule_parameters; modifyDataType columnName=rule_uuid, tableName=rule_parameters','',NULL,'3.5.4',NULL,NULL,'3929648577'),('1481843662963-1180','(generated)','classpath:liquibase-updatedb-08.xml','2020-03-11 12:27:28',58,'EXECUTED','7:9a02b512bea047cd0cf4c3b1183115cd','modifyDataType columnName=value, tableName=rule_parameters','',NULL,'3.5.4',NULL,NULL,'3929648577'),('1481843662964-10','(generated)','classpath:liquibase-updatedb-09.xml','2020-03-11 12:29:44',59,'EXECUTED','7:ba61aa7a4b5e8dd82567e6a0439f24ee','createIndex indexName=rule_subjects_oem_indx, tableName=rule_subjects','',NULL,'3.5.4',NULL,NULL,'3929784703'),('1481843662964-20','(generated)','classpath:liquibase-updatedb-09.xml','2020-03-11 12:29:44',60,'EXECUTED','7:397f33c377b1f530846eb05e7e99e036','createTable tableName=oems','',NULL,'3.5.4',NULL,NULL,'3929784703'),('1481843662964-30','(generated)','classpath:liquibase-updatedb-09.xml','2020-03-11 12:29:44',61,'EXECUTED','7:e87e1a9c7d9ee59a885425565fe349f6','createIndex indexName=oems_name_indx, tableName=oems','',NULL,'3.5.4',NULL,NULL,'3929784703');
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

CREATE TABLE IF NOT EXISTS `action_parameters` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `action_uuid` varchar(255) DEFAULT NULL,
  `action_id` bigint(20) DEFAULT NULL,
  `key` varchar(255) NOT NULL,
  `value` text,
  `type` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `action_params_action_id_indx` (`action_id`),
  KEY `action_params_action_uuid_indx` (`action_uuid`)
) ENGINE=InnoDB AUTO_INCREMENT=1585039960 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `action_permissions` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `action_id` bigint(20) NOT NULL,
  `action_uuid` varchar(36) NOT NULL,
  `role` varchar(255) NOT NULL,
  `type` varchar(30) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `created_by` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `pk_action_permission` (`action_uuid`,`role`,`type`),
  KEY `action_perm_action_uuid_indx` (`action_uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `action_types` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `uuid` varchar(36) NOT NULL,
  `name` varchar(255) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `is_enabled` tinyint(1) NOT NULL,
  `tags` varchar(511) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `updated_by` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `action_types_name_indx` (`name`),
  UNIQUE KEY `action_types_uuid_indx` (`uuid`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=latin1;

/*!40000 ALTER TABLE `action_types` DISABLE KEYS */;
INSERT INTO `action_types` VALUES (1,'936ee750-6394-11ea-b91f-89bd052d763a','DATAPOINT','action to create a datapoint',1,NULL,'2020-03-11 12:33:56.805000','2020-03-11 12:33:56.671000','11111111-1111-1111-1111-111111111111'),(2,'939226c0-6394-11ea-b91f-89bd052d763a','EMAIL','action to send an email',1,NULL,'2020-03-11 12:33:57.036000','2020-03-11 12:33:57.032000','11111111-1111-1111-1111-111111111111'),(3,'9395a930-6394-11ea-b91f-89bd052d763a','SMS','action to send and SMS',1,NULL,'2020-03-11 12:33:57.059000','2020-03-11 12:33:57.052000','11111111-1111-1111-1111-111111111111'),(4,'93981a30-6394-11ea-b91f-89bd052d763a','DIAGNOSTIC','action to set diagnostic state',1,NULL,'2020-03-11 12:33:57.075000','2020-03-11 12:33:57.069000','11111111-1111-1111-1111-111111111111'),(5,'939a3d10-6394-11ea-b91f-89bd052d763a','URL','action to call a URL',1,NULL,'2020-03-11 12:33:57.089000','2020-03-11 12:33:57.085000','11111111-1111-1111-1111-111111111111'),(6,'939c8700-6394-11ea-b91f-89bd052d763a','AMS_EMAIL','action to call AMS with send email request',1,NULL,'2020-03-11 12:33:57.104000','2020-03-11 12:33:57.098000','11111111-1111-1111-1111-111111111111'),(7,'939fbb50-6394-11ea-b91f-89bd052d763a','AMS_SMS','action to call AMS with send sms request',1,NULL,'2020-03-11 12:33:57.125000','2020-03-11 12:33:57.117000','11111111-1111-1111-1111-111111111111'),(8,'93a1de30-6394-11ea-b91f-89bd052d763a','AMS_KAFKA','action to send Kafka message to AMS',1,NULL,'2020-03-11 12:33:57.139000','2020-03-11 12:33:57.133000','11111111-1111-1111-1111-111111111111'),(9,'93a5d5d0-6394-11ea-b91f-89bd052d763a','DATASTREAM','action to stream data pipeline events to Kinesis destination defined by OEM',1,NULL,'2020-03-11 12:33:57.165000','2020-03-11 12:33:57.160000','11111111-1111-1111-1111-111111111111'),(10,'93a8e310-6394-11ea-b91f-89bd052d763a','DATASTREAM_EVENTHUB','action to stream data pipeline events to Event Hub destination defined by OEM',1,NULL,'2020-03-11 12:33:57.185000','2020-03-11 12:33:57.181000','11111111-1111-1111-1111-111111111111');
/*!40000 ALTER TABLE `action_types` ENABLE KEYS */;

CREATE TABLE IF NOT EXISTS `actions` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `type` varchar(255) DEFAULT NULL,
  `scope` varchar(20) DEFAULT NULL,
  `oem` varchar(127) DEFAULT NULL,
  `is_abstract` tinyint(1) DEFAULT NULL,
  `uuid` varchar(36) NOT NULL,
  `user_uuid` varchar(255) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `created_by` varchar(255) DEFAULT NULL,
  `updated_at` datetime(6) NOT NULL,
  `updated_by` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `action_uuid_indx` (`uuid`),
  KEY `action_name_indx` (`name`),
  KEY `action_user_uuid_indx` (`user_uuid`),
  KEY `actions_is_abstract_indx` (`is_abstract`),
  KEY `actions_oem_indx` (`oem`)
) ENGINE=InnoDB AUTO_INCREMENT=47234642 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `deleted_destinations` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `destination_uuid` varchar(127) NOT NULL,
  `type` varchar(36) DEFAULT NULL,
  `oem` varchar(127) DEFAULT NULL,
  `state` varchar(36) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `created_by` varchar(127) NOT NULL,
  `updated_by` varchar(127) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `deleted_destinations_dest_uuid_indx` (`destination_uuid`),
  KEY `deleted_destinations_oem_indx` (`oem`)
) ENGINE=InnoDB AUTO_INCREMENT=309238 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `deleted_devices` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `dsn` varchar(127) NOT NULL,
  `state` varchar(36) NOT NULL,
  `oem` varchar(127) DEFAULT NULL,
  `ids` varchar(2048) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `created_by` varchar(127) NOT NULL,
  `updated_by` varchar(127) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `deleted_devices_oem_indx` (`oem`),
  KEY `deleted_devices_dsn_indx1` (`dsn`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `deleted_triggers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `trigger_key` int(11) NOT NULL,
  `property_id` int(11) DEFAULT NULL,
  `dsn` varchar(127) DEFAULT NULL,
  `property_name` varchar(255) DEFAULT NULL,
  `property_nickname` varchar(255) DEFAULT NULL,
  `device_nickname` varchar(255) DEFAULT NULL,
  `rule_uuid` varchar(36) DEFAULT NULL,
  `state` varchar(36) NOT NULL,
  `oem` varchar(127) NOT NULL,
  `ids` varchar(2048) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `created_by` varchar(127) NOT NULL,
  `updated_by` varchar(127) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `deleted_triggers_rule_uuid_indx` (`rule_uuid`),
  KEY `deleted_triggers_oem_indx` (`oem`),
  KEY `deleted_triggers_property_id_indx` (`property_id`),
  KEY `deleted_triggers_oem_state_indx` (`oem`,`state`),
  KEY `deleted_triggers_dsn_property_name_indx` (`dsn`,`property_name`),
  KEY `deleted_triggers_dsn_indx` (`dsn`),
  KEY `deleted_triggers_dsn_indx1` (`dsn`)
) ENGINE=InnoDB AUTO_INCREMENT=458786 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `deleted_users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_uuid` varchar(127) NOT NULL,
  `state` varchar(36) NOT NULL,
  `oem` varchar(127) DEFAULT NULL,
  `ids` varchar(2048) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `created_by` varchar(127) NOT NULL,
  `updated_by` varchar(127) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `deleted_users_oem_indx` (`oem`),
  KEY `deleted_users_user_uuid_indx1` (`user_uuid`)
) ENGINE=InnoDB AUTO_INCREMENT=6413 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `notification_apps` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `notification_id` int(11) NOT NULL,
  `notification_app_id` int(11) NOT NULL,
  `action_uuid` varchar(36) NOT NULL,
  `oem` varchar(127) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `created_by` varchar(127) NOT NULL,
  `updated_by` varchar(127) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_notification_id` (`notification_id`),
  KEY `index_notification_app_id` (`notification_app_id`),
  KEY `index_action_uuid` (`action_uuid`),
  KEY `index_oem` (`oem`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `notifications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `notification_id` int(11) NOT NULL,
  `dsn` varchar(127) NOT NULL,
  `rule_uuid` varchar(36) NOT NULL,
  `oem` varchar(127) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `created_by` varchar(127) NOT NULL,
  `updated_by` varchar(127) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `index_notification_id` (`notification_id`),
  KEY `index_rule_uuid` (`rule_uuid`),
  KEY `index_oem` (`oem`),
  KEY `index_dsn` (`dsn`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `oems` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  `is_trigger_enabled` tinyint(1) DEFAULT NULL,
  `is_notification_enabled` tinyint(1) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `created_by` varchar(127) NOT NULL,
  `updated_by` varchar(127) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `oems_name_indx` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=17330 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `rule_actions` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `rule_id` bigint(20) DEFAULT NULL,
  `action_id` bigint(20) DEFAULT NULL,
  `rule_uuid` varchar(255) DEFAULT NULL,
  `action_uuid` varchar(255) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `rule_actions_rule_id_action_id_indx` (`rule_id`,`action_id`),
  UNIQUE KEY `rule_actions_rule_uuid_action_uuid_indx` (`rule_uuid`,`action_uuid`),
  KEY `rule_actions_rule_uuid_indx` (`rule_uuid`),
  KEY `rule_actions_action_uuid_indx` (`action_uuid`),
  KEY `rule_actions_rule_id_indx` (`rule_id`),
  KEY `rule_actions_action_id_indx` (`action_id`)
) ENGINE=InnoDB AUTO_INCREMENT=44872287 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `rule_parameters` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `rule_id` bigint(20) DEFAULT NULL,
  `rule_uuid` varchar(255) DEFAULT NULL,
  `key` varchar(255) NOT NULL,
  `value` varchar(511) DEFAULT NULL,
  `type` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `rule_params_rule_id_indx` (`rule_id`),
  KEY `rule_params_rule_uuid_indx` (`rule_uuid`)
) ENGINE=InnoDB AUTO_INCREMENT=216116579 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `rule_permissions` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `rule_id` bigint(20) NOT NULL,
  `rule_uuid` varchar(36) NOT NULL,
  `role` varchar(255) NOT NULL,
  `type` varchar(30) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `created_by` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `pk_rule_permission` (`rule_uuid`,`role`,`type`),
  KEY `rule_perm_rule_uuid_indx` (`rule_uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `rule_subjects` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `rule_id` bigint(20) DEFAULT NULL,
  `slot` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `origin` varchar(255) DEFAULT NULL,
  `is_abstract` tinyint(1) DEFAULT NULL,
  `is_template` tinyint(1) DEFAULT NULL,
  `is_enabled` tinyint(1) DEFAULT NULL,
  `is_deleted` tinyint(1) DEFAULT NULL,
  `details` varchar(255) DEFAULT NULL,
  `predicate` varchar(511) DEFAULT NULL,
  `base_type` varchar(31) NOT NULL,
  `oem` varchar(127) DEFAULT NULL,
  `oem_model` varchar(255) DEFAULT NULL,
  `template_version` varchar(255) DEFAULT NULL,
  `dsn` varchar(127) DEFAULT NULL,
  `user_uuid` varchar(255) DEFAULT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `rule_subjects_rule_id_slot_indx` (`rule_id`,`slot`),
  KEY `rule_subjects_indx` (`rule_id`),
  KEY `rule_subjects_name_indx` (`name`),
  KEY `rule_subjects_origin_indx` (`origin`),
  KEY `rule_subjects_details_indx` (`details`),
  KEY `rule_subjects_is_abstract_indx` (`is_abstract`),
  KEY `rule_subjects_oem_indx` (`oem`),
  KEY `rule_subjects_user_uuid_indx` (`user_uuid`)
) ENGINE=InnoDB AUTO_INCREMENT=71647567 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `rules` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `scope` varchar(20) DEFAULT NULL,
  `oem` varchar(127) DEFAULT NULL,
  `user_uuid` varchar(255) DEFAULT NULL,
  `original_expression` varchar(511) NOT NULL,
  `parsed_expression` varchar(511) NOT NULL,
  `is_enabled` tinyint(1) NOT NULL,
  `is_deleted` tinyint(1) DEFAULT NULL,
  `is_abstract` tinyint(1) DEFAULT NULL,
  `is_template` tinyint(1) DEFAULT NULL,
  `is_internal` tinyint(1) DEFAULT NULL,
  `template_uuid` varchar(36) DEFAULT NULL,
  `tags` varchar(511) DEFAULT NULL,
  `priority` int(11) DEFAULT NULL,
  `uuid` varchar(36) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `created_by` varchar(255) DEFAULT NULL,
  `updated_by` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `rule_uuid_indx` (`uuid`),
  KEY `rule_user_uuid_indx` (`user_uuid`),
  KEY `rules_oem_indx` (`oem`),
  KEY `rules_is_deleted_uuid_indx` (`is_deleted`),
  KEY `rules_template_uuid_indx` (`template_uuid`)
) ENGINE=InnoDB AUTO_INCREMENT=39553447 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `trigger_apps` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `trigger_app_key` int(11) DEFAULT NULL,
  `action_uuid` varchar(36) DEFAULT NULL,
  `state` varchar(36) NOT NULL,
  `oem` varchar(127) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `created_by` varchar(127) NOT NULL,
  `updated_by` varchar(127) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `trigger_apps_key_indx` (`trigger_app_key`),
  UNIQUE KEY `trigger_apps_action_uuid_indx` (`action_uuid`),
  KEY `trigger_apps_oem_indx` (`oem`),
  KEY `trigger_apps_oem_state_indx` (`oem`,`state`)
) ENGINE=InnoDB AUTO_INCREMENT=27710583 DEFAULT CHARSET=latin1;

CREATE TABLE IF NOT EXISTS `triggers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `trigger_key` int(11) DEFAULT NULL,
  `property_id` int(11) DEFAULT NULL,
  `dsn` varchar(127) DEFAULT NULL,
  `property_name` varchar(255) DEFAULT NULL,
  `property_nickname` varchar(255) DEFAULT NULL,
  `device_nickname` varchar(255) DEFAULT NULL,
  `rule_uuid` varchar(36) DEFAULT NULL,
  `state` varchar(36) NOT NULL,
  `oem` varchar(127) NOT NULL,
  `created_at` datetime(6) NOT NULL,
  `updated_at` datetime(6) NOT NULL,
  `created_by` varchar(127) NOT NULL,
  `updated_by` varchar(127) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `triggers_key_indx` (`trigger_key`),
  UNIQUE KEY `triggers_rule_uuid_indx` (`rule_uuid`),
  KEY `triggers_oem_indx` (`oem`),
  KEY `triggers_property_id_indx` (`property_id`),
  KEY `triggers_oem_state_indx` (`oem`,`state`),
  KEY `triggers_dsn_property_name_indx` (`dsn`,`property_name`),
  KEY `triggers_dsn_indx` (`dsn`)
) ENGINE=InnoDB AUTO_INCREMENT=23027051 DEFAULT CHARSET=latin1;
