-- use CHARACTER set utf8mb4 and COLLATE utf8mb4_unicode_ci 
CREATE DATABASE IF NOT EXISTS kraken_fsg_custody_exchange CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE kraken_fsg_custody_exchange;

CREATE TABLE `FeeLevels` (
  -- nanotime()
  `id` bigint(20) NOT NULL,
  `network` varchar(16) NOT NULL,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  -- serialization of kafka_types::FeeLevels `payload` 
  `levels` JSON NOT NULL,
  PRIMARY KEY (`id`),
  KEY `network` (`network`,`id`)
);

CREATE TABLE `FeeQuote` (
   -- nanotime()
  `id` bigint(20) NOT NULL,
  `fee_levels_id` bigint(20) NOT NULL REFERENCES FeeLevels(id),
  -- serialization of `FeeQuoteRequest` payload
  `request` JSON NOT NULL,
  -- serialization of `repository::FeeQuoteSelections` payload
  `selections` JSON NOT NULL,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `expires_at` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  PRIMARY KEY (`id`)
);

-- Track last tx processed by gateways
CREATE TABLE `GatewayLastTransaction` (
  `index_last_transaction` bigint(20) NOT NULL,
  PRIMARY KEY (`index_last_transaction`)
);

CREATE TABLE `GatewayWithdrawalRawTransaction` (
  `fsg_withdrawal_id` bigint(20) NOT NULL REFERENCES GatewayWithdrawalsMap(fsg_withdrawal_id),
  `raw_transaction` longblob DEFAULT NULL,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `modified` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`fsg_withdrawal_id`)
);

