-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_smv2 ;
use kraken_smv2;
CREATE TABLE IF NOT EXISTS `lots` (
  `id` bigint(20) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `created_quantity` bigint(20) NOT NULL,
  `matched_quantity` bigint(20) NOT NULL DEFAULT 0,
  `decimals` int(5) NOT NULL DEFAULT 0,
  `flags` smallint(5) unsigned NOT NULL,
  `created_time` datetime DEFAULT current_timestamp(),
  `updated_time` datetime DEFAULT '0000-00-00 00:00:00' ON UPDATE current_timestamp(),
  `purpose` int(5) NOT NULL,
  `open_txid` bigint(20) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_lots_flags` (`flags`),
  KEY `idx_lots_purpose` (`purpose`),
  KEY `idx_lots_userid` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;


CREATE TABLE IF NOT EXISTS `user_preferences` (
  `userid` int(10) unsigned NOT NULL,
  `smv2_enabled` smallint(5) unsigned NOT NULL DEFAULT 0,
  `ref_ccy` int(10) unsigned NOT NULL,
  `margin_enabled` smallint(5) unsigned NOT NULL DEFAULT 0,
  `margin_eligible` smallint(5) unsigned NOT NULL DEFAULT 0,
  `margin_withdrawals` smallint(5) unsigned NOT NULL DEFAULT 1,
  `status` smallint(5) unsigned NOT NULL DEFAULT 1,
  `last_modified` bigint(20) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`userid`),
  KEY `last_modified` (`last_modified`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;


