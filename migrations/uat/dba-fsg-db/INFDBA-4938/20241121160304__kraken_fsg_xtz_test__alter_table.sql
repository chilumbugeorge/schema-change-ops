-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_fsg_xtz_test ;
USE kraken_fsg_xtz_test ;

ALTER TABLE `deposits` ADD COLUMN IF NOT EXISTS `block_id` VARCHAR(70) NOT NULL DEFAULT '' AFTER `txid`;
ALTER TABLE `deposits` ALTER COLUMN `block_id` DROP DEFAULT;
ALTER TABLE `deposits` MODIFY COLUMN `external_id` VARCHAR(256);
 
ALTER TABLE `deposits` ADD INDEX IF NOT EXISTS `asset_id` (`asset_id`);
ALTER TABLE `deposits` ADD INDEX IF NOT EXISTS `block_id` (`block_id`);
ALTER TABLE `deposits` ADD INDEX IF NOT EXISTS `sweep_txid` (`sweep_txid`);
