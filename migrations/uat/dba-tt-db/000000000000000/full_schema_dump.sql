
CREATE DATABASE /*!32312 IF NOT EXISTS*/ `fx_producer_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */;

USE `fx_producer_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `index_rates` (
  `timestamp` bigint(20) unsigned NOT NULL COMMENT 'unix timestamp',
  `close_price` varchar(32) NOT NULL,
  `pair` varchar(16) NOT NULL,
  PRIMARY KEY (`timestamp`,`pair`),
  KEY `index_rates_pair_index` (`pair`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_auctions_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `kraken_auctions_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `_nft_ancillary_infos_test_OLD` (
  `id` bigint(20) unsigned NOT NULL,
  `generation` bigint(20) unsigned NOT NULL,
  `media_json` text NOT NULL,
  `creator_ids_json` text NOT NULL,
  `token_id` text DEFAULT NULL,
  `contract_address` text DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `_nft_core_infos_test_OLD` (
  `id` bigint(20) unsigned NOT NULL,
  `generation` bigint(20) unsigned NOT NULL,
  `collection_id` bigint(20) unsigned NOT NULL,
  `creator_fee` double DEFAULT NULL,
  `chain` tinyint(3) unsigned NOT NULL,
  `verified` tinyint(1) NOT NULL,
  `name` text NOT NULL,
  `thumbnail_url` text NOT NULL,
  `email_url` text NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `_nft_core_infos_test_backup_20230515` (
  `id` bigint(20) unsigned NOT NULL,
  `generation` bigint(20) unsigned NOT NULL,
  `chain` tinyint(3) unsigned NOT NULL,
  `contract_address` varchar(128) NOT NULL,
  `token_id` varchar(128) NOT NULL,
  `collection_id` bigint(20) unsigned NOT NULL,
  `creator_fee` double DEFAULT NULL,
  `token_standard` tinyint(3) unsigned NOT NULL,
  `verified` tinyint(1) NOT NULL,
  `name` text NOT NULL,
  `thumbnail_url` text NOT NULL,
  `email_url` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `_nft_core_infos_test_backup_20230523` (
  `id` bigint(20) unsigned NOT NULL,
  `generation` bigint(20) unsigned NOT NULL,
  `chain` tinyint(3) unsigned NOT NULL,
  `contract_address` varchar(128) NOT NULL,
  `token_id` varchar(128) NOT NULL,
  `collection_id` bigint(20) unsigned NOT NULL,
  `creator_fee` double DEFAULT NULL,
  `token_standard` tinyint(3) unsigned DEFAULT NULL,
  `verified` tinyint(1) NOT NULL,
  `name` text NOT NULL,
  `thumbnail_url` text NOT NULL,
  `email_url` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `_trades_test_backup_20230621` (
  `id` bigint(20) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `orderid` bigint(20) NOT NULL,
  `auctionid` bigint(20) NOT NULL,
  `auctiontype` tinyint(4) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `currencyaclass` tinyint(4) NOT NULL,
  `currencyasset` smallint(5) unsigned NOT NULL,
  `flags` int(10) unsigned NOT NULL,
  `price` bigint(20) NOT NULL,
  `cost` bigint(20) NOT NULL,
  `fee` bigint(20) NOT NULL,
  `type` tinyint(4) NOT NULL,
  `volume` bigint(20) NOT NULL DEFAULT 0,
  `seqno` int(11) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `_transactions_test_backup_20230621` (
  `id` bigint(20) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `nftid` bigint(20) NOT NULL,
  `timestamp` bigint(20) NOT NULL,
  `type` int(10) NOT NULL,
  `status` int(10) NOT NULL,
  `tokencount` int(10) DEFAULT NULL,
  `amount` bigint(20) NOT NULL DEFAULT 0,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `fee` bigint(20) DEFAULT NULL,
  `feeaclass` tinyint(4) DEFAULT NULL,
  `feeasset` smallint(5) unsigned DEFAULT NULL,
  `txid` bigint(20) DEFAULT NULL,
  `quoteid` bigint(20) unsigned DEFAULT NULL,
  `creatorfee` bigint(20) DEFAULT NULL,
  `typeinfo` int(10) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `airdrops_test` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `collection_id` bigint(20) unsigned NOT NULL,
  `token_id` varchar(128) NOT NULL,
  `recipient_user_id` int(11) unsigned NOT NULL,
  `claim_id` bigint(20) DEFAULT NULL,
  `status` tinyint(4) NOT NULL DEFAULT 0,
  `error_desc` varchar(128) DEFAULT NULL,
  `waiver_reason` varchar(300) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `collection_id_token_id_idx` (`collection_id`,`token_id`),
  UNIQUE KEY `collection_id_token_id_user_id_idx` (`collection_id`,`token_id`,`recipient_user_id`),
  KEY `status_idx` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `auction_items_test` (
  `id` bigint(20) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(6) NOT NULL,
  `nft_id` bigint(20) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `auctions_test` (
  `id` bigint(20) unsigned NOT NULL,
  `userid` int(11) NOT NULL,
  `currencyaclass` tinyint(4) NOT NULL,
  `currencyasset` smallint(6) NOT NULL,
  `reserveprice` bigint(20) DEFAULT NULL,
  `askprice` bigint(20) DEFAULT NULL,
  `starttime` bigint(20) DEFAULT NULL,
  `expiretime` bigint(20) unsigned NOT NULL DEFAULT 0,
  `closetime` bigint(20) DEFAULT NULL,
  `closereason` int(11) DEFAULT NULL,
  `lastmodified` bigint(20) DEFAULT NULL,
  `type` int(11) NOT NULL DEFAULT 0,
  `status` int(11) NOT NULL DEFAULT 0,
  `allowoffers` smallint(6) DEFAULT NULL,
  `extension` bigint(20) unsigned DEFAULT NULL,
  `remainingextension` bigint(20) unsigned DEFAULT NULL,
  `seqno` int(11) DEFAULT 0,
  `rootid` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `claims_test` (
  `id` bigint(20) unsigned NOT NULL,
  `user_id` int(11) unsigned NOT NULL,
  `collection_id` bigint(20) unsigned NOT NULL,
  `nft_id` bigint(20) unsigned NOT NULL,
  `seqno` bigint(20) unsigned NOT NULL,
  `airdrop_nft_id` bigint(20) unsigned NOT NULL DEFAULT 9223372036854775807,
  PRIMARY KEY (`id`),
  UNIQUE KEY `nft_id_idx` (`nft_id`),
  UNIQUE KEY `collection_id_airdrop_nft_id_user_id_idx` (`collection_id`,`airdrop_nft_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `closed_orders_test` (
  `id` bigint(20) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `version` tinyint(4) NOT NULL,
  `status` tinyint(4) NOT NULL DEFAULT 0,
  `reason` int(11) NOT NULL DEFAULT 0,
  `closetime` bigint(20) NOT NULL,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `starts` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `expires` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `type` tinyint(3) unsigned NOT NULL,
  `ordertype` tinyint(4) NOT NULL,
  `orderflags` int(10) unsigned NOT NULL DEFAULT 0,
  `volume` bigint(20) NOT NULL DEFAULT 0,
  `volexecuted` bigint(20) NOT NULL DEFAULT 0,
  `price` bigint(20) NOT NULL DEFAULT 0,
  `cost` bigint(20) NOT NULL DEFAULT 0,
  `fee` bigint(20) NOT NULL DEFAULT 0,
  `seqno` bigint(20) DEFAULT NULL,
  `auctionid` bigint(20) DEFAULT NULL,
  `nftid` bigint(20) DEFAULT NULL,
  `refbucketid` bigint(20) NOT NULL DEFAULT 0,
  `collectionid` bigint(20) NOT NULL DEFAULT 0,
  `blockchainid` bigint(20) NOT NULL DEFAULT 0,
  `quoteid` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `userid` (`userid`,`closetime`),
  UNIQUE KEY `userid_2` (`userid`,`id`),
  KEY `userref` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `configuration_test` (
  `key` varchar(32) NOT NULL,
  `json` text NOT NULL,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `market_makers_test` (
  `id` int(10) unsigned NOT NULL,
  `enabled` tinyint(4) NOT NULL,
  `chargefee` tinyint(4) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `nft_ancillary_infos_test` (
  `id` bigint(20) unsigned NOT NULL,
  `generation` bigint(20) unsigned NOT NULL,
  `chain` tinyint(3) unsigned NOT NULL,
  `contract_address` varchar(128) NOT NULL,
  `token_id` varchar(128) NOT NULL,
  `media_json` text NOT NULL,
  `creator_ids_json` text NOT NULL,
  PRIMARY KEY (`id`),
  KEY `chain_contract_address_token_id_idx` (`chain`,`contract_address`,`token_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `nft_core_infos_test` (
  `id` bigint(20) unsigned NOT NULL,
  `generation` bigint(20) unsigned NOT NULL,
  `chain` tinyint(3) unsigned NOT NULL,
  `contract_address` varchar(128) NOT NULL,
  `token_id` varchar(128) NOT NULL,
  `collection_id` bigint(20) unsigned NOT NULL,
  `creator_fee` double DEFAULT NULL,
  `token_standard` tinyint(3) unsigned DEFAULT NULL,
  `verified` tinyint(1) NOT NULL,
  `name` varchar(1024) NOT NULL,
  `thumbnail_url` varchar(2048) NOT NULL,
  `email_url` varchar(2048) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `chain_contract_address_token_id_idx` (`chain`,`contract_address`,`token_id`),
  KEY `collection_id_verified_idx` (`collection_id`,`verified`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `open_orders_test` (
  `id` bigint(20) NOT NULL,
  `lastupdate` bigint(20) NOT NULL DEFAULT 0,
  `auctionid` bigint(20) DEFAULT NULL,
  `nftid` bigint(20) DEFAULT NULL,
  `userid` int(10) unsigned NOT NULL,
  `status` tinyint(4) NOT NULL DEFAULT 0,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `type` tinyint(3) unsigned NOT NULL,
  `ordertype` tinyint(4) NOT NULL,
  `orderflags` int(10) unsigned NOT NULL DEFAULT 0,
  `price` bigint(20) NOT NULL DEFAULT 0,
  `fee` bigint(20) NOT NULL DEFAULT 0,
  `origin` tinyint(1) NOT NULL DEFAULT 0,
  `expires` bigint(20) unsigned DEFAULT NULL,
  `txid` bigint(20) NOT NULL DEFAULT 0,
  `counterparty` int(11) DEFAULT NULL,
  `seqno` bigint(20) DEFAULT NULL,
  `quoteid` bigint(20) DEFAULT NULL,
  `refbucketid` bigint(20) NOT NULL DEFAULT 0,
  `collectionid` bigint(20) NOT NULL DEFAULT 0,
  `blockchainid` bigint(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `userid` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `quotes_test` (
  `id` bigint(20) unsigned NOT NULL,
  `userid` int(11) NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(6) NOT NULL,
  `amount` bigint(20) DEFAULT NULL,
  `nftid` bigint(20) NOT NULL,
  `expiretime` bigint(20) unsigned DEFAULT NULL,
  `status` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `reference_rates_test` (
  `id` bigint(20) NOT NULL,
  `bucket_id` bigint(20) NOT NULL,
  `when` bigint(20) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(6) NOT NULL,
  `ask` bigint(20) NOT NULL,
  `bid` bigint(20) NOT NULL,
  `mid` bigint(20) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tlog_test` (
  `key` int(10) unsigned NOT NULL,
  `seqno` bigint(20) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `trades_test` (
  `id` bigint(20) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `orderid` bigint(20) NOT NULL,
  `auctionid` bigint(20) NOT NULL,
  `auctiontype` tinyint(4) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `currencyaclass` tinyint(4) NOT NULL,
  `currencyasset` smallint(5) unsigned NOT NULL,
  `flags` int(10) unsigned NOT NULL,
  `price` bigint(20) NOT NULL,
  `cost` bigint(20) NOT NULL,
  `fee` bigint(20) NOT NULL,
  `type` tinyint(4) NOT NULL,
  `volume` bigint(20) NOT NULL DEFAULT 0,
  `seqno` int(11) NOT NULL DEFAULT 0,
  `rebate` bigint(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `t_userid` (`userid`),
  KEY `t_orderid` (`orderid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `transactions_test` (
  `id` bigint(20) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `nftid` bigint(20) NOT NULL,
  `timestamp` bigint(20) NOT NULL,
  `type` int(10) NOT NULL,
  `status` int(10) NOT NULL,
  `tokencount` int(10) DEFAULT NULL,
  `amount` bigint(20) NOT NULL DEFAULT 0,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `fee` bigint(20) DEFAULT NULL,
  `feeaclass` tinyint(4) DEFAULT NULL,
  `feeasset` smallint(5) unsigned DEFAULT NULL,
  `txid` bigint(20) DEFAULT NULL,
  `quoteid` bigint(20) unsigned DEFAULT NULL,
  `creatorfee` bigint(20) DEFAULT NULL,
  `typeinfo` int(10) DEFAULT NULL,
  `rebate` bigint(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `txid_un` (`txid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_balancemgr_test` /*!40100 DEFAULT CHARACTER SET latin1 COLLATE latin1_swedish_ci */;

USE `kraken_balancemgr_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `commits` (
  `txid` bigint(20) unsigned NOT NULL,
  `txidopt` bigint(20) unsigned NOT NULL DEFAULT 0,
  `service` tinyint(3) unsigned NOT NULL,
  `subservice` bigint(20) unsigned NOT NULL DEFAULT 0,
  `idx` tinyint(3) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `modifiers` text CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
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
  `wallet_type` tinyint(3) unsigned DEFAULT NULL,
  `wallet_id` smallint(5) unsigned DEFAULT NULL,
  `entity` tinyint(3) unsigned DEFAULT NULL,
  `broker` tinyint(3) unsigned DEFAULT NULL,
  `product` tinyint(3) unsigned DEFAULT NULL,
  PRIMARY KEY (`txid`,`service`,`subservice`,`idx`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `intents` (
  `txid` bigint(20) unsigned NOT NULL,
  `txidopt` bigint(20) unsigned NOT NULL DEFAULT 0,
  `service` tinyint(3) unsigned NOT NULL,
  `subservice` bigint(20) unsigned NOT NULL DEFAULT 0,
  `idx` tinyint(3) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `modifiers` text CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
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
  `wallet_type` tinyint(3) unsigned DEFAULT NULL,
  `wallet_id` smallint(5) unsigned DEFAULT NULL,
  `entity` tinyint(3) unsigned DEFAULT NULL,
  `broker` tinyint(3) unsigned DEFAULT NULL,
  `product` tinyint(3) unsigned DEFAULT NULL,
  PRIMARY KEY (`txid`,`service`,`subservice`,`idx`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_consumer_dynamic_fees_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `kraken_consumer_dynamic_fees_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `data_lake_job` (
  `job_id` varchar(32) NOT NULL,
  `execution_id` varchar(12) NOT NULL,
  `created_at` datetime NOT NULL,
  `status` tinyint(3) unsigned NOT NULL,
  `last_updated` datetime NOT NULL,
  `rows_upserted` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`job_id`,`execution_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `outbox_consumer_dynamic_fees_s0` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `key` varbinary(255) DEFAULT NULL,
  `payload` mediumblob DEFAULT NULL,
  `headers` blob DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=1134765 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `prospective_fees` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(10) unsigned NOT NULL,
  `amount_asset_id` int(10) unsigned NOT NULL,
  `quote_asset_id` int(10) unsigned NOT NULL,
  `amount` varchar(100) NOT NULL,
  `quote_type` tinyint(3) unsigned NOT NULL,
  `updated_on` datetime NOT NULL,
  `fee_bps` int(11) NOT NULL,
  `spread_bps` int(11) NOT NULL,
  `included_in_experiment` tinyint(1) NOT NULL,
  `experiment_id` int(11) DEFAULT NULL,
  `experiment_name` varchar(256) DEFAULT NULL,
  `group_id` int(11) DEFAULT NULL,
  `group_name` varchar(256) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`,`amount_asset_id`,`quote_asset_id`,`amount`,`quote_type`)
) ENGINE=InnoDB AUTO_INCREMENT=10261 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `quantile_metrics` (
  `quantile` varchar(8) NOT NULL,
  `updated_on` datetime NOT NULL,
  `volatility` varchar(32) NOT NULL,
  `bid_ask_spread_bps` varchar(32) NOT NULL,
  PRIMARY KEY (`quantile`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `scheduled_action_fees` (
  `scheduled_action_id` bigint(20) unsigned NOT NULL,
  `fee_bps` int(11) NOT NULL,
  `spread_bps` int(11) NOT NULL,
  `created_on` datetime NOT NULL,
  `included_in_experiment` tinyint(1) NOT NULL,
  `experiment_id` int(11) DEFAULT NULL,
  `experiment_name` varchar(256) DEFAULT NULL,
  `group_id` int(11) DEFAULT NULL,
  `group_name` varchar(256) DEFAULT NULL,
  PRIMARY KEY (`scheduled_action_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_quote_acceptance_rate` (
  `user_id` int(10) unsigned NOT NULL,
  `asset_id` int(10) unsigned NOT NULL,
  `updated_on` datetime NOT NULL,
  `acceptance_rate` varchar(6) NOT NULL,
  PRIMARY KEY (`user_id`,`asset_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_usd_trading_volume` (
  `user_id` int(10) unsigned NOT NULL,
  `asset_id` int(10) unsigned NOT NULL,
  `updated_on` datetime NOT NULL,
  `recent_consumer_volume` varchar(32) DEFAULT NULL,
  `recent_pro_volume` varchar(32) DEFAULT NULL,
  `all_time_consumer_volume` varchar(32) DEFAULT NULL,
  `all_time_pro_volume` varchar(32) DEFAULT NULL,
  PRIMARY KEY (`user_id`,`asset_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_consumer_scheduler_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */;

USE `kraken_consumer_scheduler_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `t` (
  `i` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_domain_test` /*!40100 DEFAULT CHARACTER SET latin1 COLLATE latin1_swedish_ci */;

USE `kraken_domain_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `domains` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(32) NOT NULL,
  `descr` varchar(64) NOT NULL,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `master_userid` int(10) unsigned DEFAULT NULL,
  `maxaccounts` int(10) unsigned NOT NULL DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  UNIQUE KEY `master_userid` (`master_userid`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_equities_test` /*!40100 DEFAULT CHARACTER SET utf8 COLLATE utf8_general_ci */;

USE `kraken_equities_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `closed_orders` (
  `id` bigint(20) NOT NULL,
  `vendororderid` varchar(48) DEFAULT NULL,
  `vendororderno` varchar(12) DEFAULT NULL,
  `userid` int(10) unsigned NOT NULL,
  `status` tinyint(4) NOT NULL DEFAULT 0,
  `reason` int(11) NOT NULL DEFAULT 0,
  `closetime` bigint(20) NOT NULL,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `type` tinyint(3) unsigned NOT NULL,
  `ordertype` tinyint(4) NOT NULL,
  `orderflags` int(10) unsigned NOT NULL DEFAULT 0,
  `volume` bigint(20) NOT NULL DEFAULT 0,
  `volexecuted` bigint(20) NOT NULL DEFAULT 0,
  `price` bigint(20) NOT NULL DEFAULT 0,
  `cost` bigint(20) NOT NULL DEFAULT 0,
  `allowqueueing` tinyint(1) NOT NULL DEFAULT 0,
  `canceltime` bigint(20) NOT NULL,
  `dwclosetime` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `vendororderid` (`vendororderid`),
  UNIQUE KEY `vendororderno` (`vendororderno`),
  KEY `userid_3` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `configuration` (
  `key` varchar(32) NOT NULL,
  `json` text NOT NULL,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dw_corporate_actions` (
  `id` bigint(20) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `catype` smallint(5) unsigned NOT NULL,
  `dwtimestamp` bigint(20) unsigned NOT NULL,
  `idempid` varchar(50) NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `amount` bigint(20) NOT NULL,
  `comment` varchar(100) DEFAULT '',
  `srcasset` smallint(5) unsigned DEFAULT NULL,
  `completed` bigint(20) unsigned DEFAULT NULL,
  `ledgerid` bigint(20) unsigned DEFAULT NULL,
  `date` date NOT NULL,
  `linkid` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idempid` (`idempid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dw_corporate_actions_dividends` (
  `id` bigint(20) unsigned NOT NULL,
  `name` varchar(60) NOT NULL,
  `dividend_type` tinyint(3) unsigned NOT NULL,
  `dividend_amount_per_share` bigint(20) unsigned NOT NULL,
  `taxcode` tinyint(3) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `dw_corporate_actions_dividends_ibfk_1` FOREIGN KEY (`id`) REFERENCES `dw_corporate_actions` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dw_corporate_actions_merger_acq` (
  `id` bigint(20) unsigned NOT NULL,
  `acquiree_aclass` tinyint(4) NOT NULL,
  `acquiree_asset` smallint(5) unsigned NOT NULL,
  `acquiree_name` varchar(60) NOT NULL,
  `acquirer_aclass` tinyint(4) NOT NULL,
  `acquirer_asset` smallint(5) unsigned NOT NULL,
  `acquirer_name` varchar(60) NOT NULL,
  `matype` smallint(5) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  CONSTRAINT `dw_corporate_actions_merger_acq_ibfk_1` FOREIGN KEY (`id`) REFERENCES `dw_corporate_actions` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dw_corporate_actions_spinoff` (
  `id` bigint(20) unsigned NOT NULL,
  `parent_aclass` tinyint(4) NOT NULL,
  `parent_asset` smallint(5) unsigned NOT NULL,
  `parent_long_name` varchar(60) DEFAULT NULL,
  `current_aclass` tinyint(4) NOT NULL,
  `current_asset` smallint(5) unsigned NOT NULL,
  `current_long_name` varchar(60) DEFAULT NULL,
  `current_open_qty` bigint(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  CONSTRAINT `dw_corporate_actions_spinoff_ibfk_1` FOREIGN KEY (`id`) REFERENCES `dw_corporate_actions` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dw_corporate_actions_stock_splits` (
  `id` bigint(20) unsigned NOT NULL,
  `current_open_qty` bigint(20) NOT NULL DEFAULT 0,
  `current_avg_price` bigint(20) NOT NULL DEFAULT 0,
  `prev_open_qty` bigint(20) NOT NULL DEFAULT 0,
  `prev_avg_price` bigint(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  CONSTRAINT `dw_corporate_actions_stock_splits_ibfk_1` FOREIGN KEY (`id`) REFERENCES `dw_corporate_actions` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dw_created_statements` (
  `id` bigint(20) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `creationdate` date NOT NULL,
  `statementtype` tinyint(4) NOT NULL,
  `displayname` varchar(40) DEFAULT NULL,
  `filekey` varchar(40) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dw_position_updates` (
  `id` bigint(20) unsigned NOT NULL,
  `eventid` varchar(50) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `updatereason` smallint(5) unsigned NOT NULL,
  `dwtimestamp` bigint(20) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `amount` bigint(20) DEFAULT NULL,
  `completed` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `eventid` (`eventid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dw_reconciliations` (
  `date` date NOT NULL,
  `dwid` varchar(45) NOT NULL,
  `sales_kr` bigint(20) unsigned NOT NULL,
  `sales_dw` bigint(20) unsigned NOT NULL,
  `purchases_kr` bigint(20) unsigned NOT NULL,
  `purchases_dw` bigint(20) unsigned NOT NULL,
  `payables_kr` bigint(20) unsigned NOT NULL,
  `payables_dw` bigint(20) unsigned NOT NULL,
  `receivables_kr` bigint(20) unsigned NOT NULL,
  `receivables_dw` bigint(20) unsigned NOT NULL,
  `offset_dw` bigint(20) NOT NULL,
  `offset_kr` bigint(20) NOT NULL,
  `accepted` tinyint(1) NOT NULL,
  `receivablestxid` bigint(20) unsigned NOT NULL,
  `payablestxid` bigint(20) unsigned NOT NULL,
  `payed` tinyint(1) NOT NULL DEFAULT 0,
  `received` bigint(20) DEFAULT NULL,
  `issettled` tinyint(1) NOT NULL DEFAULT 0,
  `refdate` date NOT NULL,
  `dividends_kr` bigint(20) unsigned NOT NULL,
  `dividends_dw` bigint(20) unsigned NOT NULL,
  `other_kr` bigint(20) NOT NULL,
  `other_dw` bigint(20) NOT NULL,
  `region` tinyint(4) NOT NULL,
  `status` tinyint(4) NOT NULL,
  PRIMARY KEY (`date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dw_transactions` (
  `id` bigint(20) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `transactiontype` smallint(5) unsigned NOT NULL,
  `dwtimestamp` bigint(20) unsigned NOT NULL,
  `fintranid` varchar(40) NOT NULL,
  `amount` bigint(20) NOT NULL,
  `completed` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `fintranid` (`fintranid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dw_user_settlements` (
  `date` date NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `bmtxid` bigint(20) unsigned NOT NULL DEFAULT 0,
  `completed` bigint(20) unsigned DEFAULT NULL,
  `delta` bigint(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (`date`),
  UNIQUE KEY `bmtxid` (`bmtxid`),
  KEY `userid` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dw_users` (
  `userid` int(10) unsigned NOT NULL,
  `dwid` varchar(40) DEFAULT NULL,
  `accountno` varchar(32) DEFAULT NULL,
  `accountid` varchar(55) DEFAULT NULL,
  `createtime` bigint(20) NOT NULL,
  `failurereason` smallint(10) NOT NULL DEFAULT 0,
  `failurecount` smallint(10) NOT NULL DEFAULT 0,
  `flags` int(10) unsigned NOT NULL DEFAULT 0,
  `region` tinyint(4) NOT NULL,
  `data` blob NOT NULL DEFAULT '',
  `kycstatus` tinyint(4) NOT NULL DEFAULT 0,
  `kyctimestamp` bigint(20) NOT NULL DEFAULT 0,
  `accountstatus` tinyint(4) NOT NULL DEFAULT 0,
  `accsttimestamp` bigint(20) NOT NULL DEFAULT 0,
  `pdtcount` int(10) unsigned NOT NULL DEFAULT 0,
  `mifid` blob NOT NULL DEFAULT '',
  `registrationstart` bigint(20) NOT NULL DEFAULT 0,
  `registrationcompleted` bigint(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (`userid`),
  UNIQUE KEY `dwid` (`dwid`),
  UNIQUE KEY `accountno` (`accountno`),
  UNIQUE KEY `accountid` (`accountid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `open_orders` (
  `id` bigint(20) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `price` bigint(20) NOT NULL,
  `ordertype` tinyint(3) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `volume` bigint(20) NOT NULL DEFAULT 0,
  `status` tinyint(4) NOT NULL DEFAULT 0,
  `type` tinyint(4) NOT NULL,
  `idempotentid` varchar(36) NOT NULL,
  `vendororderid` varchar(48) DEFAULT NULL,
  `vendororderno` varchar(12) DEFAULT NULL,
  `allowqueueing` tinyint(1) NOT NULL DEFAULT 0,
  `locktxid` bigint(20) NOT NULL,
  `canceltime` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `vendororderid` (`vendororderid`),
  UNIQUE KEY `vendororderno` (`vendororderno`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `trades` (
  `id` bigint(20) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `orderid` bigint(20) NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `flags` int(10) unsigned NOT NULL,
  `price` bigint(20) NOT NULL,
  `cost` bigint(20) NOT NULL,
  `fee` bigint(20) NOT NULL,
  `volume` bigint(20) NOT NULL DEFAULT 0,
  `eventid` varchar(50) NOT NULL,
  `dwtimestamp` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `eventid` (`eventid`),
  KEY `userid_2` (`userid`),
  KEY `orderid` (`orderid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `v_finance_ledger_report_v1` AS SELECT
 1 AS `ledger_id`,
  1 AS `ledger_date`,
  1 AS `orderid`,
  1 AS `order_date`,
  1 AS `dw_orderid`,
  1 AS `dw_order_no`,
  1 AS `order_type`,
  1 AS `order_type_enriched`,
  1 AS `user_type_enriched`,
  1 AS `kr_userid`,
  1 AS `dw_uid`,
  1 AS `dw_accountno`,
  1 AS `asset`,
  1 AS `aclass`,
  1 AS `type`,
  1 AS `trade_type_enriched`,
  1 AS `ledger_amount_shifted`,
  1 AS `cost_shifted`,
  1 AS `volume_shifted`,
  1 AS `ledger_balance_shifted` */;
SET character_set_client = @saved_cs_client;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_fund_test` /*!40100 DEFAULT CHARACTER SET latin1 COLLATE latin1_swedish_ci */;

USE `kraken_fund_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tier_limit` (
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
  `subtype` tinyint(3) unsigned NOT NULL,
  `fsgref` bigint(20) NOT NULL,
  `amount` bigint(20) NOT NULL,
  `fee` bigint(20) NOT NULL,
  `equivamount` bigint(20) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `starttime` timestamp NOT NULL DEFAULT current_timestamp(),
  UNIQUE KEY `aclass` (`aclass`,`asset`,`fsgref`),
  KEY `userid` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_instruments_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */;

USE `kraken_instruments_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `asset_pairs` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(32) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `altname` varchar(32) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `oldname` varchar(32) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `oldaltname` varchar(32) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `base_id` smallint(5) unsigned NOT NULL,
  `quote_id` smallint(5) unsigned NOT NULL,
  `lot_id` smallint(5) unsigned NOT NULL,
  `fee_maker_id` smallint(5) unsigned DEFAULT NULL,
  `fee_taker_id` smallint(5) unsigned DEFAULT NULL,
  `display` tinyint(3) unsigned NOT NULL,
  `decimals` tinyint(3) unsigned NOT NULL,
  `status` tinyint(3) unsigned NOT NULL,
  `market_protect` int(11) DEFAULT NULL,
  `max_leverage_sell` tinyint(3) unsigned DEFAULT NULL,
  `max_leverage_buy` tinyint(3) unsigned DEFAULT NULL,
  `subclass` tinyint(3) unsigned NOT NULL,
  `country_restricted` text CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `launch_time` datetime NOT NULL,
  `trade_volume_percentage` bigint(20) unsigned DEFAULT NULL,
  `cost_decimals` tinyint(3) unsigned DEFAULT NULL,
  `long_position_limit` bigint(20) unsigned DEFAULT NULL,
  `short_position_limit` bigint(20) unsigned DEFAULT NULL,
  `market` varchar(16) DEFAULT NULL,
  `tick_size` varchar(64) NOT NULL,
  `margin_status` tinyint(3) unsigned DEFAULT NULL,
  `launch_fallback_price` varchar(64) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `oldname` (`oldname`),
  UNIQUE KEY `oldaltname` (`oldaltname`),
  KEY `asset_pairs_name` (`name`),
  KEY `asset_pairs_altname` (`altname`),
  KEY `asset_pairs_oldname` (`oldname`),
  KEY `asset_pairs_oldaltname` (`oldaltname`)
) ENGINE=InnoDB AUTO_INCREMENT=21002 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `assets` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(32) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `altname` varchar(32) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `rate_display` tinyint(3) unsigned NOT NULL,
  `display` tinyint(3) unsigned NOT NULL,
  `decimals` tinyint(3) unsigned NOT NULL,
  `f_decimals` tinyint(3) unsigned NOT NULL,
  `min_lot` bigint(20) unsigned NOT NULL,
  `status` tinyint(3) unsigned NOT NULL,
  `reserve` tinyint(1) NOT NULL,
  `funding_country_restriction` text CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `subclass` tinyint(3) unsigned NOT NULL,
  `equity_currency` bigint(20) unsigned NOT NULL DEFAULT 0,
  `launch_time` datetime NOT NULL,
  `peg` smallint(5) unsigned DEFAULT NULL,
  `symbol` varchar(16) DEFAULT NULL,
  `transferable` tinyint(1) DEFAULT NULL,
  `trading_country_restriction` text CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `kmmp_equity_currency` bigint(20) unsigned DEFAULT NULL,
  `reserve_volume` bigint(20) unsigned DEFAULT NULL,
  `allowance_volume` bigint(20) unsigned DEFAULT NULL,
  `open_rate` bigint(20) unsigned DEFAULT NULL,
  `close_rate` bigint(20) unsigned DEFAULT NULL,
  `rollover_rate` bigint(20) unsigned DEFAULT NULL,
  `margin_period` smallint(5) unsigned DEFAULT NULL,
  `margin_risk_tier1` bigint(20) unsigned DEFAULT NULL,
  `margin_risk_tier2` bigint(20) unsigned DEFAULT NULL,
  `margin_risk_tier3` bigint(20) unsigned DEFAULT NULL,
  `market` varchar(16) DEFAULT NULL,
  `color_code` varchar(6) DEFAULT NULL,
  `cost_min` bigint(20) unsigned DEFAULT NULL,
  `english_name` varchar(256) DEFAULT NULL,
  `consumer_precision` smallint(5) unsigned DEFAULT NULL,
  `risk_controls_initial_margin` bigint(20) unsigned DEFAULT NULL,
  `risk_controls_maintenance_margin` bigint(20) unsigned DEFAULT NULL,
  `risk_controls_equity_discount` bigint(20) unsigned DEFAULT NULL,
  `risk_controls_liquidation_margin` bigint(20) unsigned DEFAULT NULL,
  `risk_controls_open_rate` bigint(20) unsigned DEFAULT NULL,
  `risk_controls_close_rate` bigint(20) unsigned DEFAULT NULL,
  `risk_controls_rollover_rate` bigint(20) unsigned DEFAULT NULL,
  `categories` varchar(256) DEFAULT NULL,
  `risk_controls_apr` bigint(20) unsigned DEFAULT NULL,
  `stablecoin_reference_asset` smallint(5) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `altname` (`altname`),
  KEY `assets_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=22004 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `earn_strategies` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `lock_type` tinyint(3) unsigned NOT NULL,
  `lock_type_payout_frequency` bigint(20) unsigned DEFAULT NULL,
  `lock_type_bonding_period` bigint(20) unsigned DEFAULT NULL,
  `lock_type_bonding_rewards` tinyint(1) DEFAULT NULL,
  `lock_type_unbonding_period` bigint(20) unsigned DEFAULT NULL,
  `lock_type_unbonding_rewards` tinyint(1) DEFAULT NULL,
  `lock_type_premature_deallocation_fee` bigint(20) DEFAULT NULL,
  `lock_type_duration` bigint(20) unsigned DEFAULT NULL,
  `reward_source` varchar(64) NOT NULL,
  `asset_id` smallint(5) unsigned NOT NULL,
  `access_requirements` varchar(1024) DEFAULT NULL,
  `reward_asset` tinyint(3) unsigned NOT NULL,
  `reward_asset_asset_id` smallint(5) unsigned DEFAULT NULL,
  `fixed_apr` bigint(20) DEFAULT NULL,
  `apr_estimate_low` bigint(20) DEFAULT NULL,
  `apr_estimate_high` bigint(20) DEFAULT NULL,
  `user_cap_high` bigint(20) DEFAULT NULL,
  `user_cap_low` bigint(20) DEFAULT NULL,
  `user_cap_scale` tinyint(3) unsigned DEFAULT NULL,
  `total_cap_high` bigint(20) DEFAULT NULL,
  `total_cap_low` bigint(20) DEFAULT NULL,
  `total_cap_scale` tinyint(3) unsigned DEFAULT NULL,
  `deallocation_fee` bigint(20) NOT NULL,
  `allocation_fee` bigint(20) NOT NULL,
  `commit_percentage` bigint(20) DEFAULT NULL,
  `auto_compound` tinyint(3) unsigned NOT NULL,
  `auto_compound_optional` tinyint(1) DEFAULT NULL,
  `last_update` datetime NOT NULL,
  `launch_time` datetime NOT NULL,
  `status` tinyint(3) unsigned NOT NULL,
  `name` varchar(128) NOT NULL,
  `user_min_allocation_high` bigint(20) DEFAULT NULL,
  `user_min_allocation_low` bigint(20) DEFAULT NULL,
  `user_min_allocation_scale` tinyint(3) unsigned DEFAULT NULL,
  `lock_type_allow_unbonding_cancellation` tinyint(1) DEFAULT NULL,
  `lock_type_premature_deallocation_cap_high` bigint(20) DEFAULT NULL,
  `lock_type_premature_deallocation_cap_low` bigint(20) DEFAULT NULL,
  `lock_type_premature_deallocation_cap_scale` tinyint(3) unsigned DEFAULT NULL,
  `yield_source` tinyint(3) unsigned NOT NULL,
  `rewards_fee_structure` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `lock_type_grace_period_allocation` bigint(20) unsigned DEFAULT NULL,
  `lock_type_grace_period_deallocation` bigint(20) unsigned DEFAULT NULL,
  `access_requirements_accredited_investor_required` tinyint(1) NOT NULL,
  `lock_type_exit_queue_period` bigint(20) unsigned DEFAULT NULL,
  `can_allocate` tinyint(1) NOT NULL,
  `can_deallocate` tinyint(1) NOT NULL,
  `generate_rewards` tinyint(1) NOT NULL,
  `lock_type_bonding_period_variable` tinyint(1) DEFAULT NULL,
  `lock_type_unbonding_period_variable` tinyint(1) DEFAULT NULL,
  `terms_of_service` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=167 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `equities` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(64) NOT NULL,
  `altname` varchar(128) NOT NULL,
  `decimals` smallint(5) unsigned NOT NULL,
  `display` smallint(5) unsigned NOT NULL,
  `min_lot` bigint(20) unsigned DEFAULT NULL,
  `status` smallint(5) unsigned NOT NULL,
  `subclass` smallint(6) NOT NULL,
  `launch_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `equity_pairs` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(64) NOT NULL,
  `altname` varchar(64) NOT NULL,
  `base_id` smallint(5) unsigned NOT NULL,
  `quote_id` smallint(5) unsigned NOT NULL,
  `lot_id` smallint(5) unsigned NOT NULL,
  `status` smallint(5) unsigned NOT NULL,
  `subclass` smallint(6) NOT NULL,
  `decimals` smallint(5) unsigned NOT NULL,
  `display` smallint(5) unsigned NOT NULL,
  `launch_time` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `fee_schedule` (
  `id` smallint(6) NOT NULL AUTO_INCREMENT,
  `name` varchar(10) DEFAULT NULL,
  `structure` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=1001 DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `last_updated` (
  `tbl` varchar(64) NOT NULL,
  `ts` datetime NOT NULL,
  PRIMARY KEY (`tbl`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `outbox_spot_instrument_registry_s0` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `key` varbinary(255) DEFAULT NULL,
  `payload` blob DEFAULT NULL,
  `headers` blob DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `price_index` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(64) NOT NULL,
  `source` varchar(64) NOT NULL,
  `status` smallint(5) unsigned NOT NULL,
  `priority` smallint(5) unsigned NOT NULL,
  `pair_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `pair_id` (`pair_id`)
) ENGINE=InnoDB AUTO_INCREMENT=114 DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `seen_approval_requests` (
  `id` binary(36) NOT NULL,
  `state` tinyint(4) NOT NULL,
  `created_at` datetime NOT NULL,
  PRIMARY KEY (`id`,`state`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `spot_instrument_reg_idempotency_store` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `approval_id` binary(16) NOT NULL,
  `state` int(11) NOT NULL,
  `expiration` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `approval_id` (`approval_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_kafka_tlog_smv2_test` /*!40100 DEFAULT CHARACTER SET utf8 COLLATE utf8_general_ci */;

USE `kraken_kafka_tlog_smv2_test`;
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
  PRIMARY KEY (`id`),
  KEY `idx_lots_flags` (`flags`),
  KEY `idx_lots_purpose` (`purpose`),
  KEY `idx_lots_userid` (`userid`)
) ENGINE=InnoDB AUTO_INCREMENT=1690280421230833916 DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_main_test` /*!40100 DEFAULT CHARACTER SET latin1 COLLATE latin1_swedish_ci */;

USE `kraken_main_test`;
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
  `secretdata` varbinary(72) NOT NULL DEFAULT '',
  `secretcounter` bigint(20) NOT NULL DEFAULT 0,
  `tradetype` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `tradedata` varbinary(72) NOT NULL DEFAULT '',
  `tradecounter` bigint(20) NOT NULL DEFAULT 0,
  `fundstype` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `fundsdata` varbinary(72) NOT NULL DEFAULT '',
  `fundscounter` bigint(20) NOT NULL DEFAULT 0,
  `otpdata` varbinary(72) NOT NULL DEFAULT '',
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
) ENGINE=InnoDB AUTO_INCREMENT=63485 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `apikeys` (
  `userid` int(10) unsigned NOT NULL,
  `descr` char(32) NOT NULL,
  `apikey` binary(40) NOT NULL,
  `secret` binary(64) NOT NULL,
  `nonce` bigint(20) unsigned NOT NULL DEFAULT 0,
  `noncewindow` bigint(20) unsigned NOT NULL DEFAULT 0,
  `permissions` int(10) unsigned NOT NULL DEFAULT 0,
  `acflags` int(10) unsigned NOT NULL DEFAULT 0,
  `otptype` tinyint(4) NOT NULL DEFAULT 0,
  `otpdata` varbinary(72) NOT NULL DEFAULT '',
  `otpcounter` bigint(20) NOT NULL DEFAULT 0,
  `otplockout` timestamp NOT NULL DEFAULT '1980-01-01 00:00:00',
  `validuntil` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `queryfrom` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `queryto` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `modified` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  PRIMARY KEY (`apikey`),
  UNIQUE KEY `userid` (`userid`,`descr`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `email_queue` (
  `userid` int(10) unsigned NOT NULL,
  `id` int(11) DEFAULT NULL,
  `ecat` varchar(16) NOT NULL,
  `ekey` varchar(32) NOT NULL,
  `eargs` varchar(200) DEFAULT NULL,
  `flags` int(10) unsigned DEFAULT 0,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `expires` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `nextretry` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  UNIQUE KEY `userid` (`userid`,`ecat`,`ekey`,`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_declarations` (
  `userid` int(10) unsigned NOT NULL,
  `declaration_type` tinyint(3) unsigned NOT NULL,
  `user_declaration` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `admin_confirmation` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `user_declaration_date` timestamp NULL DEFAULT NULL,
  `admin_confirmation_date` timestamp NULL DEFAULT NULL,
  `last_check_date` timestamp NULL DEFAULT NULL,
  `next_check_date` timestamp NULL DEFAULT NULL,
  `priority` tinyint(3) unsigned NOT NULL,
  PRIMARY KEY (`userid`,`declaration_type`),
  KEY `declaration_priority` (`priority`,`admin_confirmation`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_pricing_assets_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */;

USE `kraken_pricing_assets_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `assets` (
  `kraken_id` varchar(64) NOT NULL,
  `name` varchar(200) NOT NULL,
  `instrument_service_id` smallint(5) unsigned DEFAULT NULL,
  `coingecko_id` varchar(200) NOT NULL,
  PRIMARY KEY (`kraken_id`),
  UNIQUE KEY `kraken_id` (`kraken_id`),
  UNIQUE KEY `coingecko_id` (`coingecko_id`),
  UNIQUE KEY `instrument_service_id` (`instrument_service_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `outbox_pricing_asset_registry_s0` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `key` varbinary(255) DEFAULT NULL,
  `payload` blob DEFAULT NULL,
  `headers` blob DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=295 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pricing_asset_registry_idempotency_store` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `approval_id` binary(16) NOT NULL,
  `state` int(11) NOT NULL,
  `expiration` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `approval_id` (`approval_id`)
) ENGINE=InnoDB AUTO_INCREMENT=107 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_revenue_booking_test` /*!40100 DEFAULT CHARACTER SET utf8 COLLATE utf8_general_ci */;

USE `kraken_revenue_booking_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `asset_mapping` (
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `delta_limit` float NOT NULL,
  `target_kia` int(11) NOT NULL,
  `enabled` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`aclass`,`asset`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `daily_revenue` (
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `revenue` bigint(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (`aclass`,`asset`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_scheduler_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `kraken_scheduler_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `occurrences` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `scheduled_action_id` bigint(20) unsigned NOT NULL,
  `status` tinyint(3) unsigned NOT NULL,
  `status_reason` tinyint(3) unsigned DEFAULT NULL,
  `status_reason_details` varchar(256) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `updated_at` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `retry_config` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `retries_done` int(10) unsigned DEFAULT 0,
  `deposit_id` varchar(32) DEFAULT NULL,
  `executed_trade_ptl_quote_id_numeric` bigint(20) unsigned DEFAULT NULL,
  `trigger_crypto_deposit_id` varchar(255) DEFAULT NULL,
  `trigger_crypto_deposit_amount` varchar(100) DEFAULT NULL,
  `trigger` tinyint(3) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `occurrences_id_scheduled_action_id` (`id`,`scheduled_action_id`),
  KEY `occurrences_scheduled_action_id` (`scheduled_action_id`),
  KEY `occurrences_status` (`status`),
  KEY `executed_trade_ptl_quote_id_numeric` (`executed_trade_ptl_quote_id_numeric`),
  KEY `trigger_crypto_deposit_id` (`trigger_crypto_deposit_id`)
) ENGINE=InnoDB AUTO_INCREMENT=223479 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `outbox_consumer_scheduler_s0` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `key` varbinary(255) DEFAULT NULL,
  `payload` mediumblob DEFAULT NULL,
  `headers` blob DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=59051 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `scheduled_actions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `user_id` int(10) unsigned NOT NULL,
  `name` varchar(256) NOT NULL,
  `action_ptl_trade_amount` varchar(100) DEFAULT NULL,
  `action_ptl_trade_amount_asset` varchar(32) DEFAULT NULL,
  `action_ptl_trade_quote_asset` varchar(32) DEFAULT NULL,
  `action_ptl_trade_side` tinyint(3) unsigned DEFAULT NULL,
  `trigger_time_initial_occurrence` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `trigger_time_interval` varchar(32) DEFAULT NULL,
  `trigger_time_timezone_offset` smallint(6) DEFAULT NULL,
  `status` tinyint(3) unsigned NOT NULL,
  `status_reason` tinyint(3) unsigned DEFAULT NULL,
  `status_reason_details` varchar(256) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `updated_at` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `create_request_origin` bigint(20) unsigned DEFAULT NULL,
  `funding_method` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `funding_method_email` varchar(320) DEFAULT NULL,
  `funding_method_id` varchar(200) DEFAULT NULL,
  `trigger_price_target_price` varchar(100) DEFAULT NULL,
  `trigger_price_price_condition` tinyint(3) unsigned DEFAULT NULL,
  `trigger_price_base_asset` varchar(32) DEFAULT NULL,
  `trigger_price_quote_asset` varchar(32) DEFAULT NULL,
  `funds_destination` tinyint(3) unsigned NOT NULL,
  `funds_destination_address` varbinary(200) DEFAULT NULL,
  `trigger_crypto_deposit_address` varbinary(100) DEFAULT NULL,
  `action` tinyint(3) unsigned DEFAULT 0,
  `trigger` tinyint(3) unsigned NOT NULL,
  `execution_condition_type` tinyint(3) unsigned DEFAULT NULL,
  `execution_condition_price_base_asset` varchar(32) DEFAULT NULL,
  `execution_condition_price_quote_asset` varchar(32) DEFAULT NULL,
  `execution_condition_price_target_price` varchar(100) DEFAULT NULL,
  `execution_condition_price_price_condition` tinyint(3) unsigned DEFAULT NULL,
  `action_percentage_to_spend` varchar(100) DEFAULT NULL,
  `trigger_price_notifications` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `trigger_price_starting_price` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `scheduled_actions_user_id` (`user_id`),
  KEY `scheduled_actions_amount_asset` (`action_ptl_trade_amount_asset`),
  KEY `scheduled_actions_quote_asset` (`action_ptl_trade_quote_asset`),
  KEY `scheduled_actions_status` (`status`),
  KEY `scheduled_actions_funding_method` (`funding_method_id`,`funding_method`)
) ENGINE=InnoDB AUTO_INCREMENT=184510 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_sm_parameters_test` /*!40100 DEFAULT CHARACTER SET utf8 COLLATE utf8_general_ci */;

USE `kraken_sm_parameters_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `default_parameters` (
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `updated` timestamp NOT NULL DEFAULT current_timestamp(),
  `initial_margin_requirement` int(10) unsigned DEFAULT NULL,
  `maintenance_margin_requirement` int(10) unsigned DEFAULT NULL,
  `equity_discount` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`aclass`,`asset`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `group_parameters` (
  `groupid` int(10) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `updated` timestamp NOT NULL DEFAULT current_timestamp(),
  `initial_margin_requirement` int(10) unsigned DEFAULT NULL,
  `maintenance_margin_requirement` int(10) unsigned DEFAULT NULL,
  `equity_discount` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`groupid`,`aclass`,`asset`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `groups_desc` (
  `groupid` int(10) unsigned NOT NULL,
  `name` varchar(64) NOT NULL,
  `description` mediumtext DEFAULT NULL,
  `updated` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`groupid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_parameters` (
  `userid` int(10) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `updated` timestamp NOT NULL DEFAULT current_timestamp(),
  `initial_margin_requirement` int(10) unsigned DEFAULT NULL,
  `maintenance_margin_requirement` int(10) unsigned DEFAULT NULL,
  `equity_discount` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`userid`,`aclass`,`asset`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `users_group` (
  `userid` int(10) unsigned NOT NULL,
  `groupid` int(10) unsigned NOT NULL,
  `updated` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_smv2` /*!40100 DEFAULT CHARACTER SET latin1 COLLATE latin1_swedish_ci */;

USE `kraken_smv2`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `interest_loans` (
  `userid` int(10) unsigned NOT NULL,
  `loanid` bigint(20) unsigned NOT NULL,
  `last_figuration` bigint(20) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`loanid`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `interest_payments` (
  `bm_txid` bigint(20) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `amount` bigint(20) unsigned NOT NULL,
  `amount_decimals` int(5) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `type` int(10) unsigned NOT NULL,
  `status` int(5) NOT NULL,
  PRIMARY KEY (`bm_txid`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `interest_users` (
  `userid` int(10) unsigned NOT NULL,
  `flags` smallint(5) unsigned NOT NULL DEFAULT 1,
  `interest_last_figuration` bigint(20) unsigned NOT NULL DEFAULT 0,
  `interest_next_figuration` bigint(20) unsigned NOT NULL DEFAULT 0,
  `last_modified` bigint(20) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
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
  `open_txid` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_lots_flags` (`flags`),
  KEY `idx_lots_purpose` (`purpose`),
  KEY `idx_lots_userid` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `lots_pretty_view` AS SELECT
 1 AS `lotid`,
  1 AS `lot_userid`,
  1 AS `lot_asset`,
  1 AS `lot_created_quantity`,
  1 AS `lot_matched_quantity`,
  1 AS `lot_current_quantity`,
  1 AS `lot_flags` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `lots_transactions` (
  `lotid` bigint(20) unsigned NOT NULL,
  `txid` bigint(20) unsigned NOT NULL,
  `matched_quantity` bigint(20) NOT NULL,
  PRIMARY KEY (`lotid`,`txid`),
  KEY `fk_lots_transactions_txid` (`txid`),
  CONSTRAINT `fk_lots_transactions_lotid` FOREIGN KEY (`lotid`) REFERENCES `lots` (`id`),
  CONSTRAINT `fk_lots_transactions_txid` FOREIGN KEY (`txid`) REFERENCES `pnl_transaction_legs` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `lots_transactions_pretty_view` AS SELECT
 1 AS `lotid`,
  1 AS `lot_userid`,
  1 AS `lot_asset`,
  1 AS `lot_created_quantity`,
  1 AS `lot_matched_quantity`,
  1 AS `lot_current_quantity`,
  1 AS `lot_flags`,
  1 AS `txid`,
  1 AS `tx_type`,
  1 AS `tx_client_txid`,
  1 AS `tx_client_executionid`,
  1 AS `leg_type`,
  1 AS `leg_executed_quantity` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `open_lots_pretty_view` AS SELECT
 1 AS `lotid`,
  1 AS `lot_userid`,
  1 AS `lot_asset`,
  1 AS `lot_created_quantity`,
  1 AS `lot_matched_quantity`,
  1 AS `lot_current_quantity`,
  1 AS `lot_flags` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `pnl_source_data_view` AS SELECT
 1 AS `lotid`,
  1 AS `txid`,
  1 AS `matched_quantity`,
  1 AS `userid`,
  1 AS `aclass`,
  1 AS `asset`,
  1 AS `lot_created_quantity`,
  1 AS `lot_matched_quantity`,
  1 AS `lot_flags`,
  1 AS `lot_created_time`,
  1 AS `lot_updated_time`,
  1 AS `is_short`,
  1 AS `is_opening`,
  1 AS `is_closed`,
  1 AS `remaining_quantity`,
  1 AS `tx_type`,
  1 AS `tx_status`,
  1 AS `client_txid`,
  1 AS `client_executionid`,
  1 AS `leg_id`,
  1 AS `leg_type`,
  1 AS `leg_executed_quantity`,
  1 AS `quote_aclass`,
  1 AS `quote_asset`,
  1 AS `exchange_rate` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pnl_transaction_exchange_rates` (
  `txid` bigint(20) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `quote_aclass` tinyint(4) NOT NULL,
  `quote_asset` smallint(5) unsigned NOT NULL,
  `exchange_rate` bigint(20) NOT NULL,
  `exchange_rate_decimals` int(5) NOT NULL,
  KEY `fk_transaction_exchange_rates_txid` (`txid`),
  CONSTRAINT `fk_transaction_exchange_rates_txid` FOREIGN KEY (`txid`) REFERENCES `pnl_transaction_legs` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pnl_transaction_legs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `userid` int(10) unsigned NOT NULL,
  `type` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `tx_type` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `status` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `ref_bucket_id` bigint(20) unsigned NOT NULL,
  `ledger_id` bigint(20) unsigned DEFAULT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `fee` bigint(20) NOT NULL,
  `created_quantity` bigint(20) NOT NULL,
  `executed_quantity` bigint(20) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pnl_users` (
  `userid` int(10) unsigned NOT NULL,
  `pnl_allocation_method` smallint(5) unsigned NOT NULL DEFAULT 1,
  `pnl_flags` smallint(5) unsigned NOT NULL DEFAULT 1,
  `last_modified` bigint(20) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `realized_pnl` (
  `userid` int(10) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `reference_currency` smallint(5) unsigned NOT NULL,
  `from` bigint(20) unsigned NOT NULL,
  `to` bigint(20) unsigned NOT NULL,
  `amount` bigint(20) NOT NULL,
  `amount_decimals` int(5) NOT NULL,
  `purpose` int(5) NOT NULL,
  `category` int(5) NOT NULL,
  PRIMARY KEY (`userid`,`aclass`,`asset`,`reference_currency`,`from`,`purpose`,`category`),
  KEY `fk_realized_pnl_from` (`from`),
  KEY `fk_realized_pnl_to` (`to`),
  CONSTRAINT `fk_realized_pnl_from` FOREIGN KEY (`from`) REFERENCES `pnl_transaction_legs` (`id`),
  CONSTRAINT `fk_realized_pnl_to` FOREIGN KEY (`to`) REFERENCES `pnl_transaction_legs` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `realized_pnl_data_view` AS SELECT
 1 AS `userid`,
  1 AS `aclass`,
  1 AS `asset`,
  1 AS `lotid`,
  1 AS `lot_flags`,
  1 AS `tx_type`,
  1 AS `open_txid`,
  1 AS `close_txid`,
  1 AS `open_client_txid`,
  1 AS `open_executionid`,
  1 AS `open_executed_quantity`,
  1 AS `close_client_txid`,
  1 AS `close_executionid`,
  1 AS `close_executed_quantity`,
  1 AS `open_leg_type`,
  1 AS `close_leg_type`,
  1 AS `close_quantity`,
  1 AS `quote_aclass`,
  1 AS `quote_asset`,
  1 AS `open_exchange_rate`,
  1 AS `close_exchange_rate`,
  1 AS `open_value`,
  1 AS `close_value`,
  1 AS `realized_pnl` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `realized_pnl_pretty_view` AS SELECT
 1 AS `userid`,
  1 AS `aclass`,
  1 AS `asset`,
  1 AS `quote_aclass`,
  1 AS `quote_asset`,
  1 AS `lotid`,
  1 AS `lot_flags`,
  1 AS `close_txid`,
  1 AS `leg_type`,
  1 AS `leg_executed_quantity`,
  1 AS `close_quantity`,
  1 AS `open_exchange_rate`,
  1 AS `close_exchange_rate`,
  1 AS `open_value`,
  1 AS `close_value`,
  1 AS `realized_pnl` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `transactions_pretty_view` AS SELECT
 1 AS `txid`,
  1 AS `tx_type`,
  1 AS `tx_status`,
  1 AS `tx_client_txid`,
  1 AS `tx_client_executionid`,
  1 AS `tx_userid`,
  1 AS `leg_type`,
  1 AS `leg_asset`,
  1 AS `leg_aclass`,
  1 AS `leg_created_quantity`,
  1 AS `leg_executed_quantity` */;
SET character_set_client = @saved_cs_client;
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
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_smv2_db_loader` /*!40100 DEFAULT CHARACTER SET utf8 COLLATE utf8_general_ci */;

USE `kraken_smv2_db_loader`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `accruals` (
  `type` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `userid` int(10) unsigned NOT NULL,
  `assetid` int(10) unsigned NOT NULL,
  `current_quantity` decimal(36,18) NOT NULL,
  `accrued_interests` decimal(36,18) NOT NULL,
  `annual_interest_rate` decimal(36,18) NOT NULL,
  `created_time` datetime DEFAULT current_timestamp(),
  `updated_time` datetime DEFAULT '0000-00-00 00:00:00' ON UPDATE current_timestamp(),
  PRIMARY KEY (`type`,`userid`,`assetid`),
  KEY `fk_accruals_userid` (`userid`),
  KEY `fk_accruals_assetid` (`assetid`),
  CONSTRAINT `fk_accruals_assetid` FOREIGN KEY (`assetid`) REFERENCES `asset_rates` (`assetid`),
  CONSTRAINT `fk_accruals_userid` FOREIGN KEY (`userid`) REFERENCES `user_preferences` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `accruals_grouped_pretty_view` AS SELECT
 1 AS `userid`,
  1 AS `assetid`,
  1 AS `accrued_interests` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `accruals_pretty_view` AS SELECT
 1 AS `userid`,
  1 AS `assetid`,
  1 AS `accrued_interests` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `asset_rates` (
  `assetid` int(10) unsigned NOT NULL,
  `imrr` decimal(36,18) NOT NULL,
  `mmrr` decimal(36,18) NOT NULL,
  `flags` smallint(5) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`assetid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `current_position` (
  `userid` int(10) unsigned NOT NULL,
  `assetid` int(10) unsigned NOT NULL,
  `pxid` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`userid`,`assetid`),
  KEY `fk_current_position_assetid` (`assetid`),
  CONSTRAINT `fk_current_position_assetid` FOREIGN KEY (`assetid`) REFERENCES `asset_rates` (`assetid`),
  CONSTRAINT `fk_current_position_userid` FOREIGN KEY (`userid`) REFERENCES `user_preferences` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `current_position_lots_pretty_view` AS SELECT
 1 AS `lotid`,
  1 AS `lot_pxid`,
  1 AS `lot_userid`,
  1 AS `lot_assetid`,
  1 AS `lot_created_quantity`,
  1 AS `lot_matched_quantity`,
  1 AS `lot_current_quantity`,
  1 AS `lot_flags` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `current_position_pretty_view` AS SELECT
 1 AS `pxid`,
  1 AS `px_userid`,
  1 AS `px_assetid`,
  1 AS `px_current_quantity_long`,
  1 AS `px_current_quantity_short`,
  1 AS `px_current_quantity`,
  1 AS `px_current_reserve`,
  1 AS `px_flags`,
  1 AS `px_number_of_lots`,
  1 AS `accrued_interests` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `lots` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `pxid` bigint(20) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `assetid` int(10) unsigned NOT NULL,
  `created_quantity` decimal(36,18) NOT NULL,
  `matched_quantity` decimal(36,18) NOT NULL DEFAULT 0.000000000000000000,
  `flags` smallint(5) unsigned NOT NULL,
  `created_time` datetime DEFAULT current_timestamp(),
  `updated_time` datetime DEFAULT '0000-00-00 00:00:00' ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_lots_userid` (`userid`),
  KEY `idx_lots_pxid_flags` (`pxid`,`flags`),
  CONSTRAINT `fk_lots_pxid` FOREIGN KEY (`pxid`) REFERENCES `positions` (`id`),
  CONSTRAINT `fk_lots_userid` FOREIGN KEY (`userid`) REFERENCES `user_preferences` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `lots_pretty_view` AS SELECT
 1 AS `lotid`,
  1 AS `lot_pxid`,
  1 AS `lot_userid`,
  1 AS `lot_assetid`,
  1 AS `lot_created_quantity`,
  1 AS `lot_matched_quantity`,
  1 AS `lot_current_quantity`,
  1 AS `lot_flags` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `lots_transactions` (
  `lotid` bigint(20) unsigned NOT NULL,
  `txid` bigint(20) unsigned NOT NULL,
  `pxid` bigint(20) unsigned NOT NULL,
  `matched_quantity` decimal(36,18) NOT NULL,
  PRIMARY KEY (`lotid`,`txid`),
  KEY `fk_lots_transactions_txid` (`txid`),
  KEY `fk_lots_transactions_pxid` (`pxid`),
  CONSTRAINT `fk_lots_transactions_lotid` FOREIGN KEY (`lotid`) REFERENCES `lots` (`id`),
  CONSTRAINT `fk_lots_transactions_pxid` FOREIGN KEY (`pxid`) REFERENCES `positions` (`id`),
  CONSTRAINT `fk_lots_transactions_txid` FOREIGN KEY (`txid`) REFERENCES `transactions` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `lots_transactions_pretty_view` AS SELECT
 1 AS `lotid`,
  1 AS `lot_pxid`,
  1 AS `lot_userid`,
  1 AS `lot_assetid`,
  1 AS `lot_created_quantity`,
  1 AS `lot_matched_quantity`,
  1 AS `lot_current_quantity`,
  1 AS `lot_flags`,
  1 AS `txid`,
  1 AS `tx_type`,
  1 AS `tx_client_txid`,
  1 AS `tx_client_executionid`,
  1 AS `leg`,
  1 AS `leg_orderid`,
  1 AS `leg_executed_quantity` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `open_lots_pretty_view` AS SELECT
 1 AS `lotid`,
  1 AS `lot_pxid`,
  1 AS `lot_userid`,
  1 AS `lot_assetid`,
  1 AS `lot_created_quantity`,
  1 AS `lot_matched_quantity`,
  1 AS `lot_current_quantity`,
  1 AS `lot_flags` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `orders` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `type` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `status` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `client_txid` bigint(20) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `assetid` int(10) unsigned NOT NULL,
  `created_quantity` decimal(36,18) NOT NULL,
  `executed_quantity` decimal(36,18) DEFAULT 0.000000000000000000,
  `created_time` datetime DEFAULT current_timestamp(),
  `updated_time` datetime DEFAULT '0000-00-00 00:00:00' ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uc_orders_client_txid_user` (`client_txid`,`userid`,`type`),
  KEY `fk_orders_userid` (`userid`),
  KEY `fk_orders_assetid` (`assetid`),
  CONSTRAINT `fk_orders_assetid` FOREIGN KEY (`assetid`) REFERENCES `asset_rates` (`assetid`),
  CONSTRAINT `fk_orders_userid` FOREIGN KEY (`userid`) REFERENCES `user_preferences` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `orders_pretty_view` AS SELECT
 1 AS `orderid`,
  1 AS `client_txid`,
  1 AS `userid`,
  1 AS `assetid`,
  1 AS `order_type`,
  1 AS `order_status`,
  1 AS `order_quantity`,
  1 AS `executed_quantity` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `orders_transactions_pretty_view` AS SELECT
 1 AS `userid`,
  1 AS `assetid`,
  1 AS `txid`,
  1 AS `order_status`,
  1 AS `tx_status`,
  1 AS `order_type`,
  1 AS `order_quantity`,
  1 AS `leg`,
  1 AS `leg_created_quantity`,
  1 AS `leg_executed_quantity` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `pnl_source_data_view` AS SELECT
 1 AS `lotid`,
  1 AS `txid`,
  1 AS `pxid`,
  1 AS `matched_quantity`,
  1 AS `matched_time`,
  1 AS `userid`,
  1 AS `assetid`,
  1 AS `lot_created_quantity`,
  1 AS `lot_matched_quantity`,
  1 AS `lot_flags`,
  1 AS `lot_created_time`,
  1 AS `lot_updated_time`,
  1 AS `is_short`,
  1 AS `is_opening`,
  1 AS `is_closed`,
  1 AS `remaining_quantity`,
  1 AS `tx_type`,
  1 AS `tx_status`,
  1 AS `client_txid`,
  1 AS `client_executionid`,
  1 AS `leg_id`,
  1 AS `leg_type`,
  1 AS `orderid`,
  1 AS `leg_executed_quantity`,
  1 AS `quote_assetid`,
  1 AS `exchange_rate` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `positions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `userid` int(10) unsigned NOT NULL,
  `assetid` int(10) unsigned NOT NULL,
  `current_quantity_long` decimal(36,18) NOT NULL DEFAULT 0.000000000000000000,
  `current_quantity_short` decimal(36,18) NOT NULL DEFAULT 0.000000000000000000,
  `flags` smallint(5) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_positions_user_asset_flags` (`userid`,`assetid`,`flags`),
  KEY `fk_positions_assetid` (`assetid`),
  CONSTRAINT `fk_positions_assetid` FOREIGN KEY (`assetid`) REFERENCES `asset_rates` (`assetid`),
  CONSTRAINT `fk_positions_userid` FOREIGN KEY (`userid`) REFERENCES `user_preferences` (`userid`)
) ENGINE=InnoDB AUTO_INCREMENT=365454 DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `realized_pnl_data_view` AS SELECT
 1 AS `userid`,
  1 AS `assetid`,
  1 AS `lotid`,
  1 AS `lot_flags`,
  1 AS `open_txid`,
  1 AS `close_txid`,
  1 AS `open_client_txid`,
  1 AS `open_executionid`,
  1 AS `open_executed_quantity`,
  1 AS `close_client_txid`,
  1 AS `close_executionid`,
  1 AS `close_executed_quantity`,
  1 AS `open_leg_type`,
  1 AS `close_leg_type`,
  1 AS `open_time`,
  1 AS `close_time`,
  1 AS `close_quantity`,
  1 AS `quote_assetid`,
  1 AS `open_exchange_rate`,
  1 AS `close_exchange_rate`,
  1 AS `open_value`,
  1 AS `close_value`,
  1 AS `realized_pnl` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `realized_pnl_pretty_view` AS SELECT
 1 AS `userid`,
  1 AS `assetid`,
  1 AS `quote_assetid`,
  1 AS `lotid`,
  1 AS `lot_flags`,
  1 AS `close_txid`,
  1 AS `leg`,
  1 AS `leg_executed_quantity`,
  1 AS `close_quantity`,
  1 AS `open_exchange_rate`,
  1 AS `close_exchange_rate`,
  1 AS `open_value`,
  1 AS `close_value`,
  1 AS `realized_pnl` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `recent_exchange_rates_data_view` AS SELECT
 1 AS `id`,
  1 AS `assetid`,
  1 AS `quote_assetid`,
  1 AS `exchange_rate` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `transaction_exchange_rates` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `txid` bigint(20) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `assetid` int(10) unsigned NOT NULL,
  `quote_assetid` int(10) unsigned NOT NULL,
  `exchange_rate` decimal(36,18) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_transaction_exchange_rates_userid` (`userid`),
  KEY `fk_transaction_exchange_rates_txid` (`txid`),
  CONSTRAINT `fk_transaction_exchange_rates_txid` FOREIGN KEY (`txid`) REFERENCES `transactions` (`id`),
  CONSTRAINT `fk_transaction_exchange_rates_userid` FOREIGN KEY (`userid`) REFERENCES `user_preferences` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `transaction_legs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `type` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `txid` bigint(20) unsigned DEFAULT NULL,
  `orderid` bigint(20) unsigned NOT NULL,
  `assetid` int(10) unsigned NOT NULL,
  `created_quantity` decimal(36,18) NOT NULL,
  `executed_quantity` decimal(36,18) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_transaction_legs_txid` (`txid`),
  KEY `fk_transaction_legs_orderid` (`orderid`),
  KEY `fk_transaction_legs_assetid` (`assetid`),
  CONSTRAINT `fk_transaction_legs_assetid` FOREIGN KEY (`assetid`) REFERENCES `asset_rates` (`assetid`),
  CONSTRAINT `fk_transaction_legs_orderid` FOREIGN KEY (`orderid`) REFERENCES `orders` (`id`),
  CONSTRAINT `fk_transaction_legs_txid` FOREIGN KEY (`txid`) REFERENCES `transactions` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `transactions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `type` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `status` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `client_txid` bigint(20) unsigned NOT NULL,
  `client_executionid` bigint(20) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `created_time` datetime DEFAULT current_timestamp(),
  `updated_time` datetime DEFAULT '0000-00-00 00:00:00' ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `fk_transactions_userid` (`userid`),
  KEY `idx_transactions_client_user` (`client_txid`,`client_executionid`,`userid`,`status`),
  CONSTRAINT `fk_transactions_userid` FOREIGN KEY (`userid`) REFERENCES `user_preferences` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `transactions_pretty_view` AS SELECT
 1 AS `txid`,
  1 AS `tx_type`,
  1 AS `tx_status`,
  1 AS `tx_client_txid`,
  1 AS `tx_client_executionid`,
  1 AS `tx_userid`,
  1 AS `leg`,
  1 AS `leg_orderid`,
  1 AS `leg_assetid`,
  1 AS `leg_created_quantity`,
  1 AS `leg_executed_quantity` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `unrealized_pnl_data_view` AS SELECT
 1 AS `userid`,
  1 AS `assetid`,
  1 AS `lotid`,
  1 AS `lot_flags`,
  1 AS `open_txid`,
  1 AS `open_client_txid`,
  1 AS `open_executionid`,
  1 AS `open_executed_quantity`,
  1 AS `open_leg_type`,
  1 AS `open_time`,
  1 AS `remaining_quantity`,
  1 AS `quote_assetid`,
  1 AS `open_exchange_rate`,
  1 AS `current_exchange_rate`,
  1 AS `open_value`,
  1 AS `current_value`,
  1 AS `unrealized_pnl` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `unrealized_pnl_pretty_view` AS SELECT
 1 AS `userid`,
  1 AS `assetid`,
  1 AS `quote_assetid`,
  1 AS `lotid`,
  1 AS `lot_flags`,
  1 AS `open_txid`,
  1 AS `leg`,
  1 AS `leg_executed_quantity`,
  1 AS `remaining_quantity`,
  1 AS `open_exchange_rate`,
  1 AS `current_exchange_rate`,
  1 AS `open_value`,
  1 AS `current_value`,
  1 AS `unrealized_pnl` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_preferences` (
  `userid` int(10) unsigned NOT NULL,
  `quote_assetid` int(10) unsigned NOT NULL,
  `flags` smallint(5) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_smv2_db_loader_test` /*!40100 DEFAULT CHARACTER SET utf8 COLLATE utf8_general_ci */;

USE `kraken_smv2_db_loader_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `asset_rates` (
  `assetid` int(10) unsigned NOT NULL,
  `imrr` decimal(36,18) NOT NULL,
  `mmrr` decimal(36,18) NOT NULL,
  `flags` smallint(5) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`assetid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `balance` (
  `userid` int(10) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `balancehigh` bigint(20) NOT NULL DEFAULT 0,
  `balancelow` bigint(20) NOT NULL DEFAULT 0,
  `decimals` int(5) NOT NULL,
  KEY `fk_balance_userid` (`userid`),
  CONSTRAINT `fk_balance_userid` FOREIGN KEY (`userid`) REFERENCES `user_preferences` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `current_position` (
  `userid` int(10) unsigned NOT NULL,
  `assetid` int(10) unsigned NOT NULL,
  `pxid` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`userid`,`assetid`),
  CONSTRAINT `fk_current_position_userid` FOREIGN KEY (`userid`) REFERENCES `user_preferences` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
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
  PRIMARY KEY (`id`),
  KEY `idx_lots_pxid_flags` (`flags`)
) ENGINE=InnoDB AUTO_INCREMENT=1693493316796770469 DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `lots_pretty_view` AS SELECT
 1 AS `lotid`,
  1 AS `lot_userid`,
  1 AS `lot_asset`,
  1 AS `lot_created_quantity`,
  1 AS `lot_matched_quantity`,
  1 AS `lot_current_quantity`,
  1 AS `lot_flags` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `lots_transactions` (
  `lotid` bigint(20) unsigned NOT NULL,
  `txid` bigint(20) unsigned NOT NULL,
  `matched_quantity` bigint(20) NOT NULL,
  PRIMARY KEY (`lotid`,`txid`),
  KEY `fk_lots_transactions_txid` (`txid`),
  CONSTRAINT `fk_lots_transactions_lotid` FOREIGN KEY (`lotid`) REFERENCES `lots` (`id`),
  CONSTRAINT `fk_lots_transactions_txid` FOREIGN KEY (`txid`) REFERENCES `transactions` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `lots_transactions_pretty_view` AS SELECT
 1 AS `lotid`,
  1 AS `lot_userid`,
  1 AS `lot_asset`,
  1 AS `lot_created_quantity`,
  1 AS `lot_matched_quantity`,
  1 AS `lot_current_quantity`,
  1 AS `lot_flags`,
  1 AS `txid`,
  1 AS `tx_type`,
  1 AS `tx_client_txid`,
  1 AS `tx_client_executionid`,
  1 AS `leg`,
  1 AS `leg_orderid`,
  1 AS `leg_executed_quantity` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `open_lots_pretty_view` AS SELECT
 1 AS `lotid`,
  1 AS `lot_userid`,
  1 AS `lot_asset`,
  1 AS `lot_created_quantity`,
  1 AS `lot_matched_quantity`,
  1 AS `lot_current_quantity`,
  1 AS `lot_flags` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `pnl_source_data_view` AS SELECT
 1 AS `lotid`,
  1 AS `txid`,
  1 AS `matched_quantity`,
  1 AS `matched_time`,
  1 AS `userid`,
  1 AS `aclass`,
  1 AS `asset`,
  1 AS `lot_created_quantity`,
  1 AS `lot_matched_quantity`,
  1 AS `lot_flags`,
  1 AS `lot_created_time`,
  1 AS `lot_updated_time`,
  1 AS `is_short`,
  1 AS `is_opening`,
  1 AS `is_closed`,
  1 AS `remaining_quantity`,
  1 AS `tx_type`,
  1 AS `tx_status`,
  1 AS `client_txid`,
  1 AS `client_executionid`,
  1 AS `leg_id`,
  1 AS `leg_type`,
  1 AS `orderid`,
  1 AS `leg_executed_quantity`,
  1 AS `quote_aclass`,
  1 AS `quote_asset`,
  1 AS `exchange_rate` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `positions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `userid` int(10) unsigned NOT NULL,
  `assetid` int(10) unsigned NOT NULL,
  `current_quantity_long` bigint(20) NOT NULL DEFAULT 0,
  `current_quantity_short` bigint(20) NOT NULL DEFAULT 0,
  `flags` smallint(5) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `fk_positions_userid` (`userid`),
  CONSTRAINT `fk_positions_userid` FOREIGN KEY (`userid`) REFERENCES `user_preferences` (`userid`)
) ENGINE=InnoDB AUTO_INCREMENT=97 DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `realized_pnl_data_view` AS SELECT
 1 AS `userid`,
  1 AS `aclass`,
  1 AS `asset`,
  1 AS `lotid`,
  1 AS `lot_flags`,
  1 AS `open_txid`,
  1 AS `close_txid`,
  1 AS `open_client_txid`,
  1 AS `open_executionid`,
  1 AS `open_executed_quantity`,
  1 AS `close_client_txid`,
  1 AS `close_executionid`,
  1 AS `close_executed_quantity`,
  1 AS `open_leg_type`,
  1 AS `close_leg_type`,
  1 AS `open_time`,
  1 AS `close_time`,
  1 AS `close_quantity`,
  1 AS `quote_aclass`,
  1 AS `quote_asset`,
  1 AS `open_exchange_rate`,
  1 AS `close_exchange_rate`,
  1 AS `open_value`,
  1 AS `close_value`,
  1 AS `realized_pnl` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `realized_pnl_pretty_view` AS SELECT
 1 AS `userid`,
  1 AS `aclass`,
  1 AS `asset`,
  1 AS `quote_aclass`,
  1 AS `quote_asset`,
  1 AS `lotid`,
  1 AS `lot_flags`,
  1 AS `close_txid`,
  1 AS `leg`,
  1 AS `leg_executed_quantity`,
  1 AS `close_quantity`,
  1 AS `open_exchange_rate`,
  1 AS `close_exchange_rate`,
  1 AS `open_value`,
  1 AS `close_value`,
  1 AS `realized_pnl` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `transaction_exchange_rates` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `txid` bigint(20) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `quote_aclass` tinyint(4) NOT NULL,
  `quote_asset` smallint(5) unsigned NOT NULL,
  `exchange_rate` bigint(20) NOT NULL,
  `exchange_rate_decimals` int(5) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_transaction_exchange_rates_txid` (`txid`),
  CONSTRAINT `fk_transaction_exchange_rates_txid` FOREIGN KEY (`txid`) REFERENCES `transactions` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=570454 DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `transaction_legs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `type` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `txid` bigint(20) unsigned DEFAULT NULL,
  `orderid` bigint(20) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `created_quantity` bigint(20) NOT NULL,
  `executed_quantity` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `fk_transaction_legs_txid` (`txid`),
  CONSTRAINT `fk_transaction_legs_txid` FOREIGN KEY (`txid`) REFERENCES `transactions` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=570478 DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `transactions` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `type` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `status` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `client_txid` bigint(20) unsigned NOT NULL,
  `client_executionid` bigint(20) unsigned NOT NULL,
  `ref_bucket_id` bigint(20) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `created_time` datetime DEFAULT current_timestamp(),
  `updated_time` datetime DEFAULT '0000-00-00 00:00:00' ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_transactions_client_user` (`client_txid`,`client_executionid`,`userid`,`status`)
) ENGINE=InnoDB AUTO_INCREMENT=9223372036854775808 DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `transactions_pretty_view` AS SELECT
 1 AS `txid`,
  1 AS `tx_type`,
  1 AS `tx_status`,
  1 AS `tx_client_txid`,
  1 AS `tx_client_executionid`,
  1 AS `tx_userid`,
  1 AS `leg`,
  1 AS `leg_orderid`,
  1 AS `leg_asset`,
  1 AS `leg_aclass`,
  1 AS `leg_created_quantity`,
  1 AS `leg_executed_quantity` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_preferences` (
  `userid` int(10) unsigned NOT NULL,
  `quote_assetid` int(10) unsigned NOT NULL,
  `flags` smallint(5) unsigned NOT NULL DEFAULT 0,
  `status` smallint(5) unsigned NOT NULL DEFAULT 1,
  `lot_allocation_method` smallint(5) unsigned NOT NULL DEFAULT 1,
  PRIMARY KEY (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_processing` (
  `userid` int(10) unsigned NOT NULL,
  `ledgerid` bigint(20) NOT NULL,
  `balance` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_smv2_test` /*!40100 DEFAULT CHARACTER SET latin1 COLLATE latin1_swedish_ci */;

USE `kraken_smv2_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `interest_loans` (
  `userid` int(10) unsigned NOT NULL,
  `loanid` bigint(20) unsigned NOT NULL,
  `last_figuration` bigint(20) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`loanid`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `interest_payments` (
  `bm_txid` bigint(20) unsigned NOT NULL,
  `loanid` bigint(20) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `amount` bigint(20) unsigned NOT NULL,
  `amount_decimals` int(5) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `type` int(10) unsigned NOT NULL,
  `status` int(5) NOT NULL,
  PRIMARY KEY (`bm_txid`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `interest_users` (
  `userid` int(10) unsigned NOT NULL,
  `flags` smallint(5) unsigned NOT NULL DEFAULT 1,
  `interest_last_figuration` bigint(20) unsigned NOT NULL DEFAULT 0,
  `interest_next_figuration` bigint(20) unsigned NOT NULL DEFAULT 0,
  `last_modified` bigint(20) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `liquidation_orders` (
  `liquidationid` bigint(20) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `orderid` bigint(20) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `type` tinyint(3) unsigned NOT NULL,
  `volume` bigint(20) NOT NULL,
  `volume_decimals` int(5) NOT NULL,
  `status` int(5) NOT NULL,
  PRIMARY KEY (`liquidationid`,`userid`,`orderid`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `liquidation_portfolio` (
  `liquidationid` bigint(20) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `prior` tinyint(1) NOT NULL DEFAULT 0,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `volume` bigint(20) NOT NULL,
  `volume_decimals` int(5) NOT NULL,
  `value` bigint(20) NOT NULL,
  `value_decimals` int(5) NOT NULL,
  PRIMARY KEY (`liquidationid`,`userid`,`prior`,`aclass`,`asset`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `liquidation_status` (
  `liquidationid` bigint(20) unsigned NOT NULL,
  `status` int(5) NOT NULL,
  `errorcode` int(5) DEFAULT NULL,
  `errormsg` varchar(254) DEFAULT NULL,
  PRIMARY KEY (`liquidationid`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `liquidation_summary` (
  `liquidationid` bigint(20) NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `status` int(5) NOT NULL,
  `prior_portfolio_valid` tinyint(1) NOT NULL DEFAULT 0,
  `prior_portfolio_equity` bigint(20) NOT NULL DEFAULT 0,
  `prior_portfolio_equity_decimals` int(5) NOT NULL DEFAULT 0,
  `prior_portfolio_value` bigint(20) NOT NULL DEFAULT 0,
  `prior_portfolio_value_decimals` int(5) NOT NULL DEFAULT 0,
  `prior_credit_balance` bigint(20) NOT NULL DEFAULT 0,
  `prior_credit_balance_decimals` int(5) NOT NULL DEFAULT 0,
  `prior_debit_balance` bigint(20) NOT NULL DEFAULT 0,
  `prior_debit_balance_decimals` int(5) NOT NULL DEFAULT 0,
  `prior_long_position` bigint(20) NOT NULL DEFAULT 0,
  `prior_long_position_decimals` int(5) NOT NULL DEFAULT 0,
  `prior_short_position` bigint(20) NOT NULL DEFAULT 0,
  `prior_short_position_decimals` int(5) NOT NULL DEFAULT 0,
  `prior_number_of_positions` int(1) unsigned NOT NULL DEFAULT 0,
  `current_portfolio_valid` tinyint(1) NOT NULL DEFAULT 0,
  `current_portfolio_equity` bigint(20) NOT NULL DEFAULT 0,
  `current_portfolio_equity_decimals` int(5) NOT NULL DEFAULT 0,
  `current_portfolio_value` bigint(20) NOT NULL DEFAULT 0,
  `current_portfolio_value_decimals` int(5) NOT NULL DEFAULT 0,
  `current_credit_balance` bigint(20) NOT NULL DEFAULT 0,
  `current_credit_balance_decimals` int(5) NOT NULL DEFAULT 0,
  `current_debit_balance` bigint(20) NOT NULL DEFAULT 0,
  `current_debit_balance_decimals` int(5) NOT NULL DEFAULT 0,
  `current_long_position` bigint(20) NOT NULL DEFAULT 0,
  `current_long_position_decimals` int(5) NOT NULL DEFAULT 0,
  `current_short_position` bigint(20) NOT NULL DEFAULT 0,
  `current_short_position_decimals` int(5) NOT NULL DEFAULT 0,
  `current_number_of_positions` int(10) unsigned NOT NULL DEFAULT 0,
  `trade_count` int(5) NOT NULL DEFAULT 0,
  PRIMARY KEY (`liquidationid`,`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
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
) ENGINE=InnoDB AUTO_INCREMENT=1715782801965656988 DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `lots_pretty_view` AS SELECT
 1 AS `lotid`,
  1 AS `lot_userid`,
  1 AS `lot_asset`,
  1 AS `lot_created_quantity`,
  1 AS `lot_matched_quantity`,
  1 AS `lot_current_quantity`,
  1 AS `lot_flags` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `lots_transactions` (
  `lotid` bigint(20) unsigned NOT NULL,
  `txid` bigint(20) unsigned NOT NULL,
  `matched_quantity` bigint(20) NOT NULL,
  PRIMARY KEY (`lotid`,`txid`),
  KEY `fk_lots_transactions_txid` (`txid`),
  CONSTRAINT `fk_lots_transactions_lotid` FOREIGN KEY (`lotid`) REFERENCES `lots` (`id`),
  CONSTRAINT `fk_lots_transactions_txid` FOREIGN KEY (`txid`) REFERENCES `pnl_transaction_legs` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `lots_transactions_pretty_view` AS SELECT
 1 AS `lotid`,
  1 AS `lot_userid`,
  1 AS `lot_asset`,
  1 AS `lot_created_quantity`,
  1 AS `lot_matched_quantity`,
  1 AS `lot_current_quantity`,
  1 AS `lot_flags`,
  1 AS `txid`,
  1 AS `tx_type`,
  1 AS `tx_client_txid`,
  1 AS `tx_client_executionid`,
  1 AS `leg_type`,
  1 AS `leg_executed_quantity` */;
SET character_set_client = @saved_cs_client;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `open_lots_pretty_view` AS SELECT
 1 AS `lotid`,
  1 AS `lot_userid`,
  1 AS `lot_asset`,
  1 AS `lot_created_quantity`,
  1 AS `lot_matched_quantity`,
  1 AS `lot_current_quantity`,
  1 AS `lot_flags` */;
SET character_set_client = @saved_cs_client;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pnl_transaction_exchange_rates` (
  `txid` bigint(20) unsigned NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `quote_aclass` tinyint(4) NOT NULL,
  `quote_asset` smallint(5) unsigned NOT NULL,
  `exchange_rate` bigint(20) NOT NULL,
  `exchange_rate_decimals` int(5) NOT NULL,
  KEY `fk_transaction_exchange_rates_txid` (`txid`),
  CONSTRAINT `fk_transaction_exchange_rates_txid` FOREIGN KEY (`txid`) REFERENCES `pnl_transaction_legs` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pnl_transaction_legs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `userid` int(10) unsigned NOT NULL,
  `type` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `tx_type` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `status` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `ref_bucket_id` bigint(20) unsigned NOT NULL,
  `ledger_id` bigint(20) unsigned DEFAULT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `fee` bigint(20) NOT NULL,
  `created_quantity` bigint(20) NOT NULL,
  `executed_quantity` bigint(20) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pnl_users` (
  `userid` int(10) unsigned NOT NULL,
  `pnl_allocation_method` smallint(5) unsigned NOT NULL DEFAULT 1,
  `pnl_flags` smallint(5) unsigned NOT NULL DEFAULT 1,
  `last_modified` bigint(20) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `realized_pnl` (
  `userid` int(10) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `reference_currency` smallint(5) unsigned NOT NULL,
  `from` bigint(20) unsigned NOT NULL,
  `to` bigint(20) unsigned NOT NULL,
  `amount` bigint(20) NOT NULL,
  `amount_decimals` int(5) NOT NULL,
  `purpose` int(5) NOT NULL,
  `category` int(5) NOT NULL,
  PRIMARY KEY (`userid`,`aclass`,`asset`,`reference_currency`,`from`,`purpose`,`category`),
  KEY `fk_realized_pnl_from` (`from`),
  KEY `fk_realized_pnl_to` (`to`),
  CONSTRAINT `fk_realized_pnl_from` FOREIGN KEY (`from`) REFERENCES `pnl_transaction_legs` (`id`),
  CONSTRAINT `fk_realized_pnl_to` FOREIGN KEY (`to`) REFERENCES `pnl_transaction_legs` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `transactions_pretty_view` AS SELECT
 1 AS `txid`,
  1 AS `tx_type`,
  1 AS `tx_status`,
  1 AS `tx_client_txid`,
  1 AS `tx_client_executionid`,
  1 AS `tx_userid`,
  1 AS `leg_type`,
  1 AS `leg_asset`,
  1 AS `leg_aclass`,
  1 AS `leg_created_quantity`,
  1 AS `leg_executed_quantity` */;
SET character_set_client = @saved_cs_client;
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
  PRIMARY KEY (`userid`),
  KEY `last_modified` (`last_modified`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_trade_test` /*!40100 DEFAULT CHARACTER SET latin1 COLLATE latin1_swedish_ci */;

USE `kraken_trade_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `balance` (
  `userid` int(10) unsigned NOT NULL,
  `aclass` tinyint(4) NOT NULL,
  `asset` smallint(5) unsigned NOT NULL,
  `balancehigh` bigint(20) NOT NULL,
  `balancelow` bigint(20) NOT NULL,
  `wallet_type` tinyint(3) unsigned DEFAULT NULL,
  `wallet_id` smallint(5) unsigned DEFAULT NULL,
  `entity` tinyint(3) unsigned DEFAULT NULL,
  UNIQUE KEY `userid` (`userid`,`aclass`,`asset`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cancel_user_orders_at_startup` (
  `userid` int(10) unsigned NOT NULL,
  PRIMARY KEY (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