CREATE TABLE `GatewayWithdrawalsMap` (
  `asset` varchar(16) NOT NULL,
  -- nonces need to be tracked by network, not asset
  `network` varchar(16) NOT NULL,
  `fsg_withdrawal_id` bigint(20) NOT NULL,
  `kvserver_request_id` bigint(20) DEFAULT NULL,
  `transaction_id` varchar(200) DEFAULT NULL,
  `type` int(11) NOT NULL DEFAULT 0,
  `vault_id` bigint(20) NOT NULL DEFAULT 0,
  `status` int(11) NOT NULL DEFAULT 10,
  `metadata` JSON,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `modified` timestamp NOT NULL ON UPDATE CURRENT_TIMESTAMP,
  `request_date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `flags` int(11) DEFAULT NULL,
  PRIMARY KEY (`fsg_withdrawal_id`)
);

CREATE TABLE `Healthcheck` (
  `service_id` varchar(100) NOT NULL,
  `cluster_type` tinyint(1) NOT NULL,
  `cluster_group` varchar(50) NOT NULL,
  `version` varchar(10) NOT NULL,
  `service_host` varchar(100) DEFAULT NULL,
  `service_port` int(5) DEFAULT NULL,
  -- json payload with all internal services
  `services` mediumblob DEFAULT NULL,
  `last_ping` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `response_time_ms` int(10) DEFAULT NULL,
  PRIMARY KEY (`service_id`)
);

CREATE TABLE `ModInfo` (
  `mod_id` varchar(100) NOT NULL,
  `height` bigint(20) NOT NULL,
  `network` varchar(100) DEFAULT NULL,
  `status` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`mod_id`)
);

CREATE TABLE `PendingCustodyTransfer` (
  `transfer_id` bigint(20) NOT NULL,
  `iid` bigint(20) NOT NULL,
  `network` varchar(16) DEFAULT NULL,
  `asset` varchar(16) DEFAULT NULL,
  `amount` varchar(256) NOT NULL,
  `on_chain_transaction_id` varchar(140) DEFAULT NULL,
  `active` tinyint(1) NOT NULL,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `modified` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`transfer_id`)
);

-- store raw data in a format that the gateway and recon can process them.
-- this table registers the lifecycle of a specific transaction
CREATE TABLE `RawTransactionData` (
  -- just a sequential counter so gateway instances can sync and avoid processing the same entry twice.
  `index` bigint(20) NOT NULL AUTO_INCREMENT,
  -- useful for filtering on queries (make code path decisions without needing to decode the payload first.
  `network` varchar(6) NOT NULL,
  -- usually the blockchain transaction id
  `network_unique_id` varchar(200) NOT NULL,
  -- this is used to sort transactions in a chronological way.
  `network_date` timestamp NULL DEFAULT NULL,
  -- used to confirm the payload hasn't changed. fees and other info can change after reorgs, 
  -- so we can't rely on network_unique_id for event uniqueness,
  `event_payload_hash` varchar(64) NOT NULL,
  -- version of the RawTransactionData schema to be used to decode the payload
  `version` int(4) unsigned NOT NULL,
  -- json serialised protobuf data
  `payload` JSON NOT NULL,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `modified` timestamp NOT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`index`),
  UNIQUE KEY `uniqueness_index` (`network`,`network_unique_id`,`event_payload_hash`)
);

-- Track how many and which nodes confirmed a certain tx in a given state
CREATE TABLE `RawTransactionOrigin` (
  -- usually the blockchain transaction id
  `network_unique_id` varchar(200) NOT NULL,
  `event_payload_hash` varchar(64) NOT NULL,
  -- ie. ethereum-mod-2-foo-bar
  `node_id` varchar(64) NOT NULL,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`network_unique_id`,`event_payload_hash`,`node_id`)
);

CREATE TABLE `ReservedNonce` (
  `fsg_withdrawal_id` bigint(20) DEFAULT NULL REFERENCES GatewayWithdrawalsMap(fsg_withdrawal_id),
  `network` varchar(16) NOT NULL,
  `address` varchar(100) NOT NULL,
  `nonce` bigint(20) NOT NULL,
  `active` tinyint(1) DEFAULT NULL,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `modified` timestamp NULL DEFAULT NULL,
  UNIQUE KEY `network` (`network`,`address`,`nonce`,`active`)
);

CREATE TABLE `ReservedUTXO` (
  `fsg_withdrawal_id` bigint(20) DEFAULT NULL REFERENCES GatewayWithdrawalsMap(fsg_withdrawal_id),
  `unique_id` varchar(200) DEFAULT NULL,
  `active` tinyint(1) DEFAULT NULL,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `modified` timestamp NULL DEFAULT NULL,
  UNIQUE KEY `unique_id` (`unique_id`,`active`)
);

CREATE TABLE `Vaults` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `domain_id` bigint(20) NOT NULL,
  `approval_id` bigint(20) DEFAULT NULL,
  `status` int(11) NOT NULL DEFAULT 11,
  `name` varchar(100) NOT NULL,
  `iid` bigint(20) NOT NULL,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `modified` timestamp NOT NULL ON UPDATE CURRENT_TIMESTAMP,
  `public_id` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `iid` (`iid`),
  UNIQUE KEY `public_id` (`public_id`)
);

CREATE TABLE `WalletData` (
  `network` varchar(16) DEFAULT NULL,
  `asset` varchar(16) DEFAULT NULL,
  `address` varchar(100) NOT NULL,
  `unique_id` varchar(200) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `block_hash` varchar(140) DEFAULT NULL,
  `vault_id` bigint(20) NOT NULL,
  `type` int(11) NOT NULL DEFAULT 0,
  -- 0 = unspent/no status, 1 = pending, 2 = spent
  `status` int(11) DEFAULT 0,
  -- positive = deposit, negative = withdrawal or fee
  `amount` decimal(65,0) NOT NULL,
  `date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 002

CREATE TABLE `BTC__Addresses` (
  `address` varchar(200) NOT NULL,
  `wallet_index` int(11) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `ref` bigint(20) NOT NULL,
  PRIMARY KEY (`address`),
  KEY `vault_id` (`vault_id`),
  KEY `vault_id_2` (`vault_id`,`wallet_index`)
);

CREATE TABLE `BTC__BlockTransaction` (
  `height` bigint(20) NOT NULL,
  `block_hash` varchar(140) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `raw_tx_index` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`height`,`block_hash`,`tx_hash`),
  KEY `block_hash` (`block_hash`)
);

CREATE TABLE `BTC__Blocks` (
  `height` bigint(20) NOT NULL,
  `node` varchar(100) NOT NULL,
  `hash` varchar(200) NOT NULL,
  `prev_hash` varchar(200) DEFAULT NULL,
  `verified` tinyint(1) DEFAULT 0,
  `network_date` timestamp NULL DEFAULT NULL,
  `total_txs` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`height`,`node`),
  KEY `BTC__Blocks_verified_idx` (`verified`,`node`,`height`)
);

CREATE TABLE `BTC__Deposits_Gateway_Map` (
  `unique_id` varchar(200) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `block_hash` varchar(140) DEFAULT NULL,
  `block_height` bigint(20) DEFAULT 0,
  `deposit_id` bigint(20) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `invoice_ref` bigint(20) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `modified` timestamp NOT NULL DEFAULT current_timestamp(),
  `type` int(11) DEFAULT NULL,
  `status` int(11) DEFAULT NULL,
  `external_id` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`unique_id`),
  KEY `tx_hash` (`tx_hash`),
  KEY `block_hash` (`block_hash`),
  KEY `block_height` (`block_height`),
  KEY `deposit_id` (`deposit_id`)
);

