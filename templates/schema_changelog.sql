-- metadata table where all migrations performed are logged for each DB schema

CREATE TABLE IF NOT EXISTS `SCHEMA_CHANGELOG` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `infdba` varchar(32) NOT NULL,
  `executed_by` varchar(32) NOT NULL,
  `status` varchar(16) DEFAULT NULL,
  `command` varchar(128) default '',
  `migration_file` varchar(128) NOT NULL DEFAULT '',
  `executed_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unq_version_script` (`infdba`,`migration_file`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
