
CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kgitlab_cargo_shim` /*!40100 DEFAULT CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci */;

USE `kgitlab_cargo_shim`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `gitlab_pats` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `hashed_fingerprint` char(64) NOT NULL,
  `token` varbinary(255) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `hashed_fingerprint` (`hashed_fingerprint`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_earnings_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `kraken_earnings_test`;
CREATE SEQUENCE `allocation_payout_ledger_sequence` start with 1 minvalue 1 maxvalue 9223372036854775806 increment by 1 cache 1000 nocycle ENGINE=InnoDB;
SELECT SETVAL(`allocation_payout_ledger_sequence`, 1, 0);
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `allocations` (
  `id` bigint(20) unsigned NOT NULL DEFAULT nextval(`kraken_earnings_test`.`allocation_payout_ledger_sequence`),
  `strategy_id` bigint(20) unsigned NOT NULL,
  `user_id` int(10) unsigned NOT NULL,
  `amount_high` bigint(20) DEFAULT NULL,
  `amount_low` bigint(20) DEFAULT NULL,
  `amount_scale` tinyint(3) unsigned DEFAULT NULL,
  `spot_balance_high` bigint(20) DEFAULT NULL,
  `spot_balance_low` bigint(20) DEFAULT NULL,
  `spot_balance_scale` tinyint(3) unsigned DEFAULT NULL,
  `state` tinyint(3) unsigned NOT NULL,
  `bonding_started_at` bigint(20) DEFAULT NULL,
  `unbonding_started_at` bigint(20) DEFAULT NULL,
  `created_at` bigint(20) NOT NULL,
  `updated_at` bigint(20) NOT NULL,
  `auto_compounded_payout` tinyint(1) DEFAULT NULL,
  `bonding_expires_at` bigint(20) DEFAULT NULL,
  `unbonding_expires_at` bigint(20) DEFAULT NULL,
  `cause` tinyint(3) unsigned NOT NULL,
  `internal_strategy_id` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_allocations_user_id_strategy_id` (`user_id`,`strategy_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `strategies` (
  `id` bigint(20) unsigned NOT NULL,
  `asset_id` smallint(5) unsigned NOT NULL,
  `asset_scale` tinyint(3) unsigned NOT NULL,
  `reward_source` int(10) unsigned NOT NULL,
  `reward_asset_id` smallint(5) unsigned DEFAULT NULL,
  `requirements` varchar(1024) DEFAULT NULL,
  `lock_type` enum('flex','bonded','timed','instant') NOT NULL,
  `payout_frequency` bigint(20) unsigned DEFAULT NULL,
  `bonding_period` bigint(20) unsigned DEFAULT NULL,
  `bonding_rewards` tinyint(1) DEFAULT NULL,
  `unbonding_period` bigint(20) unsigned DEFAULT NULL,
  `unbonding_rewards` tinyint(1) DEFAULT NULL,
  `premature_withdrawal_fee` bigint(20) DEFAULT NULL,
  `duration` bigint(20) unsigned DEFAULT NULL,
  `fixed_apr` bigint(20) DEFAULT NULL,
  `estimated_apr_low` bigint(20) DEFAULT NULL,
  `estimated_apr_high` bigint(20) DEFAULT NULL,
  `user_cap_high` bigint(20) DEFAULT NULL,
  `user_cap_low` bigint(20) DEFAULT NULL,
  `total_cap_high` bigint(20) DEFAULT NULL,
  `total_cap_low` bigint(20) DEFAULT NULL,
  `withdrawal_fee` bigint(20) NOT NULL,
  `deposit_fee` bigint(20) NOT NULL,
  `commit_percentage` bigint(20) DEFAULT NULL,
  `auto_compound` tinyint(1) DEFAULT NULL,
  `auto_compound_default` tinyint(1) NOT NULL DEFAULT 0,
  `status` tinyint(3) unsigned NOT NULL,
  `created_at` bigint(20) NOT NULL,
  `updated_at` bigint(20) NOT NULL,
  `name` varchar(128) DEFAULT NULL,
  `user_min_allocation_low` bigint(20) DEFAULT NULL,
  `user_min_allocation_high` bigint(20) DEFAULT NULL,
  `user_min_allocation_scale` tinyint(3) unsigned DEFAULT NULL,
  `yield_source` tinyint(3) unsigned NOT NULL,
  `fee_schedule` varchar(1024) NOT NULL,
  `allow_unbonding_cancellation` tinyint(1) NOT NULL,
  `premature_withdrawal_cap` bigint(20) DEFAULT NULL,
  `grace_period_allocation` bigint(20) NOT NULL,
  `grace_period_deallocation` bigint(20) NOT NULL,
  `strategy_version` bigint(20) unsigned NOT NULL,
  `exit_queue_period` bigint(20) unsigned DEFAULT NULL,
  `accredited_investor_required` tinyint(1) NOT NULL,
  `can_allocate` tinyint(1) NOT NULL,
  `can_deallocate` tinyint(1) NOT NULL,
  `generate_rewards` tinyint(1) NOT NULL,
  `bonding_period_variable` tinyint(1) NOT NULL,
  `unbonding_period_variable` tinyint(1) NOT NULL,
  `tos` varchar(1024) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_strategies_asset_id` (`asset_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `strategies_history` (
  `version_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `valid_until_ns` bigint(20) unsigned NOT NULL,
  `id` bigint(20) unsigned NOT NULL,
  `asset_id` smallint(5) unsigned NOT NULL,
  `asset_scale` tinyint(3) unsigned NOT NULL,
  `reward_source` int(10) unsigned NOT NULL,
  `reward_asset_id` smallint(5) unsigned DEFAULT NULL,
  `requirements` varchar(1024) DEFAULT NULL,
  `lock_type` enum('flex','bonded','timed','instant') NOT NULL,
  `payout_frequency` bigint(20) unsigned DEFAULT NULL,
  `bonding_period` bigint(20) unsigned DEFAULT NULL,
  `bonding_rewards` tinyint(1) DEFAULT NULL,
  `unbonding_period` bigint(20) unsigned DEFAULT NULL,
  `unbonding_rewards` tinyint(1) DEFAULT NULL,
  `premature_withdrawal_fee` bigint(20) DEFAULT NULL,
  `duration` bigint(20) unsigned DEFAULT NULL,
  `fixed_apr` bigint(20) DEFAULT NULL,
  `estimated_apr_low` bigint(20) DEFAULT NULL,
  `estimated_apr_high` bigint(20) DEFAULT NULL,
  `user_cap_high` bigint(20) DEFAULT NULL,
  `user_cap_low` bigint(20) DEFAULT NULL,
  `total_cap_high` bigint(20) DEFAULT NULL,
  `total_cap_low` bigint(20) DEFAULT NULL,
  `withdrawal_fee` bigint(20) NOT NULL,
  `deposit_fee` bigint(20) NOT NULL,
  `commit_percentage` bigint(20) DEFAULT NULL,
  `auto_compound` tinyint(1) DEFAULT NULL,
  `auto_compound_default` tinyint(1) NOT NULL DEFAULT 0,
  `status` tinyint(3) unsigned NOT NULL,
  `created_at` bigint(20) NOT NULL,
  `updated_at` bigint(20) NOT NULL,
  `name` varchar(128) DEFAULT NULL,
  `user_min_allocation_low` bigint(20) DEFAULT NULL,
  `user_min_allocation_high` bigint(20) DEFAULT NULL,
  `user_min_allocation_scale` tinyint(3) unsigned DEFAULT NULL,
  `yield_source` tinyint(3) unsigned NOT NULL,
  `fee_schedule` varchar(1024) NOT NULL,
  `allow_unbonding_cancellation` tinyint(1) NOT NULL,
  `premature_withdrawal_cap` bigint(20) DEFAULT NULL,
  `grace_period_allocation` bigint(20) NOT NULL,
  `grace_period_deallocation` bigint(20) NOT NULL,
  `strategy_version` bigint(20) unsigned NOT NULL,
  `exit_queue_period` bigint(20) unsigned DEFAULT NULL,
  `accredited_investor_required` tinyint(1) NOT NULL,
  `can_allocate` tinyint(1) NOT NULL,
  `can_deallocate` tinyint(1) NOT NULL,
  `generate_rewards` tinyint(1) NOT NULL,
  `bonding_period_variable` tinyint(1) NOT NULL,
  `unbonding_period_variable` tinyint(1) NOT NULL,
  `tos` varchar(1024) DEFAULT NULL,
  PRIMARY KEY (`version_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1994 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_fund_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `kraken_fund_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `deposits_done` (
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
  `holdexpire` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `faclass` tinyint(4) NOT NULL,
  `fasset` smallint(5) unsigned NOT NULL,
  `ifee` bigint(20) NOT NULL,
  `status` int(10) unsigned NOT NULL,
  `held` tinyint(1) DEFAULT NULL,
  PRIMARY KEY (`fsgref`,`asset`,`aclass`),
  KEY `userid` (`userid`),
  KEY `status_flags1` (`status`),
  KEY `flags1_status_uid` (`status`,`userid`),
  KEY `held` (`held`,`userid`),
  KEY `aclass_asset` (`aclass`,`asset`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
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
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `kraken_fund_test`.`deposits_held_created` BEFORE INSERT ON `deposits_done` FOR EACH ROW
SET NEW.held = (NEW.flags & 1) */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ALLOW_INVALID_DATES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `kraken_fund_test`.`deposits_held_updated` BEFORE UPDATE ON `deposits_done` FOR EACH ROW
BEGIN
    SET NEW.held = (NEW.flags & 1);
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `withdrawals_done` (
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
  `faclass` tinyint(3) unsigned NOT NULL,
  `fasset` smallint(5) unsigned NOT NULL,
  `ifee` bigint(20) NOT NULL,
  `status` int(10) unsigned NOT NULL,
  PRIMARY KEY (`fsgref`,`asset`,`aclass`),
  KEY `userid` (`userid`),
  KEY `t_key` (`aclass`,`asset`,`created`),
  KEY `idx_labs` (`userid`,`flags`,`aclass`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_kyt_test` /*!40100 DEFAULT CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci */;

USE `kraken_kyt_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `alerts_poll` (
  `vendor` enum('chainalysis','elliptic','hummingbird') NOT NULL,
  `last_started_at` datetime NOT NULL,
  `poll_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`poll_data`)),
  PRIMARY KEY (`vendor`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `case_backup` (
  `case_token` varchar(24) NOT NULL,
  `case_updated_at` datetime NOT NULL,
  `status` enum('not_processed','skipped','fetch_failed','service_log_failed','success') NOT NULL DEFAULT 'not_processed',
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`case_token`,`case_updated_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cms_alerts_status` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `kraken_alert_id` varchar(128) NOT NULL,
  `created_at` datetime NOT NULL,
  `source` varchar(32) NOT NULL,
  `source_alert_id` varchar(128) NOT NULL,
  `hummingbird_alert_id` varchar(64) DEFAULT NULL,
  `hummingbird_success` tinyint(1) DEFAULT NULL,
  `source_created_at` datetime NOT NULL,
  `status` varchar(32) NOT NULL DEFAULT 'unknown',
  `trace_id` varchar(64) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `kraken_alert_id` (`kraken_alert_id`)
) ENGINE=InnoDB AUTO_INCREMENT=227201 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cms_cases` (
  `token` varchar(24) NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  PRIMARY KEY (`token`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `screening_result` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `vendor` enum('chainalysis','elliptic') NOT NULL,
  `decision` enum('high_risk','low_risk','skipped') NOT NULL,
  `error` varchar(255) DEFAULT NULL,
  `screening_timestamp` datetime DEFAULT NULL,
  `next_recovery_attempt` datetime DEFAULT NULL,
  `recovery_attempts_count` int(10) unsigned NOT NULL DEFAULT 0,
  `transfer_info_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `screening_result_uc` (`vendor`,`transfer_info_id`),
  KEY `screening_result_decision_idx` (`decision`),
  KEY `screening_result_next_recovery_attempt_idx` (`next_recovery_attempt`),
  KEY `screening_result_vendor_idx` (`vendor`)
) ENGINE=InnoDB AUTO_INCREMENT=7636 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `transfer_info` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `direction` enum('deposit','withdrawal') NOT NULL,
  `asset_id` int(10) unsigned NOT NULL,
  `asset_class` int(10) unsigned NOT NULL,
  `fsg_reference` bigint(20) NOT NULL,
  `transaction_hash` varchar(128) NOT NULL,
  `output_address` varchar(255) DEFAULT NULL,
  `vout` varchar(255) DEFAULT NULL,
  `user_id` int(10) unsigned NOT NULL,
  `network_name` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `transfer_info_unique` (`direction`,`asset_id`,`asset_class`,`fsg_reference`,`transaction_hash`),
  KEY `transfer_info_spec_idx` (`direction`),
  KEY `transfer_info_user_id_idx` (`user_id`),
  KEY `transfer_info_addresses` (`transaction_hash`,`output_address`)
) ENGINE=InnoDB AUTO_INCREMENT=36269 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_portfolio_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */;

USE `kraken_portfolio_test`;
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
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tasks` (
  `id` bigint(20) NOT NULL,
  `job_id` int(10) unsigned NOT NULL,
  `status` tinyint(3) unsigned NOT NULL,
  `ref_id` bigint(20) unsigned NOT NULL,
  `trace_id` varchar(64) DEFAULT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `started` timestamp NULL DEFAULT NULL,
  `completed` timestamp NULL DEFAULT NULL,
  `suspended` timestamp NULL DEFAULT NULL,
  `failed` timestamp NULL DEFAULT NULL,
  `cooldown` timestamp NOT NULL DEFAULT '2000-01-01 00:00:00',
  `parameters` text DEFAULT NULL,
  `state` text DEFAULT NULL,
  `retry_count` int(10) unsigned NOT NULL DEFAULT 0,
  `error_code` int(10) unsigned DEFAULT NULL,
  `error` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_refid` (`ref_id`),
  KEY `idx_trace_id` (`trace_id`),
  KEY `idx_status` (`status`),
  KEY `ids_cooldown` (`cooldown`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_ptl_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `kraken_ptl_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `accepted_quotes` (
  `accepted_quote_id` bigint(20) NOT NULL AUTO_INCREMENT,
  `quote_id` bigint(20) NOT NULL,
  `external_id` varchar(45) DEFAULT NULL,
  `timestamp` timestamp(6) NOT NULL DEFAULT current_timestamp(6) ON UPDATE current_timestamp(6),
  `user_id` bigint(20) NOT NULL,
  `amount_currency_id` int(11) NOT NULL,
  `amount_precision` int(11) NOT NULL,
  `quote_currency_id` int(11) NOT NULL,
  `quote_precision` int(11) NOT NULL,
  `amount` decimal(24,12) NOT NULL,
  `operation_id` int(11) NOT NULL,
  `unit_price` decimal(32,16) NOT NULL,
  `market_price` decimal(24,12) NOT NULL,
  `market_price_acceptance` decimal(24,12) DEFAULT NULL,
  `market_price_execution` decimal(24,12) DEFAULT NULL,
  `subtotal` decimal(24,12) NOT NULL,
  `fee` decimal(24,12) NOT NULL,
  `total` decimal(24,12) NOT NULL,
  `spread_percent` decimal(24,12) NOT NULL,
  `fee_percent` decimal(24,12) NOT NULL,
  `flat_fee` decimal(24,12) DEFAULT NULL,
  `expire_time` timestamp NOT NULL DEFAULT current_timestamp(),
  `expire_vol_min` decimal(24,12) NOT NULL,
  `expire_vol_max` decimal(24,12) NOT NULL,
  `accept_volume` decimal(24,12) DEFAULT NULL,
  `accept_time` timestamp(6) NOT NULL DEFAULT '0000-00-00 00:00:00.000000',
  `cancel_time` timestamp(6) NULL DEFAULT NULL,
  `external_id_new` bigint(20) DEFAULT NULL,
  `funding_type_id` int(10) unsigned NOT NULL DEFAULT 1000,
  `instance_id` int(11) NOT NULL DEFAULT 0,
  `error_id` smallint(5) unsigned DEFAULT NULL,
  `first_complete_poll_time` timestamp(6) NULL DEFAULT NULL,
  `origin` bigint(20) unsigned DEFAULT NULL,
  `slippage` decimal(24,12) NOT NULL DEFAULT 0.000000000000,
  `debit_fee` decimal(24,12) DEFAULT NULL,
  `synthetic_currency_id` int(11) DEFAULT NULL,
  `synthetic_precision` int(11) DEFAULT NULL,
  `synthetic_base_subtotal` decimal(24,12) DEFAULT NULL,
  `synthetic_subtotal` decimal(24,12) DEFAULT NULL,
  `synthetic_fee` decimal(24,12) DEFAULT NULL,
  `synthetic_total` decimal(24,12) DEFAULT NULL,
  `synthetic_spread_percent` decimal(24,12) DEFAULT NULL,
  `synthetic_fee_percent` decimal(24,12) DEFAULT NULL,
  `synthetic_flat_fee` decimal(24,12) DEFAULT NULL,
  `debit_fee_currency_id` int(11) DEFAULT NULL,
  `display_currency_id` int(11) DEFAULT NULL,
  `display_subtotal` decimal(24,12) DEFAULT NULL,
  `display_fee` decimal(24,12) DEFAULT NULL,
  `display_unit_price` decimal(32,16) DEFAULT NULL,
  `display_spend` decimal(24,12) DEFAULT NULL,
  `display_receive` decimal(24,12) DEFAULT NULL,
  `deposit_status_id` int(11) DEFAULT NULL,
  `funding_fee` decimal(24,12) DEFAULT NULL,
  `display_funding_fee` decimal(24,12) DEFAULT NULL,
  `display_total_fee` decimal(24,12) DEFAULT NULL,
  `display_deposit` decimal(24,12) DEFAULT NULL,
  `raw_spread` decimal(24,12) DEFAULT NULL,
  `deposit_id` varchar(32) DEFAULT NULL,
  `fee_origin_id` smallint(6) DEFAULT NULL,
  `execution_strategy` smallint(6) DEFAULT NULL,
  `ref_id` bigint(20) DEFAULT NULL,
  `ref_id_type` tinyint(3) unsigned DEFAULT NULL,
  PRIMARY KEY (`accepted_quote_id`),
  KEY `accepted_quote_userid_idx` (`user_id`),
  KEY `accepted_quote_quoteid_idx` (`quote_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1714636534831703025 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `bulk_quote_amounts` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `bulk_quote_id` bigint(20) NOT NULL,
  `amount` decimal(24,12) NOT NULL,
  `amount_currency_id` int(11) NOT NULL,
  `amount_precision` int(11) NOT NULL,
  `fee` decimal(24,12) DEFAULT NULL,
  `subtotal` decimal(24,12) DEFAULT NULL,
  `side` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `bulk_quote_amounts_quote_id_idx` (`bulk_quote_id`)
) ENGINE=InnoDB AUTO_INCREMENT=297 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `bulk_quotes` (
  `id` bigint(20) NOT NULL,
  `user_id` bigint(20) NOT NULL,
  `request_time` timestamp(6) NOT NULL DEFAULT current_timestamp(6) ON UPDATE current_timestamp(6),
  `quote_currency_id` int(11) DEFAULT NULL,
  `quote_precision` int(11) DEFAULT NULL,
  `operation_id` smallint(6) NOT NULL,
  `subtotal` decimal(24,12) DEFAULT NULL,
  `fee` decimal(24,12) DEFAULT NULL,
  `fee_percent` decimal(24,12) NOT NULL,
  `total` decimal(24,12) DEFAULT NULL,
  `debit_fee` decimal(24,12) DEFAULT NULL,
  `debit_fee_currency_id` int(11) DEFAULT NULL,
  `expire_time` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `accept_time` timestamp(6) NOT NULL DEFAULT '0000-00-00 00:00:00.000000',
  `origin` bigint(20) unsigned DEFAULT NULL,
  `instance_id` int(11) NOT NULL DEFAULT 0,
  `ref_id` bigint(20) DEFAULT NULL,
  `ref_id_type` tinyint(3) unsigned DEFAULT NULL,
  `contains_dust` tinyint(1) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `bulk_quote_userid_idx` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `orders` (
  `order_id` bigint(20) NOT NULL AUTO_INCREMENT,
  `iban_id` varchar(64) DEFAULT NULL,
  `create_time` timestamp(6) NOT NULL DEFAULT current_timestamp(6),
  `commit_time` timestamp(6) NULL DEFAULT NULL,
  `complete_time` timestamp(6) NULL DEFAULT NULL,
  `error_time` timestamp(6) NULL DEFAULT NULL,
  `error_message` text DEFAULT NULL,
  `transfer_id` bigint(20) NOT NULL,
  `user_id` bigint(20) NOT NULL,
  `volume` decimal(24,12) NOT NULL,
  `volume_traded` decimal(24,12) DEFAULT NULL,
  `volume_currency_id` int(11) NOT NULL,
  `price` decimal(24,12) NOT NULL,
  `price_currency_id` int(11) NOT NULL,
  `operation_id` int(11) NOT NULL,
  `quote_id` bigint(64) DEFAULT NULL,
  `iiban_str` varchar(64) DEFAULT NULL,
  `iiban` bigint(20) DEFAULT NULL,
  `accepted_quote_id` bigint(20) DEFAULT NULL,
  `refid` bigint(20) DEFAULT NULL,
  `error_id` smallint(5) unsigned DEFAULT NULL,
  `trades_order_id` bigint(20) DEFAULT NULL,
  `instance_id` int(11) NOT NULL DEFAULT 0,
  `cost_executed` decimal(24,12) DEFAULT NULL,
  `linked_order_id` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`order_id`),
  KEY `orders_userid_idx` (`user_id`),
  KEY `orders_accepted_quote_id_idx` (`accepted_quote_id`),
  KEY `orders_transfer_id_idx` (`transfer_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1714636534842089376 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `transfers` (
  `transfer_id` bigint(20) NOT NULL AUTO_INCREMENT,
  `iban_id` varchar(64) DEFAULT NULL,
  `debit_from_iban` varchar(64) DEFAULT NULL,
  `debit_to_iban` varchar(64) DEFAULT NULL,
  `debit_amount` decimal(24,12) NOT NULL,
  `debit_asset_id` int(11) NOT NULL,
  `credit_from_iban` varchar(64) DEFAULT NULL,
  `credit_to_iban` varchar(64) DEFAULT NULL,
  `credit_amount` decimal(24,12) NOT NULL,
  `credit_asset_id` int(11) NOT NULL,
  `create_time` timestamp(6) NOT NULL DEFAULT current_timestamp(6),
  `commit_time` timestamp(6) NULL DEFAULT NULL,
  `complete_time` timestamp(6) NULL DEFAULT NULL,
  `error_time` timestamp(6) NULL DEFAULT NULL,
  `error_message` text DEFAULT NULL,
  `method` varchar(128) DEFAULT NULL,
  `iiban_str` varchar(64) DEFAULT NULL,
  `iiban` bigint(20) DEFAULT NULL,
  `debit_from_iiban` int(11) DEFAULT NULL,
  `debit_to_iiban` int(11) DEFAULT NULL,
  `credit_from_iiban` int(11) DEFAULT NULL,
  `credit_to_iiban` int(11) DEFAULT NULL,
  `refid` bigint(20) DEFAULT NULL,
  `debit_from_user_id` int(11) DEFAULT NULL,
  `debit_to_user_id` int(11) DEFAULT NULL,
  `credit_from_user_id` int(11) DEFAULT NULL,
  `credit_to_user_id` int(11) DEFAULT NULL,
  `error_id` smallint(5) unsigned DEFAULT NULL,
  `funding_transfer_id` bigint(20) DEFAULT NULL,
  `order_id` bigint(20) DEFAULT NULL,
  `instance_id` int(11) NOT NULL DEFAULT 0,
  `order_id_2` bigint(20) DEFAULT NULL,
  `skip_fsg_notification` tinyint(1) DEFAULT 0,
  `expire_seconds` bigint(20) DEFAULT 240,
  PRIMARY KEY (`transfer_id`),
  UNIQUE KEY `transfers_external_id_unique` (`transfer_id`),
  KEY `transfers_userid_idx` (`transfer_id`)
) ENGINE=InnoDB AUTO_INCREMENT=1714636534842098540 DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_scheduler_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `kraken_scheduler_test`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `occurrences` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `scheduled_action_id` int(10) unsigned NOT NULL,
  `status` tinyint(3) unsigned NOT NULL,
  `status_reason` tinyint(3) unsigned DEFAULT NULL,
  `status_reason_details` varchar(256) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `updated_at` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `retry_config` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `retries_done` int(10) unsigned DEFAULT 0,
  `deposit_id` varchar(32) DEFAULT NULL,
  `executed_trade_ptl_quote_id_numeric` bigint(20) unsigned DEFAULT NULL,
  `executed_trade_ptl_spend_asset` varchar(32) DEFAULT NULL,
  `executed_trade_ptl_spend_amount` varchar(100) DEFAULT NULL,
  `executed_trade_ptl_receive_asset` varchar(32) DEFAULT NULL,
  `executed_trade_ptl_receive_amount` varchar(100) DEFAULT NULL,
  `executed_trade_ptl_fee_asset` varchar(32) DEFAULT NULL,
  `executed_trade_ptl_fee_amount` varchar(100) DEFAULT NULL,
  `trigger_crypto_deposit_id` varchar(255) DEFAULT NULL,
  `trigger_crypto_deposit_amount` varchar(100) DEFAULT NULL,
  `trigger` tinyint(3) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `occurrences_id_scheduled_action_id` (`id`,`scheduled_action_id`),
  KEY `occurrences_scheduled_action_id` (`scheduled_action_id`),
  KEY `occurrences_status` (`status`),
  KEY `executed_trade_ptl_quote_id_numeric` (`executed_trade_ptl_quote_id_numeric`),
  KEY `trigger_crypto_deposit_id` (`trigger_crypto_deposit_id`)
) ENGINE=InnoDB AUTO_INCREMENT=218286 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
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
  PRIMARY KEY (`id`),
  KEY `scheduled_actions_user_id` (`user_id`),
  KEY `scheduled_actions_amount_asset` (`action_ptl_trade_amount_asset`),
  KEY `scheduled_actions_quote_asset` (`action_ptl_trade_quote_asset`),
  KEY `scheduled_actions_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=178632 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `kraken_trade_test` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `kraken_trade_test`;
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
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ALLOW_INVALID_DATES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `kraken_trade_ledger_v2_ins` AFTER INSERT ON `kraken_trade_test`.`ledger` FOR EACH ROW REPLACE INTO `kraken_trade_test`.`ledger_v2` (`id`, `dayofmonth`, `userid`, `flags`, `aclass`, `asset`, `type`, `typeinfo`, `refid`, `refid2`, `amount`, `fee`, `tradevolume`, `balancehigh`, `balancelow`) VALUES (NEW.`id`, dayofmonth(NOW()), NEW.`userid`, NEW.`flags`, NEW.`aclass`, NEW.`asset`, NEW.`type`, NEW.`typeinfo`, NEW.`refid`, NEW.`refid2`, NEW.`amount`, NEW.`fee`, NEW.`tradevolume`, NEW.`balancehigh`, NEW.`balancelow`) */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb3 */ ;
/*!50003 SET character_set_results = utf8mb3 */ ;
/*!50003 SET collation_connection  = utf8mb3_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ALLOW_INVALID_DATES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `kraken_trade_ledger_v2_upd` AFTER UPDATE ON `kraken_trade_test`.`ledger` FOR EACH ROW BEGIN DELETE IGNORE FROM `kraken_trade_test`.`ledger_v2` WHERE !(OLD.`id` <=> NEW.`id`) AND `kraken_trade_test`.`ledger_v2`.`id` <=> OLD.`id`; REPLACE INTO `kraken_trade_test`.`ledger_v2` (`id`, `dayofmonth`, `userid`, `flags`, `aclass`, `asset`, `type`, `typeinfo`, `refid`, `refid2`, `amount`, `fee`, `tradevolume`, `balancehigh`, `balancelow`) VALUES (NEW.`id`, dayofmonth(NOW()), NEW.`userid`, NEW.`flags`, NEW.`aclass`, NEW.`asset`, NEW.`type`, NEW.`typeinfo`, NEW.`refid`, NEW.`refid2`, NEW.`amount`, NEW.`fee`, NEW.`tradevolume`, NEW.`balancehigh`, NEW.`balancelow`); END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `mysql` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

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
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci COMMENT='Replication slave GTID position';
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
  PRIMARY KEY (`help_keyword_id`,`help_topic_id`),
  KEY `help_topic_id` (`help_topic_id`)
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
  `Host` char(255) NOT NULL DEFAULT '',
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
  `Host` char(255) NOT NULL DEFAULT '',
  `User` char(128) NOT NULL DEFAULT '',
  `Proxied_host` char(255) NOT NULL DEFAULT '',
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
  `Host` char(255) NOT NULL DEFAULT '',
  `User` char(128) NOT NULL DEFAULT '',
  `Role` char(128) NOT NULL DEFAULT '',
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

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `percona` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `percona`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dsns` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `parent_id` int(11) DEFAULT NULL,
  `dsn` varchar(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

USE `kgitlab_cargo_shim`;

USE `kraken_earnings_test`;

USE `kraken_fund_test`;

USE `kraken_kyt_test`;

USE `kraken_portfolio_test`;

USE `kraken_ptl_test`;

USE `kraken_scheduler_test`;

USE `kraken_trade_test`;

USE `mysql`;
/*!50001 DROP VIEW IF EXISTS `user`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`mariadb.sys`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `user` AS select `global_priv`.`Host` AS `Host`,`global_priv`.`User` AS `User`,if(json_value(`global_priv`.`Priv`,'$.plugin') in ('mysql_native_password','mysql_old_password'),ifnull(json_value(`global_priv`.`Priv`,'$.authentication_string'),''),'') AS `Password`,if(json_value(`global_priv`.`Priv`,'$.access') & 1,'Y','N') AS `Select_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 2,'Y','N') AS `Insert_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 4,'Y','N') AS `Update_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 8,'Y','N') AS `Delete_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 16,'Y','N') AS `Create_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 32,'Y','N') AS `Drop_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 64,'Y','N') AS `Reload_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 128,'Y','N') AS `Shutdown_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 256,'Y','N') AS `Process_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 512,'Y','N') AS `File_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 1024,'Y','N') AS `Grant_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 2048,'Y','N') AS `References_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 4096,'Y','N') AS `Index_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 8192,'Y','N') AS `Alter_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 16384,'Y','N') AS `Show_db_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 32768,'Y','N') AS `Super_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 65536,'Y','N') AS `Create_tmp_table_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 131072,'Y','N') AS `Lock_tables_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 262144,'Y','N') AS `Execute_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 524288,'Y','N') AS `Repl_slave_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 1048576,'Y','N') AS `Repl_client_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 2097152,'Y','N') AS `Create_view_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 4194304,'Y','N') AS `Show_view_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 8388608,'Y','N') AS `Create_routine_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 16777216,'Y','N') AS `Alter_routine_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 33554432,'Y','N') AS `Create_user_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 67108864,'Y','N') AS `Event_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 134217728,'Y','N') AS `Trigger_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 268435456,'Y','N') AS `Create_tablespace_priv`,if(json_value(`global_priv`.`Priv`,'$.access') & 536870912,'Y','N') AS `Delete_history_priv`,elt(ifnull(json_value(`global_priv`.`Priv`,'$.ssl_type'),0) + 1,'','ANY','X509','SPECIFIED') AS `ssl_type`,ifnull(json_value(`global_priv`.`Priv`,'$.ssl_cipher'),'') AS `ssl_cipher`,ifnull(json_value(`global_priv`.`Priv`,'$.x509_issuer'),'') AS `x509_issuer`,ifnull(json_value(`global_priv`.`Priv`,'$.x509_subject'),'') AS `x509_subject`,cast(ifnull(json_value(`global_priv`.`Priv`,'$.max_questions'),0) as unsigned) AS `max_questions`,cast(ifnull(json_value(`global_priv`.`Priv`,'$.max_updates'),0) as unsigned) AS `max_updates`,cast(ifnull(json_value(`global_priv`.`Priv`,'$.max_connections'),0) as unsigned) AS `max_connections`,cast(ifnull(json_value(`global_priv`.`Priv`,'$.max_user_connections'),0) as signed) AS `max_user_connections`,ifnull(json_value(`global_priv`.`Priv`,'$.plugin'),'') AS `plugin`,ifnull(json_value(`global_priv`.`Priv`,'$.authentication_string'),'') AS `authentication_string`,if(ifnull(json_value(`global_priv`.`Priv`,'$.password_last_changed'),1) = 0,'Y','N') AS `password_expired`,elt(ifnull(json_value(`global_priv`.`Priv`,'$.is_role'),0) + 1,'N','Y') AS `is_role`,ifnull(json_value(`global_priv`.`Priv`,'$.default_role'),'') AS `default_role`,cast(ifnull(json_value(`global_priv`.`Priv`,'$.max_statement_time'),0.0) as decimal(12,6)) AS `max_statement_time` from `global_priv` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

USE `percona`;