CREATE TABLE `BTC__VerifiedBlocks` (
  `height` bigint(20) NOT NULL,
  `hash` varchar(200) NOT NULL,
  `node_confirmations` int(11) NOT NULL,
  `network_date` timestamp NULL DEFAULT NULL,
  `total_txs` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`hash`,`height`)
);

-- Initial mods info:
INSERT INTO `ModInfo` (mod_id, height, network, status) VALUES ('mod-bitcoin-0', 0, 'BTC', 1);

-- 003

CREATE TABLE `ETH__Addresses` (
  `address` varchar(200) NOT NULL,
  `wallet_index` int(11) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `ref` bigint(20) NOT NULL,
  PRIMARY KEY (`address`),
  KEY `vault_id` (`vault_id`),
  KEY `vault_id_2` (`vault_id`,`wallet_index`)
);

CREATE TABLE `ETH__BlockTransaction` (
  `height` bigint(20) NOT NULL,
  `block_hash` varchar(140) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `raw_tx_index` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`height`,`block_hash`,`tx_hash`),
  KEY `block_hash` (`block_hash`)
);

CREATE TABLE `ETH__Blocks` (
  `height` bigint(20) NOT NULL,
  `node` varchar(100) NOT NULL,
  `hash` varchar(200) NOT NULL,
  `prev_hash` varchar(200) DEFAULT NULL,
  `verified` tinyint(1) DEFAULT 0,
  `network_date` timestamp NULL DEFAULT NULL,
  `total_txs` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`height`,`node`),
  KEY `ETH__Blocks_verified_idx` (`verified`,`node`,`height`)
);

CREATE TABLE `ETH__Deposits_Gateway_Map` (
  `unique_id` varchar(200) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `block_hash` varchar(140) DEFAULT NULL,
  `block_height` bigint(20) DEFAULT 0,
  `deposit_id` bigint(20) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `invoice_ref` bigint(20) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `modified` timestamp NOT NULL DEFAULT current_timestamp(),
  `type` int(11) DEFAULT NULL,
  `status` int(11) DEFAULT NULL,
  `external_id` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`unique_id`),
  KEY `tx_hash` (`tx_hash`),
  KEY `block_hash` (`block_hash`),
  KEY `block_height` (`block_height`),
  KEY `deposit_id` (`deposit_id`)
);

CREATE TABLE `ETH__VerifiedBlocks` (
  `height` bigint(20) NOT NULL,
  `hash` varchar(200) NOT NULL,
  `node_confirmations` int(11) NOT NULL,
  `network_date` timestamp NULL DEFAULT NULL,
  `total_txs` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`hash`,`height`)
);

-- Initial mod info:
INSERT INTO `ModInfo` (mod_id, height, network, status) VALUES ('mod-ethereum-0', 0, 'ETH', 1);

-- 004

-- token asset only needs Deposits_Gateway_Map table
CREATE TABLE `USDC__Deposits_Gateway_Map` (
  `unique_id` varchar(200) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `block_hash` varchar(140) DEFAULT NULL,
  `block_height` bigint(20) DEFAULT 0,
  `deposit_id` bigint(20) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `invoice_ref` bigint(20) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `modified` timestamp NOT NULL DEFAULT current_timestamp(),
  `type` int(11) DEFAULT NULL,
  `status` int(11) DEFAULT NULL,
  `external_id` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`unique_id`),
  KEY `tx_hash` (`tx_hash`),
  KEY `block_hash` (`block_hash`),
  KEY `block_height` (`block_height`),
  KEY `deposit_id` (`deposit_id`)
);

-- 005

-- Required to store UUIDs as external_ids
ALTER TABLE GatewayWithdrawalsMap ADD COLUMN IF NOT EXISTS external_id varchar(200) NULL UNIQUE KEY;
-- Required to support user (external) and internal vaults
ALTER TABLE Vaults ADD COLUMN IF NOT EXISTS vault_type int(11) NOT NULL DEFAULT 0;
-- Required to track the original Approval Service approval id:
ALTER TABLE Vaults ADD COLUMN IF NOT EXISTS external_id varchar(100) NULL UNIQUE KEY;
-- Vaults don't have a user id if they're internal:
ALTER TABLE Vaults MODIFY iid bigint(20) NULL;

-- 006

CREATE TABLE `SOL__Addresses` (
  `address` varchar(200) NOT NULL,
  `wallet_index` int(11) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `ref` bigint(20) NOT NULL,
  PRIMARY KEY (`address`),
  KEY `vault_id` (`vault_id`),
  KEY `vault_id_2` (`vault_id`,`wallet_index`)
);

