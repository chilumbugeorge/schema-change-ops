-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_fsg_custody_exchange ;
USE kraken_fsg_custody_exchange ;

CREATE TABLE IF NOT EXISTS `USDT__Deposits_Gateway_Map`
(
    `unique_id`    VARCHAR(200),
    `tx_hash`      VARCHAR(200) NOT NULL,
    `block_hash`   VARCHAR(200),
    `block_height` BIGINT            DEFAULT 0,
    `deposit_id`   BIGINT       NOT NULL,
    `vault_id`     BIGINT       NOT NULL,
    `invoice_ref`  BIGINT       NOT NULL,
    created        TIMESTAMP         DEFAULT CURRENT_TIMESTAMP,
    modified       TIMESTAMP         DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `type`         INT          NULL DEFAULT NULL,
    `status`       INTEGER      NULL DEFAULT NULL,
    `external_id`  BIGINT       NULL DEFAULT NULL,
    `metadata`     JSON         NULL DEFAULT NULL,
    PRIMARY KEY (unique_id),
    INDEX (tx_hash),
    INDEX (block_hash),
    INDEX (block_height),
    INDEX (deposit_id)
);

CREATE TABLE IF NOT EXISTS `PYUSD__Deposits_Gateway_Map`
(
    `unique_id`    VARCHAR(200),
    `tx_hash`      VARCHAR(200) NOT NULL,
    `block_hash`   VARCHAR(200),
    `block_height` BIGINT            DEFAULT 0,
    `deposit_id`   BIGINT       NOT NULL,
    `vault_id`     BIGINT       NOT NULL,
    `invoice_ref`  BIGINT       NOT NULL,
    created        TIMESTAMP         DEFAULT CURRENT_TIMESTAMP,
    modified       TIMESTAMP         DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `type`         INT          NULL DEFAULT NULL,
    `status`       INTEGER      NULL DEFAULT NULL,
    `external_id`  BIGINT       NULL DEFAULT NULL,
    `metadata`     JSON         NULL DEFAULT NULL,
    PRIMARY KEY (unique_id),
    INDEX (tx_hash),
    INDEX (block_hash),
    INDEX (block_height),
    INDEX (deposit_id)
);

CREATE TABLE IF NOT EXISTS `LINK__Deposits_Gateway_Map`
(
    `unique_id`    VARCHAR(200),
    `tx_hash`      VARCHAR(200) NOT NULL,
    `block_hash`   VARCHAR(200),
    `block_height` BIGINT            DEFAULT 0,
    `deposit_id`   BIGINT       NOT NULL,
    `vault_id`     BIGINT       NOT NULL,
    `invoice_ref`  BIGINT       NOT NULL,
    created        TIMESTAMP         DEFAULT CURRENT_TIMESTAMP,
    modified       TIMESTAMP         DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `type`         INT          NULL DEFAULT NULL,
    `status`       INTEGER      NULL DEFAULT NULL,
    `external_id`  BIGINT       NULL DEFAULT NULL,
    `metadata`     JSON         NULL DEFAULT NULL,
    PRIMARY KEY (unique_id),
    INDEX (tx_hash),
    INDEX (block_hash),
    INDEX (block_height),
    INDEX (deposit_id)
);

CREATE TABLE IF NOT EXISTS `MATIC__Deposits_Gateway_Map`
(
    `unique_id`    VARCHAR(200),
    `tx_hash`      VARCHAR(200) NOT NULL,
    `block_hash`   VARCHAR(200),
    `block_height` BIGINT            DEFAULT 0,
    `deposit_id`   BIGINT       NOT NULL,
    `vault_id`     BIGINT       NOT NULL,
    `invoice_ref`  BIGINT       NOT NULL,
    created        TIMESTAMP         DEFAULT CURRENT_TIMESTAMP,
    modified       TIMESTAMP         DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    `type`         INT          NULL DEFAULT NULL,
    `status`       INTEGER      NULL DEFAULT NULL,
    `external_id`  BIGINT       NULL DEFAULT NULL,
    `metadata`     JSON         NULL DEFAULT NULL,
    PRIMARY KEY (unique_id),
    INDEX (tx_hash),
    INDEX (block_hash),
    INDEX (block_height),
    INDEX (deposit_id)
);

