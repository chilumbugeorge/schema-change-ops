-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough

-- use CHARACTER set utf8mb4 and COLLATE utf8mb4_unicode_ci
CREATE DATABASE IF NOT EXISTS kraken_fsg_custody_exchange_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE kraken_fsg_custody_exchange_test;

create table if not exists `FeeLevels` (
  -- nanotime()
  `id` bigint(20) NOT NULL,
  `network` varchar(16) NOT NULL,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  -- serialization of kafka_types::FeeLevels `payload`
  `levels` JSON NOT NULL,
  PRIMARY KEY (`id`),
  KEY `network` (`network`,`id`)
);

create table if not exists `FeeQuote` (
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
create table if not exists `GatewayLastTransaction` (
  `index_last_transaction` bigint(20) NOT NULL,
  PRIMARY KEY (`index_last_transaction`)
);

create table if not exists `GatewayWithdrawalsMap` (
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
  `external_id` varchar(200) NULL,
  UNIQUE KEY `external_id` (`external_id`),
  PRIMARY KEY (`fsg_withdrawal_id`)
);

create table if not exists `GatewayWithdrawalRawTransaction` (
  `fsg_withdrawal_id` bigint(20) NOT NULL REFERENCES GatewayWithdrawalsMap(fsg_withdrawal_id),
  `raw_transaction` longblob DEFAULT NULL,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `modified` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`fsg_withdrawal_id`)
);

create table if not exists `Healthcheck` (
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

create table if not exists `ModInfo` (
  `mod_id` varchar(100) NOT NULL,
  `height` bigint(20) NOT NULL,
  `network` varchar(100) DEFAULT NULL,
  `status` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`mod_id`)
);

create table if not exists `PendingCustodyTransfer` (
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
create table if not exists `RawTransactionData` (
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
create table if not exists `RawTransactionOrigin` (
  -- usually the blockchain transaction id
  `network_unique_id` varchar(128) NOT NULL,
  `event_payload_hash` varchar(64) NOT NULL,
  -- ie. ethereum-mod-2-foo-bar
  `node_id` varchar(64) NOT NULL,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`network_unique_id`,`event_payload_hash`,`node_id`)
);

create table if not exists `ReservedNonce` (
  `fsg_withdrawal_id` bigint(20) DEFAULT NULL REFERENCES GatewayWithdrawalsMap(fsg_withdrawal_id),
  `network` varchar(16) NOT NULL,
  `address` varchar(100) NOT NULL,
  `nonce` bigint(20) NOT NULL,
  `active` tinyint(1) DEFAULT NULL,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `modified` timestamp NULL DEFAULT NULL,
  UNIQUE KEY `network` (`network`,`address`,`nonce`,`active`)
);

create table if not exists `ReservedUTXO` (
  `fsg_withdrawal_id` bigint(20) DEFAULT NULL REFERENCES GatewayWithdrawalsMap(fsg_withdrawal_id),
  `unique_id` varchar(200) DEFAULT NULL,
  `active` tinyint(1) DEFAULT NULL,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `modified` timestamp NULL DEFAULT NULL,
  UNIQUE KEY `unique_id` (`unique_id`,`active`)
);

create table if not exists `Vaults` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `domain_id` bigint(20) NOT NULL,
  `approval_id` bigint(20) DEFAULT NULL,
  `status` int(11) NOT NULL DEFAULT 11,
  `name` varchar(100) NOT NULL,
  `iid` bigint(20) NOT NULL,
  `created` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `modified` timestamp NOT NULL ON UPDATE CURRENT_TIMESTAMP,
  `public_id` varchar(100) DEFAULT NULL,
  `vault_type` int(11) NOT NULL DEFAULT 0,
  `external_id` varchar(100) NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `iid` (`iid`),
  UNIQUE KEY `public_id` (`public_id`),
  UNIQUE KEY `external_id` (`external_id`)
);

create table if not exists `WalletData` (
  `network` varchar(16) NULL,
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

create table if not exists `BTC__Addresses` (
  `address` varchar(200) NOT NULL,
  `wallet_index` int(11) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `ref` bigint(20) NOT NULL,
  PRIMARY KEY (`address`),
  KEY `vault_id` (`vault_id`),
  KEY `vault_id_2` (`vault_id`,`wallet_index`)
);

create table if not exists `BTC__BlockTransaction` (
  `height` bigint(20) NOT NULL,
  `block_hash` varchar(140) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `raw_tx_index` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`height`,`block_hash`,`tx_hash`),
  KEY `block_hash` (`block_hash`)
);

create table if not exists `BTC__Blocks` (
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

create table if not exists `BTC__Deposits_Gateway_Map` (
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

create table if not exists `BTC__VerifiedBlocks` (
  `height` bigint(20) NOT NULL,
  `hash` varchar(200) NOT NULL,
  `node_confirmations` int(11) NOT NULL,
  `network_date` timestamp NULL DEFAULT NULL,
  `total_txs` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`hash`,`height`)
);

-- Initial mods info:
-- INSERT INTO `ModInfo` (mod_id, height, network, status) VALUES ('mod-bitcoin-1', 0, 'BTC', 1);

create table if not exists `ETH__Addresses` (
  `address` varchar(200) NOT NULL,
  `wallet_index` int(11) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `ref` bigint(20) NOT NULL,
  PRIMARY KEY (`address`),
  KEY `vault_id` (`vault_id`),
  KEY `vault_id_2` (`vault_id`,`wallet_index`)
);

create table if not exists `ETH__BlockTransaction` (
  `height` bigint(20) NOT NULL,
  `block_hash` varchar(140) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `raw_tx_index` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`height`,`block_hash`,`tx_hash`),
  KEY `block_hash` (`block_hash`)
);

