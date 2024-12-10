
CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_balancemgr_test` /*!40100 DEFAULT CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci */;

USE `kraken_balancemgr_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `commits` (
  `txid` bigint(20) unsigned NOT NULL,
  `txidopt` bigint(20) unsigned NOT NULL DEFAULT 0,
  `service` tinyint(3) NOT NULL,
  `subservice` bigint(20) unsigned NOT NULL DEFAULT 0,
  `idx` smallint(5) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `modifiers` text CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL,
  `aclass` tinyint(3) unsigned NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `type` tinyint(3) unsigned NOT NULL,
  `reason` tinyint(3) unsigned NOT NULL,
  `typeinfo` int(10) unsigned NOT NULL,
  `refid` bigint(20) NOT NULL DEFAULT 0,
  `refid2` bigint(20) NOT NULL DEFAULT 0,
  `amount` bigint(20) NOT NULL,
  `fee` bigint(20) NOT NULL,
  `tradevolume` bigint(20) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `committed` timestamp NOT NULL DEFAULT current_timestamp(),
  `wallet_type` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `wallet_id` smallint(5) unsigned NOT NULL DEFAULT 0,
  `entity` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `broker` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `product` tinyint(3) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`txid`,`service`,`subservice`,`idx`),
  KEY `comm` (`committed`,`txid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `commits_bak` (
  `txid` bigint(20) unsigned NOT NULL,
  `txidopt` bigint(20) unsigned NOT NULL DEFAULT 0,
  `service` tinyint(3) NOT NULL,
  `subservice` bigint(20) unsigned NOT NULL DEFAULT 0,
  `idx` tinyint(3) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `modifiers` text CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL,
  `aclass` tinyint(3) unsigned NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `type` tinyint(3) unsigned NOT NULL,
  `reason` tinyint(3) unsigned NOT NULL,
  `typeinfo` int(10) unsigned NOT NULL,
  `refid` bigint(20) NOT NULL DEFAULT 0,
  `refid2` bigint(20) NOT NULL DEFAULT 0,
  `amount` bigint(20) NOT NULL,
  `fee` bigint(20) NOT NULL,
  `tradevolume` bigint(20) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `committed` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`txid`,`service`,`subservice`,`idx`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `intents` (
  `txid` bigint(20) unsigned NOT NULL,
  `txidopt` bigint(20) unsigned NOT NULL DEFAULT 0,
  `service` tinyint(3) NOT NULL,
  `subservice` bigint(20) unsigned NOT NULL DEFAULT 0,
  `idx` smallint(5) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `modifiers` text CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL,
  `aclass` tinyint(3) unsigned NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `type` tinyint(3) unsigned NOT NULL,
  `typeinfo` int(10) unsigned NOT NULL,
  `refid` bigint(20) NOT NULL DEFAULT 0,
  `refid2` bigint(20) NOT NULL DEFAULT 0,
  `amount` bigint(20) NOT NULL,
  `fee` bigint(20) NOT NULL,
  `tradevolume` bigint(20) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `wallet_type` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `wallet_id` smallint(5) unsigned NOT NULL DEFAULT 0,
  `entity` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `broker` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `product` tinyint(3) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`txid`,`service`,`subservice`,`idx`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_fund_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `kraken_fund_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tier_limit_retire` (
  `userid` int(10) unsigned NOT NULL,
  `tier` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `maxtier` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `country` char(2) NOT NULL DEFAULT '',
  `section` char(4) NOT NULL DEFAULT '',
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `withdrawlimit` bigint(20) unsigned NOT NULL DEFAULT 0,
  `withdrawlimit1` bigint(20) unsigned NOT NULL DEFAULT 0,
  `withdrawlimitc` bigint(20) unsigned NOT NULL DEFAULT 0,
  `withdrawlimitc1` bigint(20) unsigned NOT NULL DEFAULT 0,
  `depositlimit` bigint(20) unsigned NOT NULL DEFAULT 0,
  `depositlimit1` bigint(20) unsigned NOT NULL DEFAULT 0,
  `depositlimitc` bigint(20) unsigned NOT NULL DEFAULT 0,
  `depositlimitc1` bigint(20) unsigned NOT NULL DEFAULT 0,
  UNIQUE KEY `userid` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `withdrawals` (
  `userid` int(10) unsigned NOT NULL,
  `flags` int(10) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `type` tinyint(3) unsigned NOT NULL,
  `subtype` smallint(5) unsigned DEFAULT NULL,
  `fsgref` bigint(20) NOT NULL,
  `amount` bigint(20) NOT NULL,
  `fee` bigint(20) NOT NULL,
  `equivamount` bigint(20) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `starttime` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`fsgref`,`asset`,`aclass`),
  KEY `userid` (`userid`),
  KEY `aclass_asset` (`aclass`,`asset`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_quotes_caching_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `kraken_quotes_caching_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ohlc_history` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `interval` smallint(6) unsigned NOT NULL,
  `endtime` bigint(20) unsigned NOT NULL,
  `last_trade_id` bigint(20) unsigned NOT NULL,
  `price_decimals` tinyint(2) unsigned NOT NULL,
  `volume_decimals` tinyint(2) unsigned NOT NULL,
  `stream` varbinary(128) NOT NULL,
  PRIMARY KEY (`aclass`,`asset`,`interval`,`endtime`),
  UNIQUE KEY `id` (`id`),
  KEY `asset` (`aclass`,`asset`),
  KEY `asset_interval` (`aclass`,`asset`,`interval`)
) ENGINE=InnoDB AUTO_INCREMENT=305228 DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_smv2_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `kraken_smv2_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `lots` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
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
) ENGINE=InnoDB AUTO_INCREMENT=1694161291335713517 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_preferences` (
  `userid` int(10) unsigned NOT NULL,
  `smv2_enabled` smallint(5) unsigned NOT NULL DEFAULT 0,
  `ref_ccy` int(10) unsigned NOT NULL,
  `margin_enabled` smallint(5) unsigned NOT NULL DEFAULT 0,
  `margin_eligible` smallint(5) unsigned NOT NULL DEFAULT 0,
  `margin_withdrawals` smallint(5) unsigned NOT NULL DEFAULT 1,
  `status` smallint(5) unsigned NOT NULL DEFAULT 1,
  `last_modified` bigint(20) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_trade_test` /*!40100 DEFAULT CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci */;

