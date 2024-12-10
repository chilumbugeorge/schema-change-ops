 CREATE TABLE `BONK__Deposits` (
  `id` bigint(20) unsigned NOT NULL,
  `ref` bigint(20) NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `flags` int(10) unsigned DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `response` mediumblob DEFAULT NULL,
  `reskey` int(10) unsigned DEFAULT NULL,
  `confirms` smallint(5) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `status` (`status`,`gateway`,`flags`),
  KEY `ref` (`ref`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;


CREATE TABLE `BONK__Withdrawals` (
  `id` bigint(20) unsigned NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `flags` int(10) unsigned DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `request` mediumblob DEFAULT NULL,
  `reqkey` int(10) unsigned DEFAULT NULL,
  `response` mediumblob DEFAULT NULL,
  `reskey` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `status` (`status`,`gateway`,`flags`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;


CREATE TABLE `DYM__Deposits` (
  `id` bigint(20) unsigned NOT NULL,
  `ref` bigint(20) NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `flags` int(10) unsigned DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `response` mediumblob DEFAULT NULL,
  `reskey` int(10) unsigned DEFAULT NULL,
  `confirms` smallint(5) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `status` (`status`,`gateway`,`flags`),
  KEY `ref` (`ref`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;


CREATE TABLE `DYM__Invoices` (
  `ref` bigint(20) unsigned NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `request` mediumblob DEFAULT NULL,
  `reqkey` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`ref`),
  KEY `status` (`status`,`gateway`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;


CREATE TABLE `DYM__Withdrawals` (
  `id` bigint(20) unsigned NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `flags` int(10) unsigned DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `request` mediumblob DEFAULT NULL,
  `reqkey` int(10) unsigned DEFAULT NULL,
  `response` mediumblob DEFAULT NULL,
  `reskey` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `status` (`status`,`gateway`,`flags`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;


CREATE TABLE `ENJ__Invoices` (
  `ref` bigint(20) unsigned NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `request` mediumblob DEFAULT NULL,
  `reqkey` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`ref`),
  KEY `status` (`status`,`gateway`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;


CREATE TABLE `JTO__Deposits` (
  `id` bigint(20) unsigned NOT NULL,
  `ref` bigint(20) NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `flags` int(10) unsigned DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `response` mediumblob DEFAULT NULL,
  `reskey` int(10) unsigned DEFAULT NULL,
  `confirms` smallint(5) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `status` (`status`,`gateway`,`flags`),
  KEY `ref` (`ref`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;


CREATE TABLE `JTO__Withdrawals` (
  `id` bigint(20) unsigned NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `flags` int(10) unsigned DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `request` mediumblob DEFAULT NULL,
  `reqkey` int(10) unsigned DEFAULT NULL,
  `response` mediumblob DEFAULT NULL,
  `reskey` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `status` (`status`,`gateway`,`flags`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;


CREATE TABLE `JUP__Deposits` (
  `id` bigint(20) unsigned NOT NULL,
  `ref` bigint(20) NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `flags` int(10) unsigned DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `response` mediumblob DEFAULT NULL,
  `reskey` int(10) unsigned DEFAULT NULL,
  `confirms` smallint(5) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `status` (`status`,`gateway`,`flags`),
  KEY `ref` (`ref`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;


 CREATE TABLE `JUP__Withdrawals` (
  `id` bigint(20) unsigned NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `flags` int(10) unsigned DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `request` mediumblob DEFAULT NULL,
  `reqkey` int(10) unsigned DEFAULT NULL,
  `response` mediumblob DEFAULT NULL,
  `reskey` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `status` (`status`,`gateway`,`flags`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;


CREATE TABLE `OP__Withdrawals` (
  `id` bigint(20) unsigned NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `flags` int(10) unsigned DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `request` mediumblob DEFAULT NULL,
  `reqkey` int(10) unsigned DEFAULT NULL,
  `response` mediumblob DEFAULT NULL,
  `reskey` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `status` (`status`,`gateway`,`flags`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;


CREATE TABLE `POL__Deposits` (
  `id` bigint(20) unsigned NOT NULL,
  `ref` bigint(20) NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `flags` int(10) unsigned DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `response` mediumblob DEFAULT NULL,
  `reskey` int(10) unsigned DEFAULT NULL,
  `confirms` smallint(5) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `status` (`status`,`gateway`,`flags`),
  KEY `ref` (`ref`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;

CREATE TABLE `POL__Withdrawals` (
  `id` bigint(20) unsigned NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `flags` int(10) unsigned DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `request` mediumblob DEFAULT NULL,
  `reqkey` int(10) unsigned DEFAULT NULL,
  `response` mediumblob DEFAULT NULL,
  `reskey` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `status` (`status`,`gateway`,`flags`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;


CREATE TABLE `PYTH__Deposits` (
  `id` bigint(20) unsigned NOT NULL,
  `ref` bigint(20) NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `flags` int(10) unsigned DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `response` mediumblob DEFAULT NULL,
  `reskey` int(10) unsigned DEFAULT NULL,
  `confirms` smallint(5) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `status` (`status`,`gateway`,`flags`),
  KEY `ref` (`ref`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;


CREATE TABLE `PYTH__Withdrawals` (
  `id` bigint(20) unsigned NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `flags` int(10) unsigned DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `request` mediumblob DEFAULT NULL,
  `reqkey` int(10) unsigned DEFAULT NULL,
  `response` mediumblob DEFAULT NULL,
  `reskey` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `status` (`status`,`gateway`,`flags`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;


CREATE TABLE `TIA__Invoices` (
  `ref` bigint(20) unsigned NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `request` mediumblob DEFAULT NULL,
  `reqkey` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`ref`),
  KEY `status` (`status`,`gateway`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;


CREATE TABLE `WIF__Deposits` (
  `id` bigint(20) unsigned NOT NULL,
  `ref` bigint(20) NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `flags` int(10) unsigned DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `response` mediumblob DEFAULT NULL,
  `reskey` int(10) unsigned DEFAULT NULL,
  `confirms` smallint(5) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `status` (`status`,`gateway`,`flags`),
  KEY `ref` (`ref`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;


 CREATE TABLE `WIF__Withdrawals` (
  `id` bigint(20) unsigned NOT NULL,
  `status` int(11) NOT NULL DEFAULT 1,
  `gateway` int(11) DEFAULT 0,
  `flags` int(10) unsigned DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `request` mediumblob DEFAULT NULL,
  `reqkey` int(10) unsigned DEFAULT NULL,
  `response` mediumblob DEFAULT NULL,
  `reskey` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `status` (`status`,`gateway`,`flags`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