create table if not exists `ETH__Blocks` (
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

create table if not exists `ETH__Deposits_Gateway_Map` (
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

create table if not exists `ETH__VerifiedBlocks` (
  `height` bigint(20) NOT NULL,
  `hash` varchar(200) NOT NULL,
  `node_confirmations` int(11) NOT NULL,
  `network_date` timestamp NULL DEFAULT NULL,
  `total_txs` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`hash`,`height`)
);

-- Initial mod info:
-- INSERT INTO `ModInfo` (mod_id, height, network, status) VALUES ('mod-ethereum-1', 0, 'ETH', 1);

-- token asset only needs Deposits_Gateway_Map table
create table if not exists `USDC__Deposits_Gateway_Map` (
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

create table if not exists `SOL__Addresses` (
  `address` varchar(200) NOT NULL,
  `wallet_index` int(11) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `ref` bigint(20) NOT NULL,
  PRIMARY KEY (`address`),
  KEY `vault_id` (`vault_id`),
  KEY `vault_id_2` (`vault_id`,`wallet_index`)
);

create table if not exists `SOL__BlockTransaction` (
  `height` bigint(20) NOT NULL,
  `block_hash` varchar(140) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `raw_tx_index` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`height`,`block_hash`,`tx_hash`),
  KEY `block_hash` (`block_hash`)
);

create table if not exists `SOL__Blocks` (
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

create table if not exists `SOL__Deposits_Gateway_Map` (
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

create table if not exists `SOL__VerifiedBlocks` (
  `height` bigint(20) NOT NULL,
  `hash` varchar(200) NOT NULL,
  `node_confirmations` int(11) NOT NULL,
  `network_date` timestamp NULL DEFAULT NULL,
  `total_txs` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`hash`,`height`)
);

-- Initial mod info:
-- INSERT INTO `ModInfo` (mod_id, height, network, status) VALUES ('mod-solana-1', 0, 'SOL', 1);

create table if not exists `XRP__Addresses` (
  `address` varchar(200) NOT NULL,
  `wallet_index` int(11) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `ref` bigint(20) NOT NULL,
  PRIMARY KEY (`address`),
  KEY `vault_id` (`vault_id`),
  KEY `vault_id_2` (`vault_id`,`wallet_index`)
);

create table if not exists `XRP__BlockTransaction` (
  `height` bigint(20) NOT NULL,
  `block_hash` varchar(140) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `raw_tx_index` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`height`,`block_hash`,`tx_hash`),
  KEY `block_hash` (`block_hash`)
);

create table if not exists `XRP__Blocks` (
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

create table if not exists `XRP__Deposits_Gateway_Map` (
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

create table if not exists `XRP__VerifiedBlocks` (
  `height` bigint(20) NOT NULL,
  `hash` varchar(200) NOT NULL,
  `node_confirmations` int(11) NOT NULL,
  `network_date` timestamp NULL DEFAULT NULL,
  `total_txs` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`hash`,`height`)
);

-- Initial mod info:
-- INSERT INTO `ModInfo` (mod_id, height, network, status) VALUES ('mod-ripple-1', 0, 'XRP', 1);

create table if not exists `DOT__Addresses` (
  `address` varchar(200) NOT NULL,
  `wallet_index` int(11) NOT NULL,
  `vault_id` bigint(20) NOT NULL,
  `ref` bigint(20) NOT NULL,
  PRIMARY KEY (`address`),
  KEY `vault_id` (`vault_id`),
  KEY `vault_id_2` (`vault_id`,`wallet_index`)
);


create table if not exists `DOT__BlockTransaction` (
  `height` bigint(20) NOT NULL,
  `block_hash` varchar(140) NOT NULL,
  `tx_hash` varchar(140) NOT NULL,
  `created` timestamp NOT NULL DEFAULT current_timestamp(),
  `raw_tx_index` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`height`,`block_hash`,`tx_hash`),
  KEY `block_hash` (`block_hash`)
);

create table if not exists `DOT__Blocks` (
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

create table if not exists `DOT__Deposits_Gateway_Map` (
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

create table if not exists `DOT__VerifiedBlocks` (
  `height` bigint(20) NOT NULL,
  `hash` varchar(200) NOT NULL,
  `node_confirmations` int(11) NOT NULL,
  `network_date` timestamp NULL DEFAULT NULL,
  `total_txs` bigint(20) DEFAULT NULL,
  PRIMARY KEY (`hash`,`height`)
);

-- Initial mod info:
-- INSERT INTO `ModInfo` (mod_id, height, network, status) VALUES ('mod-polkadot-1', 0, 'DOT', 1);

grant select, insert, update, delete, create, alter, index, references on kraken_fsg_custody_exchange_test.* to kraken_fsg_test@'10.177.%';
grant select, insert, update, delete, create, alter, index, references on kraken_fsg_custody_exchange_test.* to kraken_fsg_test@'10.%';
flush privileges;