USE `kraken_trade_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `SCHEMA_CHANGE_LOGS` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `version` varchar(32) NOT NULL,
  `chg_number` varchar(32) DEFAULT NULL,
  `executed_by` varchar(32) NOT NULL,
  `command` varchar(32) NOT NULL DEFAULT '',
  `script` varchar(255) NOT NULL DEFAULT '',
  `executed_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unq_version_script` (`version`,`script`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `__loan_history_old` (
  `id` bigint(20) unsigned NOT NULL,
  `update_time` bigint(20) unsigned NOT NULL,
  `amount` bigint(20) NOT NULL,
  `quantity` bigint(20) NOT NULL,
  `status` smallint(5) unsigned NOT NULL DEFAULT 1,
  `ledgerid` bigint(20) unsigned NOT NULL DEFAULT 0,
  `type` smallint(5) unsigned NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `__loans_old` (
  `id` bigint(20) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `type` smallint(5) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `source` smallint(5) unsigned NOT NULL,
  `orig_quantity` bigint(20) NOT NULL,
  `quantity` bigint(20) NOT NULL,
  `status` smallint(5) unsigned NOT NULL DEFAULT 1,
  `interest_rate` bigint(20) DEFAULT 0,
  `opening_rate` bigint(20) DEFAULT 0,
  `created_time` datetime DEFAULT current_timestamp(),
  `ledgerid` bigint(20) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `_closed_orders_old` (
  `id` bigint(20) unsigned NOT NULL,
  `dayofweek` tinyint(1) NOT NULL DEFAULT dayofweek(current_timestamp()),
  `refid` bigint(20) unsigned NOT NULL DEFAULT 0,
  `userref` bigint(20) DEFAULT NULL,
  `userid` int(10) unsigned NOT NULL,
  `version` tinyint(4) NOT NULL,
  `status` tinyint(4) NOT NULL DEFAULT 0,
  `reason` int(11) NOT NULL DEFAULT 0,
  `closetime` bigint(20) unsigned NOT NULL,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `starts` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `expires` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `link` bigint(20) unsigned NOT NULL DEFAULT 0,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `type` tinyint(3) unsigned NOT NULL,
  `ordertype` tinyint(4) NOT NULL,
  `leverage` tinyint(4) NOT NULL,
  `orderflags` int(10) unsigned NOT NULL DEFAULT 0,
  `position` bigint(20) NOT NULL DEFAULT 0,
  `volume` bigint(20) NOT NULL DEFAULT 0,
  `volexecuted` bigint(20) NOT NULL DEFAULT 0,
  `price` bigint(20) NOT NULL DEFAULT 0,
  `price2` bigint(20) NOT NULL DEFAULT 0,
  `eordertype` tinyint(4) DEFAULT NULL,
  `eorderflags` int(10) unsigned NOT NULL DEFAULT 0,
  `eprice` bigint(20) NOT NULL DEFAULT 0,
  `eprice2` bigint(20) NOT NULL DEFAULT 0,
  `cost` bigint(20) NOT NULL DEFAULT 0,
  `fee` bigint(20) NOT NULL DEFAULT 0,
  `val` bigint(20) DEFAULT NULL,
  `val2` bigint(20) DEFAULT NULL,
  `price3` bigint(20) NOT NULL DEFAULT 0,
  `extordid` bigint(20) NOT NULL DEFAULT 0,
  `pricedecimals` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `costdecimals` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `userref2` bigint(20) DEFAULT NULL,
  `senderid` bigint(20) DEFAULT NULL,
  `senderid2` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`id`,`dayofweek`),
  UNIQUE KEY `userid` (`userid`,`closetime`,`dayofweek`),
  UNIQUE KEY `userid_2` (`userid`,`id`,`dayofweek`),
  KEY `userref` (`userid`,`userref`),
  KEY `refid` (`refid`),
  KEY `aclass` (`aclass`,`asset`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci
 PARTITION BY HASH (`dayofweek`)
PARTITIONS 7;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `_old_conversions` (
  `aclassfrom` tinyint(4) NOT NULL,
  `assetfrom` smallint(5) unsigned NOT NULL,
  `aclassto` tinyint(4) NOT NULL,
  `assetto` smallint(5) unsigned NOT NULL,
  `debitkraken` bigint(20) NOT NULL,
  `creditkraken` bigint(20) NOT NULL,
  `feeabs` bigint(20) NOT NULL,
  `feeper` bigint(20) NOT NULL,
  `tradeid` bigint(20) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `account` int(10) unsigned NOT NULL,
  `processedto` tinyint(1) NOT NULL DEFAULT 0,
  `processedfrom` tinyint(1) NOT NULL DEFAULT 0,
  `timestamp` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`aclassto`,`assetto`,`tradeid`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `amend_orders` (
  `amendid` bigint(20) NOT NULL,
  `orderid` bigint(20) NOT NULL,
  `orderflags` int(10) unsigned NOT NULL DEFAULT 0,
  `volume` bigint(20) NOT NULL DEFAULT 0,
  `volremain` bigint(20) NOT NULL DEFAULT 0,
  `limitprice` bigint(20) NOT NULL DEFAULT 0,
  `triggerprice` bigint(20) NOT NULL DEFAULT 0,
  `displayvolume` bigint(20) DEFAULT NULL,
  `displayvolremain` bigint(20) DEFAULT NULL,
  `pricedecimals` tinyint(4) NOT NULL DEFAULT 0,
  `amendflags` int(10) unsigned NOT NULL DEFAULT 0,
  `reason` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`amendid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `balance` (
  `userid` int(10) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `balancehigh` bigint(20) NOT NULL,
  `balancelow` bigint(20) NOT NULL,
  `wallet_type` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `wallet_id` smallint(5) unsigned NOT NULL DEFAULT 0,
  `entity` tinyint(3) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`userid`,`aclass`,`asset`,`wallet_type`,`wallet_id`,`entity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cancel_user_orders_at_startup` (
  `userid` int(10) unsigned NOT NULL,
  PRIMARY KEY (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `closed_block_trades` (
  `transaction_id` bigint(20) NOT NULL,
  `block_trade_id` char(255) NOT NULL,
  `outcome` enum('filled','rejected') NOT NULL,
  `reason` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`block_trade_id`,`transaction_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `closed_orders` (
  `id` bigint(20) unsigned NOT NULL,
  `dayofweek` tinyint(1) NOT NULL DEFAULT dayofweek(current_timestamp()),
  `refid` bigint(20) unsigned NOT NULL DEFAULT 0,
  `userref` bigint(20) DEFAULT NULL,
  `userid` int(10) unsigned NOT NULL,
  `version` tinyint(4) NOT NULL,
  `status` tinyint(4) NOT NULL DEFAULT 0,
  `reason` int(11) NOT NULL DEFAULT 0,
  `closetime` bigint(20) unsigned NOT NULL,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `starts` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `expires` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `link` bigint(20) unsigned NOT NULL DEFAULT 0,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `type` tinyint(3) unsigned NOT NULL,
  `ordertype` tinyint(4) NOT NULL,
  `leverage` tinyint(4) NOT NULL,
  `orderflags` bigint(20) unsigned NOT NULL DEFAULT 0,
  `position` bigint(20) NOT NULL DEFAULT 0,
  `volume` bigint(20) NOT NULL DEFAULT 0,
  `volexecuted` bigint(20) NOT NULL DEFAULT 0,
  `price` bigint(20) NOT NULL DEFAULT 0,
  `price2` bigint(20) NOT NULL DEFAULT 0,
  `eordertype` tinyint(4) DEFAULT NULL,
  `eorderflags` bigint(20) unsigned NOT NULL DEFAULT 0,
  `eprice` bigint(20) NOT NULL DEFAULT 0,
  `eprice2` bigint(20) NOT NULL DEFAULT 0,
  `cost` bigint(20) NOT NULL DEFAULT 0,
  `fee` bigint(20) NOT NULL DEFAULT 0,
  `val` bigint(20) DEFAULT NULL,
  `val2` bigint(20) DEFAULT NULL,
  `price3` bigint(20) NOT NULL DEFAULT 0,
  `extordid` bigint(20) NOT NULL DEFAULT 0,
  `pricedecimals` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `costdecimals` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `userref2` bigint(20) DEFAULT NULL,
  `senderid` bigint(20) DEFAULT NULL,
  `senderid2` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`id`,`dayofweek`),
  UNIQUE KEY `userid` (`userid`,`closetime`,`dayofweek`),
  UNIQUE KEY `userid_2` (`userid`,`id`,`dayofweek`),
  KEY `userref` (`userid`,`userref`),
  KEY `refid` (`refid`),
  KEY `aclass` (`aclass`,`asset`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci
 PARTITION BY HASH (`dayofweek`)
PARTITIONS 7;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `closed_orders_original` (
  `id` bigint(20) NOT NULL,
  `refid` bigint(20) NOT NULL DEFAULT 0,
  `userref` int(11) DEFAULT NULL,
  `userid` int(10) unsigned NOT NULL,
  `version` tinyint(4) NOT NULL,
  `status` tinyint(4) NOT NULL DEFAULT 0,
  `reason` int(11) NOT NULL DEFAULT 0,
  `closetime` bigint(20) NOT NULL,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `starts` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `expires` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `link` bigint(20) unsigned NOT NULL DEFAULT 0,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `type` tinyint(3) unsigned NOT NULL,
  `ordertype` tinyint(4) NOT NULL,
  `leverage` tinyint(4) NOT NULL,
  `orderflags` int(10) unsigned NOT NULL DEFAULT 0,
  `position` bigint(20) NOT NULL DEFAULT 0,
  `volume` bigint(20) NOT NULL DEFAULT 0,
  `volexecuted` bigint(20) NOT NULL DEFAULT 0,
  `price` bigint(20) NOT NULL DEFAULT 0,
  `price2` bigint(20) NOT NULL DEFAULT 0,
  `eordertype` tinyint(4) DEFAULT NULL,
  `eorderflags` int(10) unsigned NOT NULL DEFAULT 0,
  `eprice` bigint(20) NOT NULL DEFAULT 0,
  `eprice2` bigint(20) NOT NULL DEFAULT 0,
  `cost` bigint(20) NOT NULL DEFAULT 0,
  `fee` bigint(20) NOT NULL DEFAULT 0,
  `val` bigint(20) DEFAULT NULL,
  `val2` bigint(20) DEFAULT NULL,
  `price3` bigint(20) NOT NULL DEFAULT 0,
  `eprice3` bigint(20) NOT NULL DEFAULT 0,
  `pricedecimals` tinyint(4) NOT NULL DEFAULT 0,
  `costdecimals` tinyint(4) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `userid` (`userid`,`closetime`),
  UNIQUE KEY `userid_2` (`userid`,`id`),
  KEY `userref` (`userid`,`userref`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `conversion_state` (
  `id` bigint(20) unsigned NOT NULL,
  `debit_ledger_id` bigint(20) unsigned DEFAULT NULL,
  `credit_ledger_id` bigint(20) unsigned DEFAULT NULL,
  `krd_req_id` bigint(20) unsigned DEFAULT NULL,
  `krd_req_from_ledger_id` bigint(20) unsigned DEFAULT NULL,
  `krd_req_to_ledger_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `conversions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `aclassfrom` tinyint(4) NOT NULL,
  `assetfrom` smallint(5) unsigned NOT NULL,
  `aclassto` tinyint(4) NOT NULL,
  `assetto` smallint(5) unsigned NOT NULL,
  `debitkraken` bigint(20) NOT NULL,
  `creditkraken` bigint(20) NOT NULL,
  `feeabs` bigint(20) NOT NULL,
  `feeper` bigint(20) NOT NULL,
  `tradeid` bigint(20) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=64 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `credit_line` (
  `userid` int(10) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `credit` bigint(20) unsigned NOT NULL,
  `credit_used` bigint(20) unsigned NOT NULL,
  `max_used` bigint(20) unsigned NOT NULL,
  `max_used_time` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `equiv_used` bigint(20) unsigned NOT NULL,
  `mp_use` tinyint(3) unsigned NOT NULL,
  `mp_rollover` tinyint(3) unsigned NOT NULL,
  `mp_withhold` tinyint(3) unsigned NOT NULL,
  `mp_use1` bigint(20) NOT NULL,
  `mp_use2` bigint(20) NOT NULL,
  `mp_use3` bigint(20) NOT NULL,
  `mp_rollover1` bigint(20) NOT NULL,
  `mp_rollover2` bigint(20) NOT NULL,
  `mp_withhold1` bigint(20) NOT NULL,
  `mp_withhold2` bigint(20) NOT NULL,
  `nextrollover` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `rolloverperiod` smallint(5) unsigned NOT NULL,
  `rolloverrate` int(10) unsigned NOT NULL,
  UNIQUE KEY `userid` (`userid`,`aclass`,`asset`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `credit_rollover` (
  `userid` int(10) unsigned NOT NULL,
  `usersubid` smallint(5) unsigned NOT NULL DEFAULT 0,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `credit` bigint(20) unsigned NOT NULL,
  `credit_used` bigint(20) unsigned NOT NULL,
  `max_used` bigint(20) unsigned NOT NULL,
  `max_used_time` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `equiv_used` bigint(20) unsigned NOT NULL,
  `mp_use` tinyint(3) unsigned NOT NULL,
  `mp_rollover` tinyint(3) unsigned NOT NULL,
  `mp_withhold` tinyint(3) unsigned NOT NULL,
  `mp_use1` bigint(20) NOT NULL,
  `mp_use2` bigint(20) NOT NULL,
  `mp_use3` bigint(20) NOT NULL,
  `mp_rollover1` bigint(20) NOT NULL,
  `mp_rollover2` bigint(20) NOT NULL,
  `mp_withhold1` bigint(20) NOT NULL,
  `mp_withhold2` bigint(20) NOT NULL,
  `rollovertime` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `rolloverperiod` smallint(5) unsigned NOT NULL,
  `rolloverrate` int(10) unsigned NOT NULL,
  `rolloverexectime` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `rolloverclosetime` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `rollovercost` bigint(20) NOT NULL,
  UNIQUE KEY `userid` (`userid`,`aclass`,`asset`,`rollovertime`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `exbalance` (
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `tfeehigh` bigint(20) NOT NULL,
  `tfeelow` bigint(20) NOT NULL,
  `feehigh` bigint(20) NOT NULL,
  `feelow` bigint(20) NOT NULL,
  `discounthigh` bigint(20) NOT NULL,
  `discountlow` bigint(20) NOT NULL,
  `marginhigh` bigint(20) NOT NULL,
  `marginlow` bigint(20) NOT NULL,
  `borrowhigh` bigint(20) NOT NULL,
  `borrowlow` bigint(20) NOT NULL,
  `fundhigh` bigint(20) NOT NULL,
  `fundlow` bigint(20) NOT NULL,
  `converthigh` bigint(20) NOT NULL,
  `convertlow` bigint(20) NOT NULL,
  `insighigh` bigint(20) NOT NULL,
  `insiglow` bigint(20) NOT NULL,
  UNIQUE KEY `aclass` (`aclass`,`asset`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `exportdata` (
  `userid` int(10) unsigned NOT NULL,
  `id` varchar(4) NOT NULL DEFAULT '0',
  `descr` varchar(64) NOT NULL,
  `format` tinyint(3) unsigned NOT NULL,
  `report` tinyint(3) unsigned NOT NULL,
  `subtype` tinyint(3) unsigned NOT NULL,
  `status` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `error` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `expires` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `start` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `completed` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `datastart` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `dataend` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `permissions` int(10) unsigned NOT NULL DEFAULT 0,
  `flags` int(10) unsigned NOT NULL,
  `fields` bigint(20) unsigned NOT NULL,
  `options` varchar(2048) DEFAULT NULL,
  `datakey` binary(16) NOT NULL,
  `scheduleid` bigint(20) DEFAULT NULL,
  `info` varchar(1023) DEFAULT NULL,
  `backoff_count` tinyint(3) DEFAULT 0,
  `queueid` tinyint(3) DEFAULT 0,
  UNIQUE KEY `userid_2` (`userid`,`id`),
  KEY `userid` (`userid`,`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `exportdata_beta` (
  `userid` int(10) unsigned NOT NULL,
  `id` varchar(4) NOT NULL DEFAULT '0',
  `descr` varchar(64) NOT NULL,
  `format` tinyint(3) unsigned NOT NULL,
  `report` tinyint(3) unsigned NOT NULL,
  `subtype` tinyint(3) unsigned NOT NULL,
  `status` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `error` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `expires` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `start` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `completed` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `datastart` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `dataend` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `permissions` int(10) unsigned NOT NULL DEFAULT 0,
  `flags` int(10) unsigned NOT NULL,
  `fields` bigint(20) unsigned NOT NULL,
  `options` varchar(128) NOT NULL DEFAULT '',
  `datakey` binary(16) NOT NULL,
  `scheduleid` bigint(20) DEFAULT NULL,
  `info` varchar(1023) DEFAULT NULL,
  UNIQUE KEY `userid_2` (`userid`,`id`),
  KEY `userid` (`userid`,`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `lease` (
  `id` bigint(20) unsigned NOT NULL,
  `service_id` varchar(255) DEFAULT NULL,
  `service_name` varchar(255) DEFAULT NULL,
  `service_address` varchar(255) DEFAULT NULL,
  `service_create_index` bigint(20) unsigned DEFAULT NULL,
  `service_modify_index` bigint(20) unsigned DEFAULT NULL,
  `updated_at` timestamp(6) NOT NULL DEFAULT current_timestamp(6) ON UPDATE current_timestamp(6),
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`),
  UNIQUE KEY `service_id` (`service_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `lease_tmp` (
  `id` bigint(20) unsigned NOT NULL,
  `service_type` varchar(255) NOT NULL,
  `service_id` varchar(255) NOT NULL,
  `service_name` varchar(255) NOT NULL,
  `service_address` varchar(255) NOT NULL,
  `service_create_index` bigint(20) unsigned NOT NULL,
  `service_modify_index` bigint(20) unsigned NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`),
  UNIQUE KEY `service_id` (`service_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ledger` (
  `id` bigint(20) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `type` tinyint(4) NOT NULL,
  `typeinfo` int(10) unsigned NOT NULL,
  `refid` bigint(20) NOT NULL,
  `refid2` bigint(20) DEFAULT NULL,
  `amount` bigint(20) NOT NULL,
  `fee` bigint(20) NOT NULL,
  `tradevolume` bigint(20) NOT NULL,
  `balancehigh` bigint(20) NOT NULL,
  `balancelow` bigint(20) NOT NULL,
  `wallet_type` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `wallet_id` smallint(5) unsigned NOT NULL DEFAULT 0,
  `entity` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `broker` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `product` tinyint(3) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `userid` (`userid`,`aclass`,`asset`),
  KEY `refid` (`refid`),
  KEY `type` (`userid`,`type`),
  KEY `idx_userid` (`userid`),
  KEY `idx_refid2` (`refid2`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ALLOW_INVALID_DATES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `kraken_trade_ledger_v2_ins` AFTER INSERT ON `kraken_trade_test`.`ledger` FOR EACH ROW REPLACE INTO `kraken_trade_test`.`ledger_v2` (`id`, `monthofyear`, `userid`, `flags`, `aclass`, `asset`, `type`, `typeinfo`, `refid`, `refid2`, `amount`, `fee`, `tradevolume`, `balancehigh`, `balancelow`,`wallet_type`,`wallet_id`, `entity`,`broker`,`product`) VALUES (NEW.`id`, month(NOW()), NEW.`userid`, NEW.`flags`, NEW.`aclass`, NEW.`asset`, NEW.`type`, NEW.`typeinfo`, NEW.`refid`, NEW.`refid2`, NEW.`amount`, NEW.`fee`, NEW.`tradevolume`, NEW.`balancehigh`, NEW.`balancelow`, NEW.`wallet_type`, NEW.`wallet_id`, NEW.`entity`, NEW.`broker`, NEW.`product`) */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = latin1 */ ;
/*!50003 SET character_set_results = latin1 */ ;
/*!50003 SET collation_connection  = latin1_swedish_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ALLOW_INVALID_DATES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `kraken_trade_ledger_v2_upd` AFTER UPDATE ON `kraken_trade_test`.`ledger` FOR EACH ROW BEGIN DELETE IGNORE FROM `kraken_trade_test`.`ledger_v2` WHERE !(OLD.`id` <=> NEW.`id`) AND `kraken_trade_test`.`ledger_v2`.`id` <=> OLD.`id`; REPLACE INTO `kraken_trade_test`.`ledger_v2` (`id`, `monthofyear`, `userid`, `flags`, `aclass`, `asset`, `type`, `typeinfo`, `refid`, `refid2`, `amount`, `fee`, `tradevolume`, `balancehigh`, `balancelow`,`wallet_type`,`wallet_id`,`entity`,`broker`,`product`) VALUES (NEW.`id`, month(NOW()), NEW.`userid`, NEW.`flags`, NEW.`aclass`, NEW.`asset`, NEW.`type`, NEW.`typeinfo`, NEW.`refid`, NEW.`refid2`, NEW.`amount`, NEW.`fee`, NEW.`tradevolume`, NEW.`balancehigh`, NEW.`balancelow`, NEW.`wallet_type`, NEW.`wallet_id`, NEW.`entity`, NEW.`broker`, NEW.`product`); END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ledger_history` (
  `id` bigint(20) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `type` tinyint(4) NOT NULL,
  `typeinfo` int(10) unsigned NOT NULL,
  `refid` bigint(20) NOT NULL,
  `refid2` bigint(20) DEFAULT NULL,
  `amount` bigint(20) NOT NULL,
  `fee` bigint(20) NOT NULL,
  `tradevolume` bigint(20) NOT NULL,
  `balancehigh` bigint(20) NOT NULL,
  `balancelow` bigint(20) NOT NULL,
  `wallet_type` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `wallet_id` smallint(5) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `userid` (`userid`,`aclass`,`asset`),
  KEY `refid` (`refid`),
  KEY `type` (`userid`,`type`),
  KEY `idx_refid2` (`refid2`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ledger_note` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `data` mediumblob NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=192 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ledger_v2` (
  `id` bigint(20) NOT NULL,
  `monthofyear` tinyint(2) NOT NULL DEFAULT month(current_timestamp()),
  `userid` int(10) unsigned NOT NULL,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `type` tinyint(4) NOT NULL,
  `typeinfo` int(10) unsigned NOT NULL,
  `refid` bigint(20) NOT NULL,
  `refid2` bigint(20) DEFAULT NULL,
  `amount` bigint(20) NOT NULL,
  `fee` bigint(20) NOT NULL,
  `tradevolume` bigint(20) NOT NULL,
  `balancehigh` bigint(20) NOT NULL,
  `balancelow` bigint(20) NOT NULL,
  `wallet_type` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `wallet_id` smallint(5) unsigned NOT NULL DEFAULT 0,
  `entity` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `broker` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `product` tinyint(3) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`,`monthofyear`),
  KEY `userid` (`userid`,`aclass`,`asset`),
  KEY `refid` (`refid`),
  KEY `type` (`userid`,`type`),
  KEY `idx_userid` (`userid`),
  KEY `idx_refid2` (`refid2`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci
 PARTITION BY HASH (`monthofyear`)
PARTITIONS 12;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `limits_order_limits_override` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `userid` int(10) unsigned NOT NULL,
  `assetid` int(10) unsigned NOT NULL,
  `max_open_orders` int(10) unsigned NOT NULL,
  `updated` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `limits_order_limits_override_uk` (`userid`,`assetid`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `limits_penalty_limits` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `penalty_type` int(10) unsigned NOT NULL,
  `duration` int(10) unsigned NOT NULL,
  `penalty` int(10) unsigned NOT NULL,
  `updated` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `limits_penalty_limits_uk` (`penalty_type`,`duration`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `limits_rate_limits` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `tier` int(10) unsigned NOT NULL,
  `subtier` int(10) unsigned NOT NULL,
  `rate` int(10) unsigned NOT NULL,
  `decay` int(10) unsigned NOT NULL,
  `max` int(10) unsigned NOT NULL,
  `max_open_orders` int(10) unsigned NOT NULL,
  `max_scheduled_orders` int(10) unsigned NOT NULL,
  `updated` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `max_iceberg_orders` int(10) unsigned NOT NULL DEFAULT 100,
  PRIMARY KEY (`id`),
  UNIQUE KEY `limits_rate_limits_uk` (`tier`,`subtier`)
) ENGINE=InnoDB AUTO_INCREMENT=126 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `limits_rate_limits_override` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `userid` int(10) unsigned NOT NULL,
  `tier` int(10) unsigned NOT NULL,
  `subtier` int(10) unsigned NOT NULL,
  `updated` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `limits_rate_limits_override_uk` (`userid`),
  KEY `limits_rate_limits_override_fk` (`tier`,`subtier`),
  CONSTRAINT `limits_rate_limits_override_fk` FOREIGN KEY (`tier`, `subtier`) REFERENCES `limits_rate_limits` (`tier`, `subtier`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `loan_history` (
  `id` bigint(20) unsigned NOT NULL,
  `update_time` bigint(20) unsigned NOT NULL,
  `amount` bigint(20) NOT NULL,
  `quantity` bigint(20) NOT NULL,
  `status` smallint(5) unsigned NOT NULL DEFAULT 1,
  `ledgerid` bigint(20) unsigned NOT NULL DEFAULT 0,
  `type` smallint(5) unsigned NOT NULL,
  `interest_rate` bigint(20) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `loans` (
  `id` bigint(20) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `type` smallint(5) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `source` smallint(5) unsigned NOT NULL,
  `orig_quantity` bigint(20) NOT NULL,
  `quantity` bigint(20) NOT NULL,
  `status` smallint(5) unsigned NOT NULL DEFAULT 1,
  `interest_rate` bigint(20) DEFAULT 0,
  `opening_rate` bigint(20) DEFAULT 0,
  `created_time` datetime DEFAULT current_timestamp(),
  `ledgerid` bigint(20) unsigned NOT NULL DEFAULT 0,
  `orig_interest_rate` bigint(20) DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `nftbalance` (
  `userid` int(10) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `nftid` bigint(20) NOT NULL,
  `balance` bigint(20) NOT NULL,
  UNIQUE KEY `userid` (`userid`,`aclass`,`asset`,`nftid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `open_block_trades` (
  `block_trade_id` char(255) NOT NULL,
  `transaction_id` bigint(20) NOT NULL,
  `state` enum('initial','lock_funds','futures_committed','spot_committed','aborted') NOT NULL,
  PRIMARY KEY (`block_trade_id`,`transaction_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `open_orders` (
  `id` bigint(20) NOT NULL,
  `lastupdate` bigint(20) NOT NULL DEFAULT 0,
  `refid` bigint(20) NOT NULL DEFAULT 0,
  `userref` bigint(20) DEFAULT NULL,
  `userid` int(10) unsigned NOT NULL,
  `version` tinyint(4) NOT NULL,
  `status` tinyint(4) NOT NULL DEFAULT 0,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `starts` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `expires` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `link` bigint(20) unsigned NOT NULL DEFAULT 0,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `type` tinyint(3) unsigned NOT NULL,
  `ordertype` tinyint(4) NOT NULL,
  `leverage` tinyint(4) NOT NULL,
  `orderflags` bigint(20) unsigned NOT NULL DEFAULT 0,
  `position` bigint(20) NOT NULL DEFAULT 0,
  `volume` bigint(20) NOT NULL DEFAULT 0,
  `volexecuted` bigint(20) NOT NULL DEFAULT 0,
  `price` bigint(20) NOT NULL DEFAULT 0,
  `price2` bigint(20) NOT NULL DEFAULT 0,
  `eordertype` tinyint(4) DEFAULT NULL,
  `eorderflags` bigint(20) unsigned NOT NULL DEFAULT 0,
  `eprice` bigint(20) NOT NULL DEFAULT 0,
  `eprice2` bigint(20) NOT NULL DEFAULT 0,
  `cost` bigint(20) NOT NULL DEFAULT 0,
  `fee` bigint(20) NOT NULL DEFAULT 0,
  `val` bigint(20) DEFAULT NULL,
  `val2` bigint(20) DEFAULT NULL,
  `price3` bigint(20) NOT NULL DEFAULT 0,
  `extordid` bigint(20) NOT NULL DEFAULT 0,
  `pricedecimals` tinyint(4) NOT NULL DEFAULT 0,
  `costdecimals` tinyint(4) NOT NULL DEFAULT 0,
  `userref2` bigint(20) DEFAULT NULL,
  `senderid` bigint(20) DEFAULT NULL,
  `senderid2` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `userid` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `open_positions` (
  `tradeid` bigint(20) NOT NULL,
  `orderid` bigint(20) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `usersubid` smallint(5) unsigned NOT NULL DEFAULT 0,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `flags` smallint(5) unsigned NOT NULL,
  `volume` bigint(20) NOT NULL,
  `amtclosed` bigint(20) NOT NULL DEFAULT 0,
  `leverage` tinyint(4) NOT NULL DEFAULT 0,
  `cost` bigint(20) NOT NULL,
  `fee` bigint(20) NOT NULL,
  `terms` int(10) unsigned NOT NULL DEFAULT 0,
  `nextrollover` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `rolloverperiod` smallint(5) unsigned NOT NULL,
  `rolloverrate` int(10) unsigned NOT NULL,
  `costdecimals` tinyint(4) NOT NULL DEFAULT 0,
  PRIMARY KEY (`tradeid`),
  KEY `userid` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `order_reason` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `reason` varchar(64) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `reason` (`reason`)
) ENGINE=InnoDB AUTO_INCREMENT=945 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `rollover_history` (
  `tradeid` bigint(20) NOT NULL,
  `orderid` bigint(20) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `usersubid` smallint(5) unsigned NOT NULL DEFAULT 0,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `flags` smallint(5) unsigned NOT NULL,
  `volume` bigint(20) NOT NULL,
  `amtclosed` bigint(20) NOT NULL DEFAULT 0,
  `leverage` tinyint(4) NOT NULL DEFAULT 0,
  `cost` bigint(20) NOT NULL,
  `fee` bigint(20) NOT NULL,
  `terms` int(10) unsigned NOT NULL DEFAULT 0,
  `rollovertime` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `rolloverperiod` smallint(5) unsigned NOT NULL,
  `rolloverrate` int(10) unsigned NOT NULL,
  `rolloverexectime` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `rolloverclosetime` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `rollovercost` bigint(20) NOT NULL,
  `costdecimals` tinyint(4) NOT NULL DEFAULT 0,
  UNIQUE KEY `tradeid` (`tradeid`,`rollovertime`),
  KEY `userid` (`userid`),
  KEY `idx_rolloverclosetime` (`rolloverclosetime`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `seqno` (
  `topic` int(10) unsigned NOT NULL,
  `seqno` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`topic`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `total_net_asset_purchases` (
  `userid` int(10) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `type` tinyint(3) unsigned NOT NULL,
  `value` bigint(20) NOT NULL DEFAULT 0,
  `value_decimals` tinyint(4) NOT NULL DEFAULT 0,
  `created_time` datetime DEFAULT current_timestamp(),
  `updated_time` datetime DEFAULT '0000-00-00 00:00:00' ON UPDATE current_timestamp(),
  UNIQUE KEY `userid` (`userid`,`aclass`,`asset`,`type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `trades_statistics_30_days` (
  `userid` int(10) unsigned NOT NULL,
  `lastadjust` bigint(20) NOT NULL,
  `tradevolume` bigint(20) DEFAULT 0,
  `tradevolumemaker` bigint(20) DEFAULT 0,
  `tradevolumefiatstable` bigint(20) DEFAULT 0,
  `tradevolumefiatstablemaker` bigint(20) DEFAULT 0,
  `tradecount` int(10) unsigned DEFAULT 0,
  `tradecountmaker` int(10) unsigned DEFAULT 0,
  `tradecountfiatstable` int(10) unsigned DEFAULT 0,
  `tradecountfiatstablemaker` int(10) unsigned DEFAULT 0,
  `fees` bigint(20) DEFAULT 0,
  `feesfiatstable` bigint(20) DEFAULT 0,
  `tradevolumews` bigint(20) DEFAULT 0,
  `tradevolumerest` bigint(20) DEFAULT 0,
  `tradevolumeui` bigint(20) DEFAULT 0,
  `tradevolumefix` bigint(20) DEFAULT 0,
  PRIMARY KEY (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tradevolume` (
  `userid` int(10) unsigned NOT NULL,
  `usersubid` smallint(5) unsigned NOT NULL DEFAULT 0,
  `lastadjust` bigint(20) NOT NULL DEFAULT 0,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `volume` bigint(20) unsigned NOT NULL,
  `addvolume` bigint(20) unsigned NOT NULL DEFAULT 0,
  `feeadjust` smallint(6) NOT NULL DEFAULT 0,
  `feeadjust2` smallint(6) NOT NULL DEFAULT 0,
  `minfee` smallint(6) NOT NULL DEFAULT 0,
  `minfee2` smallint(6) NOT NULL DEFAULT 0,
  UNIQUE KEY `userid` (`userid`,`aclass`,`asset`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `mysql` /*!40100 DEFAULT CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci */;

USE `mysql`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE IF NOT EXISTS `general_log` (
  `event_time` timestamp(6) NOT NULL DEFAULT current_timestamp(6) ON UPDATE current_timestamp(6),
  `user_host` mediumtext NOT NULL,
  `thread_id` bigint(21) unsigned NOT NULL,
  `server_id` int(10) unsigned NOT NULL,
  `command_type` varchar(64) NOT NULL,
  `argument` mediumtext NOT NULL
) ENGINE=CSV DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci COMMENT='General log';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE IF NOT EXISTS `slow_log` (
  `start_time` timestamp(6) NOT NULL DEFAULT current_timestamp(6) ON UPDATE current_timestamp(6),
  `user_host` mediumtext NOT NULL,
  `query_time` time(6) NOT NULL,
  `lock_time` time(6) NOT NULL,
  `rows_sent` int(11) NOT NULL,
  `rows_examined` int(11) NOT NULL,
  `db` varchar(512) NOT NULL,
  `last_insert_id` int(11) NOT NULL,
  `insert_id` int(11) NOT NULL,
  `server_id` int(10) unsigned NOT NULL,
  `sql_text` mediumtext NOT NULL,
  `thread_id` bigint(21) unsigned NOT NULL,
  `rows_affected` int(11) NOT NULL
) ENGINE=CSV DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci COMMENT='Slow log';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `column_stats` (
  `db_name` varchar(64) NOT NULL,
  `table_name` varchar(64) NOT NULL,
  `column_name` varchar(64) NOT NULL,
  `min_value` varbinary(255) DEFAULT NULL,
  `max_value` varbinary(255) DEFAULT NULL,
  `nulls_ratio` decimal(12,4) DEFAULT NULL,
  `avg_length` decimal(12,4) DEFAULT NULL,
  `avg_frequency` decimal(12,4) DEFAULT NULL,
  `hist_size` tinyint(3) unsigned DEFAULT NULL,
  `hist_type` enum('SINGLE_PREC_HB','DOUBLE_PREC_HB') DEFAULT NULL,
  `histogram` varbinary(255) DEFAULT NULL,
  PRIMARY KEY (`db_name`,`table_name`,`column_name`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_bin PAGE_CHECKSUM=1 TRANSACTIONAL=0 COMMENT='Statistics on Columns';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `columns_priv` (
  `Host` char(255) NOT NULL DEFAULT '',
  `Db` char(64) NOT NULL DEFAULT '',
  `User` char(128) NOT NULL DEFAULT '',
  `Table_name` char(64) NOT NULL DEFAULT '',
  `Column_name` char(64) NOT NULL DEFAULT '',
  `Timestamp` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `Column_priv` set('Select','Insert','Update','References') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT '',
  PRIMARY KEY (`Host`,`Db`,`User`,`Table_name`,`Column_name`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_bin PAGE_CHECKSUM=1 TRANSACTIONAL=1 COMMENT='Column privileges';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `db` (
  `Host` char(255) NOT NULL DEFAULT '',
  `Db` char(64) NOT NULL DEFAULT '',
  `User` char(128) NOT NULL DEFAULT '',
  `Select_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Insert_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Update_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Delete_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Create_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Drop_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Grant_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `References_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Index_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Alter_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Create_tmp_table_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Lock_tables_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Create_view_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Show_view_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Create_routine_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Alter_routine_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Execute_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Event_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Trigger_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  `Delete_history_priv` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  PRIMARY KEY (`Host`,`Db`,`User`),
  KEY `User` (`User`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_bin PAGE_CHECKSUM=1 TRANSACTIONAL=1 COMMENT='Database privileges';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `event` (
  `db` char(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_bin NOT NULL DEFAULT '',
  `name` char(64) NOT NULL DEFAULT '',
  `body` longblob NOT NULL,
  `definer` varchar(384) CHARACTER SET utf8mb3 COLLATE utf8mb3_bin NOT NULL DEFAULT '',
  `execute_at` datetime DEFAULT NULL,
  `interval_value` int(11) DEFAULT NULL,
  `interval_field` enum('YEAR','QUARTER','MONTH','DAY','HOUR','MINUTE','WEEK','SECOND','MICROSECOND','YEAR_MONTH','DAY_HOUR','DAY_MINUTE','DAY_SECOND','HOUR_MINUTE','HOUR_SECOND','MINUTE_SECOND','DAY_MICROSECOND','HOUR_MICROSECOND','MINUTE_MICROSECOND','SECOND_MICROSECOND') DEFAULT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `modified` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `last_executed` datetime DEFAULT NULL,
  `starts` datetime DEFAULT NULL,
  `ends` datetime DEFAULT NULL,
  `status` enum('ENABLED','DISABLED','SLAVESIDE_DISABLED') NOT NULL DEFAULT 'ENABLED',
  `on_completion` enum('DROP','PRESERVE') NOT NULL DEFAULT 'DROP',
  `sql_mode` set('REAL_AS_FLOAT','PIPES_AS_CONCAT','ANSI_QUOTES','IGNORE_SPACE','IGNORE_BAD_TABLE_OPTIONS','ONLY_FULL_GROUP_BY','NO_UNSIGNED_SUBTRACTION','NO_DIR_IN_CREATE','POSTGRESQL','ORACLE','MSSQL','DB2','MAXDB','NO_KEY_OPTIONS','NO_TABLE_OPTIONS','NO_FIELD_OPTIONS','MYSQL323','MYSQL40','ANSI','NO_AUTO_VALUE_ON_ZERO','NO_BACKSLASH_ESCAPES','STRICT_TRANS_TABLES','STRICT_ALL_TABLES','NO_ZERO_IN_DATE','NO_ZERO_DATE','INVALID_DATES','ERROR_FOR_DIVISION_BY_ZERO','TRADITIONAL','NO_AUTO_CREATE_USER','HIGH_NOT_PRECEDENCE','NO_ENGINE_SUBSTITUTION','PAD_CHAR_TO_FULL_LENGTH','EMPTY_STRING_IS_NULL','SIMULTANEOUS_ASSIGNMENT','TIME_ROUND_FRACTIONAL') NOT NULL DEFAULT '',
  `comment` char(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_bin NOT NULL DEFAULT '',
  `originator` int(10) unsigned NOT NULL,
  `time_zone` char(64) CHARACTER SET latin1 COLLATE latin1_swedish_ci NOT NULL DEFAULT 'SYSTEM',
  `character_set_client` char(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_bin DEFAULT NULL,
  `collation_connection` char(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_bin DEFAULT NULL,
  `db_collation` char(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_bin DEFAULT NULL,
  `body_utf8` longblob DEFAULT NULL,
  PRIMARY KEY (`db`,`name`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci PAGE_CHECKSUM=1 TRANSACTIONAL=1 COMMENT='Events';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `func` (
  `name` char(64) NOT NULL DEFAULT '',
  `ret` tinyint(1) NOT NULL DEFAULT 0,
  `dl` char(128) NOT NULL DEFAULT '',
  `type` enum('function','aggregate') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL,
  PRIMARY KEY (`name`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_bin PAGE_CHECKSUM=1 TRANSACTIONAL=1 COMMENT='User defined functions';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `global_priv` (
  `Host` char(255) NOT NULL DEFAULT '',
  `User` char(128) NOT NULL DEFAULT '',
  `Priv` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL DEFAULT '{}' CHECK (json_valid(`Priv`)),
  PRIMARY KEY (`Host`,`User`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_bin PAGE_CHECKSUM=1 TRANSACTIONAL=1 COMMENT='Users and global privileges';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `gtid_slave_pos` (
  `domain_id` int(10) unsigned NOT NULL,
  `sub_id` bigint(20) unsigned NOT NULL,
  `server_id` int(10) unsigned NOT NULL,
  `seq_no` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`domain_id`,`sub_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci COMMENT='Replication slave GTID position';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `help_category` (
  `help_category_id` smallint(5) unsigned NOT NULL,
  `name` char(64) NOT NULL,
  `parent_category_id` smallint(5) unsigned DEFAULT NULL,
  `url` text NOT NULL,
  PRIMARY KEY (`help_category_id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci PAGE_CHECKSUM=1 TRANSACTIONAL=0 COMMENT='help categories';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `help_keyword` (
  `help_keyword_id` int(10) unsigned NOT NULL,
  `name` char(64) NOT NULL,
  PRIMARY KEY (`help_keyword_id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci PAGE_CHECKSUM=1 TRANSACTIONAL=0 COMMENT='help keywords';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `help_relation` (
  `help_topic_id` int(10) unsigned NOT NULL,
  `help_keyword_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`help_keyword_id`,`help_topic_id`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci PAGE_CHECKSUM=1 TRANSACTIONAL=0 COMMENT='keyword-topic relation';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `help_topic` (
  `help_topic_id` int(10) unsigned NOT NULL,
  `name` char(64) NOT NULL,
  `help_category_id` smallint(5) unsigned NOT NULL,
  `description` text NOT NULL,
  `example` text NOT NULL,
  `url` text NOT NULL,
  PRIMARY KEY (`help_topic_id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci PAGE_CHECKSUM=1 TRANSACTIONAL=0 COMMENT='help topics';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `index_stats` (
  `db_name` varchar(64) NOT NULL,
  `table_name` varchar(64) NOT NULL,
  `index_name` varchar(64) NOT NULL,
  `prefix_arity` int(11) unsigned NOT NULL,
  `avg_frequency` decimal(12,4) DEFAULT NULL,
  PRIMARY KEY (`db_name`,`table_name`,`index_name`,`prefix_arity`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_bin PAGE_CHECKSUM=1 TRANSACTIONAL=0 COMMENT='Statistics on Indexes';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `innodb_index_stats` (
  `database_name` varchar(64) NOT NULL,
  `table_name` varchar(199) NOT NULL,
  `index_name` varchar(64) NOT NULL,
  `last_update` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `stat_name` varchar(64) NOT NULL,
  `stat_value` bigint(20) unsigned NOT NULL,
  `sample_size` bigint(20) unsigned DEFAULT NULL,
  `stat_description` varchar(1024) NOT NULL,
  PRIMARY KEY (`database_name`,`table_name`,`index_name`,`stat_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_bin STATS_PERSISTENT=0;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `innodb_table_stats` (
  `database_name` varchar(64) NOT NULL,
  `table_name` varchar(199) NOT NULL,
  `last_update` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `n_rows` bigint(20) unsigned NOT NULL,
  `clustered_index_size` bigint(20) unsigned NOT NULL,
  `sum_of_other_index_sizes` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`database_name`,`table_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_bin STATS_PERSISTENT=0;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `plugin` (
  `name` varchar(64) NOT NULL DEFAULT '',
  `dl` varchar(128) NOT NULL DEFAULT '',
  PRIMARY KEY (`name`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci PAGE_CHECKSUM=1 TRANSACTIONAL=1 COMMENT='MySQL plugins';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `proc` (
  `db` char(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_bin NOT NULL DEFAULT '',
  `name` char(64) NOT NULL DEFAULT '',
  `type` enum('FUNCTION','PROCEDURE','PACKAGE','PACKAGE BODY') NOT NULL,
  `specific_name` char(64) NOT NULL DEFAULT '',
  `language` enum('SQL') NOT NULL DEFAULT 'SQL',
  `sql_data_access` enum('CONTAINS_SQL','NO_SQL','READS_SQL_DATA','MODIFIES_SQL_DATA') NOT NULL DEFAULT 'CONTAINS_SQL',
  `is_deterministic` enum('YES','NO') NOT NULL DEFAULT 'NO',
  `security_type` enum('INVOKER','DEFINER') NOT NULL DEFAULT 'DEFINER',
  `param_list` blob NOT NULL,
  `returns` longblob NOT NULL,
  `body` longblob NOT NULL,
  `definer` varchar(384) CHARACTER SET utf8mb3 COLLATE utf8mb3_bin NOT NULL DEFAULT '',
  `created` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `modified` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `sql_mode` set('REAL_AS_FLOAT','PIPES_AS_CONCAT','ANSI_QUOTES','IGNORE_SPACE','IGNORE_BAD_TABLE_OPTIONS','ONLY_FULL_GROUP_BY','NO_UNSIGNED_SUBTRACTION','NO_DIR_IN_CREATE','POSTGRESQL','ORACLE','MSSQL','DB2','MAXDB','NO_KEY_OPTIONS','NO_TABLE_OPTIONS','NO_FIELD_OPTIONS','MYSQL323','MYSQL40','ANSI','NO_AUTO_VALUE_ON_ZERO','NO_BACKSLASH_ESCAPES','STRICT_TRANS_TABLES','STRICT_ALL_TABLES','NO_ZERO_IN_DATE','NO_ZERO_DATE','INVALID_DATES','ERROR_FOR_DIVISION_BY_ZERO','TRADITIONAL','NO_AUTO_CREATE_USER','HIGH_NOT_PRECEDENCE','NO_ENGINE_SUBSTITUTION','PAD_CHAR_TO_FULL_LENGTH','EMPTY_STRING_IS_NULL','SIMULTANEOUS_ASSIGNMENT','TIME_ROUND_FRACTIONAL') NOT NULL DEFAULT '',
  `comment` text CHARACTER SET utf8mb3 COLLATE utf8mb3_bin NOT NULL,
  `character_set_client` char(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_bin DEFAULT NULL,
  `collation_connection` char(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_bin DEFAULT NULL,
  `db_collation` char(32) CHARACTER SET utf8mb3 COLLATE utf8mb3_bin DEFAULT NULL,
  `body_utf8` longblob DEFAULT NULL,
  `aggregate` enum('NONE','GROUP') NOT NULL DEFAULT 'NONE',
  PRIMARY KEY (`db`,`name`,`type`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci PAGE_CHECKSUM=1 TRANSACTIONAL=1 COMMENT='Stored Procedures';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `procs_priv` (
  `Host` char(60) NOT NULL DEFAULT '',
  `Db` char(64) NOT NULL DEFAULT '',
  `User` char(128) NOT NULL DEFAULT '',
  `Routine_name` char(64) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT '',
  `Routine_type` enum('FUNCTION','PROCEDURE','PACKAGE','PACKAGE BODY') NOT NULL,
  `Grantor` varchar(384) NOT NULL DEFAULT '',
  `Proc_priv` set('Execute','Alter Routine','Grant') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT '',
  `Timestamp` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`Host`,`Db`,`User`,`Routine_name`,`Routine_type`),
  KEY `Grantor` (`Grantor`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_bin PAGE_CHECKSUM=1 TRANSACTIONAL=1 COMMENT='Procedure privileges';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `proxies_priv` (
  `Host` char(60) NOT NULL DEFAULT '',
  `User` char(128) NOT NULL DEFAULT '',
  `Proxied_host` char(60) NOT NULL DEFAULT '',
  `Proxied_user` char(128) NOT NULL DEFAULT '',
  `With_grant` tinyint(1) NOT NULL DEFAULT 0,
  `Grantor` varchar(384) NOT NULL DEFAULT '',
  `Timestamp` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`Host`,`User`,`Proxied_host`,`Proxied_user`),
  KEY `Grantor` (`Grantor`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_bin PAGE_CHECKSUM=1 TRANSACTIONAL=1 COMMENT='User proxy privileges';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `roles_mapping` (
  `Host` char(60) NOT NULL DEFAULT '',
  `User` char(80) NOT NULL DEFAULT '',
  `Role` char(80) NOT NULL DEFAULT '',
  `Admin_option` enum('N','Y') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT 'N',
  UNIQUE KEY `Host` (`Host`,`User`,`Role`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_bin PAGE_CHECKSUM=1 TRANSACTIONAL=1 COMMENT='Granted roles';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `servers` (
  `Server_name` char(64) NOT NULL DEFAULT '',
  `Host` varchar(2048) NOT NULL DEFAULT '',
  `Db` char(64) NOT NULL DEFAULT '',
  `Username` char(128) NOT NULL DEFAULT '',
  `Password` char(64) NOT NULL DEFAULT '',
  `Port` int(4) NOT NULL DEFAULT 0,
  `Socket` char(64) NOT NULL DEFAULT '',
  `Wrapper` char(64) NOT NULL DEFAULT '',
  `Owner` varchar(512) NOT NULL DEFAULT '',
  PRIMARY KEY (`Server_name`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci PAGE_CHECKSUM=1 TRANSACTIONAL=1 COMMENT='MySQL Foreign Servers table';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `table_stats` (
  `db_name` varchar(64) NOT NULL,
  `table_name` varchar(64) NOT NULL,
  `cardinality` bigint(21) unsigned DEFAULT NULL,
  PRIMARY KEY (`db_name`,`table_name`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_bin PAGE_CHECKSUM=1 TRANSACTIONAL=0 COMMENT='Statistics on Tables';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tables_priv` (
  `Host` char(255) NOT NULL DEFAULT '',
  `Db` char(64) NOT NULL DEFAULT '',
  `User` char(128) NOT NULL DEFAULT '',
  `Table_name` char(64) NOT NULL DEFAULT '',
  `Grantor` varchar(384) NOT NULL DEFAULT '',
  `Timestamp` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `Table_priv` set('Select','Insert','Update','Delete','Create','Drop','Grant','References','Index','Alter','Create View','Show view','Trigger','Delete versioning rows') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT '',
  `Column_priv` set('Select','Insert','Update','References') CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL DEFAULT '',
  PRIMARY KEY (`Host`,`Db`,`User`,`Table_name`),
  KEY `Grantor` (`Grantor`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_bin PAGE_CHECKSUM=1 TRANSACTIONAL=1 COMMENT='Table privileges';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `time_zone` (
  `Time_zone_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `Use_leap_seconds` enum('Y','N') NOT NULL DEFAULT 'N',
  PRIMARY KEY (`Time_zone_id`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci PAGE_CHECKSUM=1 TRANSACTIONAL=1 COMMENT='Time zones';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `time_zone_leap_second` (
  `Transition_time` bigint(20) NOT NULL,
  `Correction` int(11) NOT NULL,
  PRIMARY KEY (`Transition_time`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci PAGE_CHECKSUM=1 TRANSACTIONAL=1 COMMENT='Leap seconds information for time zones';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `time_zone_name` (
  `Name` char(64) NOT NULL,
  `Time_zone_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`Name`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci PAGE_CHECKSUM=1 TRANSACTIONAL=1 COMMENT='Time zone names';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `time_zone_transition` (
  `Time_zone_id` int(10) unsigned NOT NULL,
  `Transition_time` bigint(20) NOT NULL,
  `Transition_type_id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`Time_zone_id`,`Transition_time`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci PAGE_CHECKSUM=1 TRANSACTIONAL=1 COMMENT='Time zone transitions';
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `time_zone_transition_type` (
  `Time_zone_id` int(10) unsigned NOT NULL,
  `Transition_type_id` int(10) unsigned NOT NULL,
  `Offset` int(11) NOT NULL DEFAULT 0,
  `Is_DST` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `Abbreviation` char(8) NOT NULL DEFAULT '',
  PRIMARY KEY (`Time_zone_id`,`Transition_type_id`)
) ENGINE=Aria DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci PAGE_CHECKSUM=1 TRANSACTIONAL=1 COMMENT='Time zone transition types';
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `user` AS SELECT
 1 AS `Host`,
  1 AS `User`,
  1 AS `Password`,
  1 AS `Select_priv`,
  1 AS `Insert_priv`,
  1 AS `Update_priv`,
  1 AS `Delete_priv`,
  1 AS `Create_priv`,
  1 AS `Drop_priv`,
  1 AS `Reload_priv`,
  1 AS `Shutdown_priv`,
  1 AS `Process_priv`,
  1 AS `File_priv`,
  1 AS `Grant_priv`,
  1 AS `References_priv`,
  1 AS `Index_priv`,
  1 AS `Alter_priv`,
  1 AS `Show_db_priv`,
  1 AS `Super_priv`,
  1 AS `Create_tmp_table_priv`,
  1 AS `Lock_tables_priv`,
  1 AS `Execute_priv`,
  1 AS `Repl_slave_priv`,
  1 AS `Repl_client_priv`,
  1 AS `Create_view_priv`,
  1 AS `Show_view_priv`,
  1 AS `Create_routine_priv`,
  1 AS `Alter_routine_priv`,
  1 AS `Create_user_priv`,
  1 AS `Event_priv`,
  1 AS `Trigger_priv`,
  1 AS `Create_tablespace_priv`,
  1 AS `Delete_history_priv`,
  1 AS `ssl_type`,
  1 AS `ssl_cipher`,
  1 AS `x509_issuer`,
  1 AS `x509_subject`,
  1 AS `max_questions`,
  1 AS `max_updates`,
  1 AS `max_connections`,
  1 AS `max_user_connections`,
  1 AS `plugin`,
  1 AS `authentication_string`,
  1 AS `password_expired`,
  1 AS `is_role`,
  1 AS `default_role`,
  1 AS `max_statement_time` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE IF NOT EXISTS `transaction_registry` (
  `transaction_id` bigint(20) unsigned NOT NULL,
  `commit_id` bigint(20) unsigned NOT NULL,
  `begin_timestamp` timestamp(6) NOT NULL DEFAULT '0000-00-00 00:00:00.000000',
  `commit_timestamp` timestamp(6) NOT NULL DEFAULT '0000-00-00 00:00:00.000000',
  `isolation_level` enum('READ-UNCOMMITTED','READ-COMMITTED','REPEATABLE-READ','SERIALIZABLE') NOT NULL,
  PRIMARY KEY (`transaction_id`),
  UNIQUE KEY `commit_id` (`commit_id`),
  KEY `begin_timestamp` (`begin_timestamp`),
  KEY `commit_timestamp` (`commit_timestamp`,`transaction_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_bin STATS_PERSISTENT=0;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `orchmeta` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `orchmeta`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `clusters` (
  `id` bigint(20) NOT NULL,
  `cluster_name` varchar(40) DEFAULT NULL,
  `instance_name` varchar(40) DEFAULT NULL,
  `dc_name` varchar(40) DEFAULT NULL,
  `repl_user` varchar(128) DEFAULT NULL,
  `repl_pass` varchar(128) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `percona` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `percona`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `checksums` (
  `db` char(64) NOT NULL,
  `tbl` char(64) NOT NULL,
  `chunk` int(11) NOT NULL,
  `chunk_time` float DEFAULT NULL,
  `chunk_index` varchar(200) DEFAULT NULL,
  `lower_boundary` text DEFAULT NULL,
  `upper_boundary` text DEFAULT NULL,
  `this_crc` char(40) NOT NULL,
  `this_cnt` int(11) NOT NULL,
  `master_crc` char(40) DEFAULT NULL,
  `master_cnt` int(11) DEFAULT NULL,
  `ts` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`db`,`tbl`,`chunk`),
  KEY `ts_db_tbl` (`ts`,`db`,`tbl`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dsns` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `parent_id` int(11) DEFAULT NULL,
  `dsn` varchar(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `percona_toolkit` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `percona_toolkit`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dsns` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `parent_id` int(11) DEFAULT NULL,
  `dsn` varchar(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `test` /*!40100 DEFAULT CHARACTER SET latin1 COLLATE latin1_swedish_ci */;

USE `test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `a` (
  `a` int(8) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `account` (
  `acct_num` int(11) DEFAULT NULL,
  `amount` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ALLOW_INVALID_DATES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER ins_sum BEFORE INSERT ON account
       FOR EACH ROW SET @sum = @sum + NEW.amount */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `accounts` (
  `userid` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `domain` int(10) unsigned NOT NULL DEFAULT 0,
  `username` varchar(254) NOT NULL,
  `email` varchar(254) DEFAULT NULL,
  `passwordtype` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `password` varbinary(64) NOT NULL,
  `recoveryemail` varchar(80) DEFAULT NULL,
  `secrettype` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `secretdata` varbinary(1024) NOT NULL DEFAULT '',
  `secretcounter` bigint(20) NOT NULL DEFAULT 0,
  `tradetype` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `tradedata` varbinary(1024) NOT NULL DEFAULT '',
  `tradecounter` bigint(20) NOT NULL DEFAULT 0,
  `fundstype` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `fundsdata` varbinary(1024) NOT NULL DEFAULT '',
  `fundscounter` bigint(20) NOT NULL DEFAULT 0,
  `otpdata` varbinary(1024) NOT NULL DEFAULT '',
  `otpcounter` bigint(20) NOT NULL DEFAULT 0,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `permissions` int(10) unsigned NOT NULL DEFAULT 0,
  `acflags` int(10) unsigned NOT NULL DEFAULT 0,
  `sysflags` bigint(20) unsigned NOT NULL DEFAULT 0,
  `language` varchar(8) NOT NULL DEFAULT '',
  `timezone` int(10) unsigned DEFAULT NULL,
  `autologout` int(10) unsigned NOT NULL DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `lastlogin` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `lockout` timestamp NOT NULL DEFAULT '1980-01-01 00:00:00',
  `settingslocktm` tinyint(3) unsigned NOT NULL DEFAULT 5,
  `settingslockout` timestamp NOT NULL DEFAULT '1980-01-01 00:00:00',
  `recoverylockout` timestamp NOT NULL DEFAULT '1980-01-01 00:00:00',
  `badpasswords` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `cbadpasswords` mediumint(8) unsigned NOT NULL DEFAULT 0,
  `withdrawaddrlocktm` tinyint(3) unsigned NOT NULL DEFAULT 48,
  `withdrawaddrlockout` timestamp NOT NULL DEFAULT '1980-01-01 00:00:00',
  `closetime` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`userid`),
  UNIQUE KEY `domain` (`domain`,`username`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=66318 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `average_age` (
  `average` double DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `b` (
  `a` int(8) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `c` (
  `a` int(8) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `closed_orders` (
  `id` bigint(20) NOT NULL,
  `refid` bigint(20) NOT NULL DEFAULT 0,
  `userref` int(11) DEFAULT NULL,
  `userid` int(10) unsigned NOT NULL,
  `version` tinyint(4) NOT NULL,
  `status` tinyint(4) NOT NULL DEFAULT 0,
  `reason` int(11) NOT NULL DEFAULT 0,
  `closetime` bigint(20) NOT NULL,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `starts` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `expires` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `link` bigint(20) unsigned NOT NULL DEFAULT 0,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `type` tinyint(3) unsigned NOT NULL,
  `ordertype` tinyint(4) NOT NULL,
  `leverage` tinyint(4) NOT NULL,
  `orderflags` int(10) unsigned NOT NULL DEFAULT 0,
  `position` bigint(20) NOT NULL DEFAULT 0,
  `volume` bigint(20) NOT NULL DEFAULT 0,
  `volexecuted` bigint(20) NOT NULL DEFAULT 0,
  `price` bigint(20) NOT NULL DEFAULT 0,
  `price2` bigint(20) NOT NULL DEFAULT 0,
  `eordertype` tinyint(4) DEFAULT NULL,
  `eorderflags` int(10) unsigned NOT NULL DEFAULT 0,
  `eprice` bigint(20) NOT NULL DEFAULT 0,
  `eprice2` bigint(20) NOT NULL DEFAULT 0,
  `cost` bigint(20) NOT NULL DEFAULT 0,
  `fee` bigint(20) NOT NULL DEFAULT 0,
  `val` bigint(20) DEFAULT NULL,
  `val2` bigint(20) DEFAULT NULL,
  `price3` bigint(20) NOT NULL DEFAULT 0,
  `eprice3` bigint(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `userid` (`userid`,`closetime`),
  UNIQUE KEY `userid_2` (`userid`,`id`),
  KEY `userref` (`userid`,`userref`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci ROW_FORMAT=COMPRESSED;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `destination` (
  `id` int(11) NOT NULL DEFAULT 0,
  `name` varchar(9) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `gc_test` (
  `id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `person` (
  `name` varchar(45) DEFAULT NULL,
  `age` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `repl_test` (
  `id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `source` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(9) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tag_acl` (
  `user` varchar(32) NOT NULL,
  `flags` int(10) unsigned NOT NULL,
  `pattern` varchar(32) NOT NULL,
  KEY `user` (`user`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci ROW_FORMAT=COMPRESSED;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tb1` (
  `id` int(10) unsigned NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tb2` (
  `id` int(11) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_source` AS SELECT
 1 AS `id`,
  1 AS `name` */;
SET character_set_client = @saved_cs_client;

USE `kraken_balancemgr_test`;

USE `kraken_fund_test`;

USE `kraken_quotes_caching_test`;

USE `kraken_smv2_test`;

USE `kraken_trade_test`;

USE `mysql`;
/*!50001 DROP VIEW IF EXISTS `user`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = latin1 */;
/*!50001 SET character_set_results     = latin1 */;
/*!50001 SET collation_connection      = latin1_swedish_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`mariadb.sys`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `user` AS select `global_priv`.`Host` AS `Host`,`global_priv`.`User` AS `User`,if(json_value(`global_priv`.`Priv`,'$.plugin') in ('mysql_native_password','mysql_old_password'),ifnull(json_value(`global_priv`.`Priv`,'$.authentication_string'),''),'') AS `Password`,if(json_value(`global_priv`.`Priv`,'$.access') & 1,'Y','N') AS `Select_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 2,'Y','N') AS `Insert_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 4,'Y','N') AS `Update_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 8,'Y','N') AS `Delete_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 16,'Y','N') AS `Create_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 32,'Y','N') AS `Drop_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 64,'Y','N') AS `Reload_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 128,'Y','N') AS `Shutdown_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 256,'Y','N') AS `Process_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 512,'Y','N') AS `File_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 1024,'Y','N') AS `Grant_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 2048,'Y','N') AS `References_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 4096,'Y','N') AS `Index_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 8192,'Y','N') AS `Alter_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 16384,'Y','N') AS `Show_db_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 32768,'Y','N') AS `Super_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 65536,'Y','N') AS `Create_tmp_table_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 131072,'Y','N') AS `Lock_tables_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 262144,'Y','N') AS `Execute_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 524288,'Y','N') AS `Repl_slave_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 1048576,'Y','N') AS `Repl_client_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 2097152,'Y','N') AS `Create_view_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 4194304,'Y','N') AS `Show_view_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 8388608,'Y','N') AS `Create_routine_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 16777216,'Y','N') AS `Alter_routine_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 33554432,'Y','N') AS `Create_user_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 67108864,'Y','N') AS `Event_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 134217728,'Y','N') AS `Trigger_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 268435456,'Y','N') AS `Create_tablespace_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 536870912,'Y','N') AS `Delete_history_priv`,elt(ifnull(json_value(`global_priv`.`Priv`,'$.ssl_type'),0) + 1,'','ANY','X509','SPECIFIED') AS `ssl_type`,ifnull(json_value(`global_priv`.`Priv`,'$.ssl_cipher'),'') AS `ssl_cipher`,ifnull(json_value(`global_priv`.`Priv`,'$.x509_issuer'),'') AS `x509_issuer`,ifnull(json_value(`global_priv`.`Priv`,'$.x509_subject'),'') AS `x509_subject`,cast(ifnull(json_value(`global_priv`.`Priv`,'$.max_questions'),0) as unsigned) AS `max_questions`,cast(ifnull(json_value(`global_priv`.`Priv`,'$.max_updates'),0) as unsigned) AS `max_updates`,cast(ifnull(json_value(`global_priv`.`Priv`,'$.max_connections'),0) as unsigned) AS `max_connections`,cast(ifnull(json_value(`global_priv`.`Priv`,'$.max_user_connections'),0) as signed) AS `max_user_connections`,ifnull(json_value(`global_priv`.`Priv`,'$.plugin'),'') AS `plugin`,ifnull(json_value(`global_priv`.`Priv`,'$.authentication_string'),'') AS `authentication_string`,if(ifnull(json_value(`global_priv`.`Priv`,'$.password_last_changed'),1) = 0,'Y','N') AS `password_expired`,elt(ifnull(json_value(`global_priv`.`Priv`,'$.is_role'),0) + 1,'N','Y') AS `is_role`,ifnull(json_value(`global_priv`.`Priv`,'$.default_role'),'') AS `default_role`,cast(ifnull(json_value(`global_priv`.`Priv`,'$.max_statement_time'),0.0) as decimal(12,6)) AS `max_statement_time` from `global_priv` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

USE `orchmeta`;

USE `percona`;

USE `percona_toolkit`;

USE `test`;
/*!50001 DROP VIEW IF EXISTS `v_source`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`pt-osc`@`10.8_.8.74` SQL SECURITY DEFINER */
/*!50001 VIEW `v_source` AS select `source`.`id` AS `id`,`source`.`name` AS `name` from `source` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
