-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_fsg_staking ;
USE kraken_fsg_staking ;

CREATE TABLE caip_19s (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `code` varchar(255) NOT NULL,
  `internal_asset_id` int(10) unsigned DEFAULT NULL,
  `internal_asset_name` varchar(8) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

ALTER TABLE `staking_rewards`
    MODIFY COLUMN `ref` varchar(255) NOT NULL;

ALTER TABLE `staking_rewards`
    ADD COLUMN `validator_ref` varchar(128) NULL DEFAULT NULL;

ALTER TABLE `staking_rewards`
    ADD COLUMN `caip_19_id` int(10) unsigned NULL DEFAULT NULL;

ALTER TABLE `staking_rewards`
    ADD UNIQUE KEY `ref_caip_19_id` (`wallet_id`, `ref`, `caip_19_id`);

ALTER TABLE `staking_rewards`
    MODIFY COLUMN `asset` varchar(8) NULL DEFAULT NULL;

ALTER TABLE `staking_rewards`
    ADD CHECK (`asset` IS NOT NULL OR `caip_19_id` IS NOT NULL);

