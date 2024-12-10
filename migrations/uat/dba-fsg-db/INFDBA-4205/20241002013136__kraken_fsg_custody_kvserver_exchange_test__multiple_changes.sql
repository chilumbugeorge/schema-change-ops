-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough

-- use CHARACTER set utf8mb4 and COLLATE utf8mb4_unicode_ci
CREATE DATABASE IF NOT EXISTS kraken_fsg_custody_kvserver_exchange_test CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
use kraken_fsg_custody_kvserver_exchange_test;

create table if not exists `action_log` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user` varchar(100) DEFAULT NULL,
  `log` varchar(200) NOT NULL,
  `ip` varchar(50) DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `vault_id` varchar(20) DEFAULT NULL,
  `request_id` int(11) DEFAULT NULL,
  `quorum_id` varchar(20) DEFAULT NULL,
  `asset_id` varchar(9) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `action_log_created_at_index` (`created_at`),
  KEY `action_log_quorum_id_action_index` (`quorum_id`,`log`),
  KEY `action_log_quorum_id_index` (`quorum_id`),
  KEY `action_log_user_index` (`user`),
  KEY `action_log_vault_id_action_index` (`vault_id`,`log`)
);

create table if not exists `address_cache` (
  `address` varchar(200) NOT NULL,
  `vault_id` varchar(20) NOT NULL,
  `idx` int(11) NOT NULL,
  PRIMARY KEY (`address`)
);

create table if not exists `approvals` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_email` varchar(100) NOT NULL,
  `quorum_id` varchar(20) NOT NULL,
  `areq_id` int(11) NOT NULL,
  `signature` text NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `areq_id` (`areq_id`,`user_email`),
  KEY `done_approvals` (`id`,`quorum_id`,`areq_id`)
);

create table if not exists `areq` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `quorum_id` varchar(20) NOT NULL DEFAULT '1',
  `vault_id` varchar(20) DEFAULT NULL,
  `initiator` text NOT NULL,
  `created` text NOT NULL,
  `status` int(11) NOT NULL,
  `access_level` int(11) NOT NULL DEFAULT 1000,
  `error` text DEFAULT NULL,
  `module` text NOT NULL,
  `parameters` text NOT NULL,
  `result` text DEFAULT NULL,
  `result_expiry` text DEFAULT NULL,
  `description` text NOT NULL,
  `result_expiry_duration` int(11) NOT NULL,
  `attachment_expiry` int(11) NOT NULL,
  `earliest_execution` text NOT NULL,
  `modified` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00' ON UPDATE current_timestamp(),
  `unique_id` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `unique_id` (`unique_id`)
);

create table if not exists `domain` (
  `id` int(11) NOT NULL,
  `domain_name` tinyblob NOT NULL,
  `organization_name` blob NOT NULL,
  PRIMARY KEY (`id`)
);

create table if not exists `notifications` (
  `areq_id` int(11) NOT NULL,
  `slack_id` varchar(30) DEFAULT NULL,
  UNIQUE KEY `areq_id` (`areq_id`)
);

create table if not exists `policy` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `vault_id` varchar(20) NOT NULL,
  `max_withdraw` text DEFAULT NULL,
  `asset_id` varchar(9) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `vault_id_asset_id` (`vault_id`,`asset_id`)
);

create table if not exists `quorum` (
  `id` varchar(20) NOT NULL,
  `label` varchar(100) NOT NULL,
  `status` int(2) DEFAULT NULL,
  `used` int(11) NOT NULL DEFAULT 0,
  `threshold` int(11) DEFAULT NULL,
  `public_key` text DEFAULT NULL,
  `is_default` tinyint(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  UNIQUE KEY `label` (`label`)
);

create table if not exists `quorum_member` (
  `quorum_id` varchar(20) NOT NULL,
  `user_email` varchar(100) NOT NULL,
  PRIMARY KEY (`quorum_id`,`user_email`)
);

create table if not exists `quorum_shares` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_email` varchar(100) NOT NULL,
  `quorum_id` varchar(20) NOT NULL,
  `data` blob DEFAULT NULL,
  `status` int(11) DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `user_quorum` (`user_email`,`quorum_id`)
);

create table if not exists `quorum_vault` (
  `vault_id` varchar(20) NOT NULL,
  `quorum_id` varchar(20) NOT NULL,
  PRIMARY KEY (`vault_id`,`quorum_id`)
);

create table if not exists `recipient` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `vault_id` varchar(20) NOT NULL,
  `policy_id` int(11) NOT NULL,
  `label` varchar(100) NOT NULL,
  `address` varchar(200) NOT NULL,
  `asset_id` varchar(9) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `vault_policy_asset` (`vault_id`,`asset_id`,`policy_id`)
);

create table if not exists `user` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `status` int(11) DEFAULT NULL,
  `email` varchar(100) NOT NULL,
  `public_key` text DEFAULT NULL,
  `created` text NOT NULL,
  `last_login` text DEFAULT NULL,
  `role` int(11) NOT NULL DEFAULT 1000,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
);

create table if not exists `vault` (
  `id` varchar(20) NOT NULL,
  `name` varchar(100) NOT NULL,
  `status` int(11) NOT NULL,
  `counter` int(11) NOT NULL DEFAULT 0,
  `transaction_counter` int(11) NOT NULL DEFAULT 0,
  `domain_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name_domain` (`name`,`domain_id`)
);

create table if not exists `metadata` (
  `asset` varchar(5) NOT NULL,
  `metadata` varchar(200) NOT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `modified` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00' ON UPDATE current_timestamp(),
  PRIMARY KEY (`asset`)
);

grant select, insert, update, delete, create, alter, index, references on kraken_fsg_custody_kvserver_exchange_test.* to kraken_fsg_test@'10.177.%';
flush privileges;
