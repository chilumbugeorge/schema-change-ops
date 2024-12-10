CREATE TABLE IF NOT EXISTS `account_external_ids` (
    `id` int unsigned NOT NULL AUTO_INCREMENT,
    `userid` int unsigned NOT NULL,
    `kind` tinyint unsigned NOT NULL,
    `external_id` varchar(128) NOT NULL,
    `created` timestamp NOT NULL DEFAULT current_timestamp(),
    PRIMARY KEY (`id`),
    UNIQUE KEY (`userid`, `kind`),
    KEY (`kind`, `external_id`)
) ENGINE=InnoDB AUTO_INCREMENT=0 DEFAULT CHARSET=utf8mb4;