CREATE TABLE `SOL__BlockTransaction` (
  `height` bigint(20) NOT NULL,
  `block_hash` varchar(140) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `raw_tx_index` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`height`,`block_hash`,`tx_hash`),
  KEY `block_hash` (`block_hash`)
);

CREATE TABLE `SOL__Blocks` (
  `height` bigint(20) NOT NULL,
  `node` varchar(100) NOT NULL,
  `hash` varchar(200) NOT NULL,
  `prev_hash` varchar(200) DEFAULT NULL,
  `verified` tinyint(1) DEFAULT 0,
  `network_date` timestamp NULL DEFAULT NULL,
  `total_txs` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`height`,`node`),
  KEY `SOL__Blocks_verified_idx` (`verified`,`node`,`height`)
);

CREATE TABLE `SOL__Deposits_Gateway_Map` (
  `unique_id` varchar(200) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `block_hash` varchar(140) DEFAULT NULL,
  `block_height` bigint(20) DEFAULT 0,
  `deposit_id` bigint(20) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `invoice_ref` bigint(20) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `modified` timestamp NOT NULL DEFAULT current_timestamp(),
  `type` int(11) DEFAULT NULL,
  `status` int(11) DEFAULT NULL,
  `external_id` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`unique_id`),
  KEY `tx_hash` (`tx_hash`),
  KEY `block_hash` (`block_hash`),
  KEY `block_height` (`block_height`),
  KEY `deposit_id` (`deposit_id`)
);

CREATE TABLE `SOL__VerifiedBlocks` (
  `height` bigint(20) NOT NULL,
  `hash` varchar(200) NOT NULL,
  `node_confirmations` int(11) NOT NULL,
  `network_date` timestamp NULL DEFAULT NULL,
  `total_txs` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`hash`,`height`)
);

-- Initial mod info:
INSERT INTO `ModInfo` (mod_id, height, network, status) VALUES ('mod-solana-0', 0, 'SOL', 0);

-- 007

CREATE TABLE `XRP__Addresses` (
  `address` varchar(200) NOT NULL,
  `wallet_index` int(11) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `ref` bigint(20) NOT NULL,
  PRIMARY KEY (`address`),
  KEY `vault_id` (`vault_id`),
  KEY `vault_id_2` (`vault_id`,`wallet_index`)
);

CREATE TABLE `XRP__BlockTransaction` (
  `height` bigint(20) NOT NULL,
  `block_hash` varchar(140) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `raw_tx_index` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`height`,`block_hash`,`tx_hash`),
  KEY `block_hash` (`block_hash`)
);

CREATE TABLE `XRP__Blocks` (
  `height` bigint(20) NOT NULL,
  `node` varchar(100) NOT NULL,
  `hash` varchar(200) NOT NULL,
  `prev_hash` varchar(200) DEFAULT NULL,
  `verified` tinyint(1) DEFAULT 0,
  `network_date` timestamp NULL DEFAULT NULL,
  `total_txs` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`height`,`node`),
  KEY `XRP__Blocks_verified_idx` (`verified`,`node`,`height`)
);

CREATE TABLE `XRP__Deposits_Gateway_Map` (
  `unique_id` varchar(200) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `block_hash` varchar(140) DEFAULT NULL,
  `block_height` bigint(20) DEFAULT 0,
  `deposit_id` bigint(20) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `invoice_ref` bigint(20) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `modified` timestamp NOT NULL DEFAULT current_timestamp(),
  `type` int(11) DEFAULT NULL,
  `status` int(11) DEFAULT NULL,
  `external_id` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`unique_id`),
  KEY `tx_hash` (`tx_hash`),
  KEY `block_hash` (`block_hash`),
  KEY `block_height` (`block_height`),
  KEY `deposit_id` (`deposit_id`)
);

CREATE TABLE `XRP__VerifiedBlocks` (
  `height` bigint(20) NOT NULL,
  `hash` varchar(200) NOT NULL,
  `node_confirmations` int(11) NOT NULL,
  `network_date` timestamp NULL DEFAULT NULL,
  `total_txs` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`hash`,`height`)
);

-- Initial mod info:
INSERT INTO `ModInfo` (mod_id, height, network, status) VALUES ('mod-ripple-0', 0, 'XRP', 1);

-- 008 

CREATE TABLE `DOT__Addresses` (
  `address` varchar(200) NOT NULL,
  `wallet_index` int(11) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `ref` bigint(20) NOT NULL,
  PRIMARY KEY (`address`),
  KEY `vault_id` (`vault_id`),
  KEY `vault_id_2` (`vault_id`,`wallet_index`)
);


