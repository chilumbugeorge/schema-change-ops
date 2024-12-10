-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_fsg_staking ;
USE kraken_fsg_staking ;

CREATE TABLE IF NOT EXISTS `staking_reward_fees` (
    `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
    `ref` varchar(128) NOT NULL,
    `amount` varchar(64) NOT NULL,
    `paid` timestamp NOT NULL DEFAULT current_timestamp(),
    `distributed` TIMESTAMP NULL DEFAULT NULL,
    `metadata` text DEFAULT NULL,
    `created` timestamp NOT NULL DEFAULT current_timestamp(),
    `modified` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
    PRIMARY KEY (`id`),
    UNIQUE KEY `ref` (`ref`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

ALTER TABLE `staking_rewards`
    ADD COLUMN `fee_group_id` int(10) unsigned NULL DEFAULT NULL;
