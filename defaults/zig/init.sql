CREATE TABLE IF NOT EXISTS `group_datapoints` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `group_id` int(11) DEFAULT NULL,
  `version` int(11) DEFAULT NULL,
  `acked_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `node_dsn` varchar(255) DEFAULT NULL,
  `action` varchar(255) DEFAULT NULL,
  `error_code` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `group_id_version` (`group_id`,`version`)
) ENGINE=InnoDB AUTO_INCREMENT=353635 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `groups` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `group_name` varchar(255) DEFAULT NULL,
  `last_version` int(11) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `group_hex_id` int(11) DEFAULT NULL,
  `gateway_dsn` varchar(255) DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `acked_at` datetime DEFAULT NULL,
  `action` varchar(255) DEFAULT NULL,
  `error_code` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=30791 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `scene_datapoints` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `version` int(11) DEFAULT NULL,
  `scene_id` int(11) DEFAULT NULL,
  `node_dsn` varchar(255) DEFAULT NULL,
  `property_name` varchar(255) DEFAULT NULL,
  `value` varchar(255) DEFAULT NULL,
  `base_type` varchar(255) DEFAULT NULL,
  `action` varchar(255) DEFAULT NULL,
  `acked_at` datetime DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `error_code` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`),
  KEY `scene_id_version` (`scene_id`,`version`)
) ENGINE=InnoDB AUTO_INCREMENT=843483 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `scenes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `scene_name` varchar(255) DEFAULT NULL,
  `gateway_dsn` varchar(255) DEFAULT NULL,
  `last_version` int(11) DEFAULT NULL,
  `scene_hex_id` int(11) DEFAULT NULL,
  `action` varchar(255) DEFAULT NULL,
  `acked_at` datetime DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `error_code` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=20964 DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `schema_migrations` (
  `version` varchar(255) NOT NULL,
  UNIQUE KEY `unique_schema_migrations` (`version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `z_binding_datapoints` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `z_binding_id` int(11) DEFAULT NULL,
  `from_id` varchar(255) DEFAULT NULL,
  `to_id` varchar(255) DEFAULT NULL,
  `is_group` tinyint(1) DEFAULT NULL,
  `acked_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `from_name` varchar(255) DEFAULT NULL,
  `to_name` varchar(255) DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

CREATE TABLE IF NOT EXISTS `z_bindings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `binding_name` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `from_id` varchar(255) DEFAULT NULL,
  `to_id` varchar(255) DEFAULT NULL,
  `is_group` tinyint(1) DEFAULT NULL,
  `from_name` varchar(255) DEFAULT NULL,
  `to_name` varchar(255) DEFAULT NULL,
  `acked_at` datetime DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `gateway_dsn` varchar(255) DEFAULT NULL,
  `action` varchar(255) DEFAULT NULL,
  `error_code` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9146 DEFAULT CHARSET=utf8;