CREATE TABLE `DOT__BlockTransaction` (
  `height` bigint(20) NOT NULL,
  `block_hash` varchar(140) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `raw_tx_index` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`height`,`block_hash`,`tx_hash`),
  KEY `block_hash` (`block_hash`)
);

CREATE TABLE `DOT__Blocks` (
  `height` bigint(20) NOT NULL,
  `node` varchar(100) NOT NULL,
  `hash` varchar(200) NOT NULL,
  `prev_hash` varchar(200) DEFAULT NULL,
  `verified` tinyint(1) DEFAULT 0,
  `network_date` timestamp NULL DEFAULT NULL,
  `total_txs` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`height`,`node`),
  KEY `DOT__Blocks_verified_idx` (`verified`,`node`,`height`)
);

CREATE TABLE `DOT__Deposits_Gateway_Map` (
  `unique_id` varchar(200) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `block_hash` varchar(140) DEFAULT NULL,
  `block_height` bigint(20) DEFAULT 0,
  `deposit_id` bigint(20) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `invoice_ref` bigint(20) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `modified` timestamp NOT NULL DEFAULT current_timestamp(),
  `type` int(11) DEFAULT NULL,
  `status` int(11) DEFAULT NULL,
  `external_id` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`unique_id`),
  KEY `tx_hash` (`tx_hash`),
  KEY `block_hash` (`block_hash`),
  KEY `block_height` (`block_height`),
  KEY `deposit_id` (`deposit_id`)
);

CREATE TABLE `DOT__VerifiedBlocks` (
  `height` bigint(20) NOT NULL,
  `hash` varchar(200) NOT NULL,
  `node_confirmations` int(11) NOT NULL,
  `network_date` timestamp NULL DEFAULT NULL,
  `total_txs` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`hash`,`height`)
);

-- Initial mod info:
INSERT INTO `ModInfo` (mod_id, height, network, status) VALUES ('mod-polkadot-0', 0, 'DOT', 1);

-- 009 

-- Required to store block metadata, in particular CL info for ETH blocks:
ALTER TABLE BTC__Blocks ADD COLUMN IF NOT EXISTS metadata JSON NULL DEFAULT NULL;
ALTER TABLE ETH__Blocks ADD COLUMN IF NOT EXISTS metadata JSON NULL DEFAULT NULL;
ALTER TABLE SOL__Blocks ADD COLUMN IF NOT EXISTS metadata JSON NULL DEFAULT NULL;
ALTER TABLE XRP__Blocks ADD COLUMN IF NOT EXISTS metadata JSON NULL DEFAULT NULL;
ALTER TABLE DOT__Blocks ADD COLUMN IF NOT EXISTS metadata JSON NULL DEFAULT NULL;

ALTER TABLE BTC__Deposits_Gateway_Map ADD COLUMN IF NOT EXISTS metadata JSON NULL DEFAULT NULL;
ALTER TABLE ETH__Deposits_Gateway_Map ADD COLUMN IF NOT EXISTS metadata JSON NULL DEFAULT NULL;
ALTER TABLE SOL__Deposits_Gateway_Map ADD COLUMN IF NOT EXISTS metadata JSON NULL DEFAULT NULL;
ALTER TABLE USDC__Deposits_Gateway_Map ADD COLUMN IF NOT EXISTS metadata JSON NULL DEFAULT NULL;
ALTER TABLE XRP__Deposits_Gateway_Map ADD COLUMN IF NOT EXISTS metadata JSON NULL DEFAULT NULL;
ALTER TABLE DOT__Deposits_Gateway_Map ADD COLUMN IF NOT EXISTS metadata JSON NULL DEFAULT NULL;

-- Keep track our validators to detect MEV rewards assigned to us:
CREATE TABLE IF NOT EXISTS ETH__Validator (
    id BIGINT PRIMARY KEY NOT NULL AUTO_INCREMENT,
    strategy_id BIGINT NOT NULL,
    pubkey VARCHAR(256) NOT NULL,
    active BOOLEAN NOT NULL,
    created TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    modified TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,

    UNIQUE KEY (pubkey)
);

-- 010

-- Required to track the request id associated to a full validator exit:
ALTER TABLE ETH__Validator ADD COLUMN IF NOT EXISTS exit_request_id BIGINT NULL DEFAULT NULL;

-- 011

DROP TABLE IF EXISTS `RawTransactionOrigin`;

-- 012

ALTER TABLE PendingCustodyTransfer ADD COLUMN IF NOT EXISTS vout INT NULL DEFAULT NULL;
