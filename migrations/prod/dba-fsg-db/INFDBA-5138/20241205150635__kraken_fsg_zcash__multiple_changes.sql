-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
USE kraken_fsg_zcash;

ALTER TABLE `deposit_addresses` MODIFY `address` varchar(90) NOT NULL;

CREATE TABLE IF NOT EXISTS `unspents` (
  `txid` varchar(64) NOT NULL,
  `vout` bigint(20) NOT NULL,
  `address` varchar(90) NOT NULL,
  `amount` bigint(20) NOT NULL,
  `coinbase` boolean NOT NULL,
  `created_block_hash` varchar(64) NOT NULL,
  `created_block_height` bigint(20) NOT NULL,
  `submitted_block_height` bigint(20),
  `spent_block_hash` varchar(64),
  `spent_block_height` bigint(20),
  `submitted_txid` varchar(64) NOT NULL,
  `created` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `modified` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`txid`, `vout`),
  KEY `address` (`address`),
  KEY `amount` (`amount`),
  KEY `coinbase` (`coinbase`),
  KEY `spent_block_height` (`spent_block_height`),
  KEY `created_block_height` (`created_block_height`),
  KEY `submitted_block_height` (`submitted_block_height`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

ALTER TABLE `hd_addresses` ADD COLUMN `account` INT DEFAULT NULL AFTER `index`;
ALTER TABLE `deposits` MODIFY `amount` VARCHAR(36) NOT NULL;


