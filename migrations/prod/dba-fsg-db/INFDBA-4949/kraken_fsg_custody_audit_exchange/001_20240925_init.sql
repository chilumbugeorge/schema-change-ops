-- use CHARACTER set utf8mb4 and COLLATE utf8mb4_unicode_ci 
CREATE DATABASE IF NOT EXISTS kraken_fsg_custody_audit_exchange CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE kraken_fsg_custody_audit_exchange;

CREATE TABLE `AddressBalanceDelta` (
  `id` bigint(20) NOT NULL,
  `snapshot_id` bigint(20) NOT NULL,
  `address` varchar(100) NOT NULL,
  `unique_id` varchar(140) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `amount` decimal(65,0) NOT NULL,
  `type` int(11) NOT NULL,
  `date` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `deposit_id` bigint(20) DEFAULT NULL,
  `withdrawal_id` bigint(20) DEFAULT NULL,
  `internal_date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `amount_notional` varchar(256) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniqueness_key` (`unique_id`,`tx_hash`)
);

CREATE TABLE `AddressBalanceSnapshot` (
  `snapshot_id` bigint(20) NOT NULL,
  `prev_snapshot_id` bigint(20) DEFAULT NULL,
  `block_height` bigint(20) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `address` varchar(100) NOT NULL,
  `network` varchar(16) DEFAULT NULL,
  `asset` varchar(16) DEFAULT NULL,
  `balance` decimal(65,0) NOT NULL,
  `status` int(11) DEFAULT 0,
  `date` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `balance_notional` varchar(256) DEFAULT NULL,
  PRIMARY KEY (`snapshot_id`),
  UNIQUE KEY `uniqueness_index` (`block_height`,`address`,`asset`)
);

CREATE TABLE `AuditLastBlock` (
  `network` varchar(6) NOT NULL,
  `last_height` bigint(20) NOT NULL,
  UNIQUE KEY `uniqueness_key` (`network`)
);

CREATE TABLE `Reconciliation` (
  `id` bigint(20) NOT NULL,
  `asset_id` int(11) NOT NULL,
  `asset_name` varchar(16) NOT NULL,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `modified` timestamp NOT NULL ON UPDATE CURRENT_TIMESTAMP,
  `kraken_amount` decimal(65,0) NOT NULL,
  `external_amount` decimal(65,0) NOT NULL,
  `kraken_date` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `external_date` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `external_id` varchar(200) NOT NULL,
  `kraken_id` bigint(20) NOT NULL,
  `notes` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `type` int(11) NOT NULL,
  `wallet_id` bigint(20) NOT NULL,
  `wallet_address` varchar(100) NOT NULL,
  `funding_rail_type` int(11) NOT NULL,
  `funding_rail_subtype` int(11) NOT NULL,
  `kraken_amount_notional` varchar(256) DEFAULT NULL,
  `external_amount_notional` varchar(256) DEFAULT NULL,
  PRIMARY KEY (`id`)
);

CREATE TABLE `VaultBalanceSnapshot` (
  `snapshot_id` bigint(20) NOT NULL,
  `prev_snapshot_id` bigint(20) DEFAULT NULL,
  `block_height` bigint(20) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `network` varchar(16) DEFAULT NULL,
  `asset` varchar(16) DEFAULT NULL,
  `balance` decimal(65,0) NOT NULL,
  `status` int(11) DEFAULT 0,
  `date` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `balance_notional` varchar(256) DEFAULT NULL,
  PRIMARY KEY (`snapshot_id`),
  UNIQUE KEY `uniqueness_index` (`block_height`,`vault_id`,`asset`)
);

CREATE TABLE `VaultEODBalanceSnapshot` (
  `snapshot_id` bigint(20) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `date` date NOT NULL,
  `network` varchar(16) DEFAULT NULL,
  `asset` varchar(16) DEFAULT NULL,
  `balance` decimal(65,0) NOT NULL,
  `balance_notional` varchar(256) NOT NULL,
  UNIQUE KEY `uniqueness_index` (`vault_id`,`date`,`network`,`asset`)
);

CREATE TABLE `VaultSnapshotAddressSnapshot` (
  `vault_snapshot_id` bigint(20) NOT NULL,
  `address_snapshot_id` bigint(20) NOT NULL,
  PRIMARY KEY (`vault_snapshot_id`,`address_snapshot_id`),
  KEY `fk_address_snapshot_id` (`address_snapshot_id`),
  CONSTRAINT `fk_address_snapshot_id` FOREIGN KEY (`address_snapshot_id`) REFERENCES `AddressBalanceSnapshot` (`snapshot_id`),
  CONSTRAINT `fk_vault_snapshot_id` FOREIGN KEY (`vault_snapshot_id`) REFERENCES `VaultBalanceSnapshot` (`snapshot_id`)
);
