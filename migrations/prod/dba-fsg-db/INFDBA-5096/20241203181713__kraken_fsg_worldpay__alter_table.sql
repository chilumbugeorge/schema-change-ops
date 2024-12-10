-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_fsg_worldpay ;
USE kraken_fsg_worldpay ;

ALTER TABLE `tokens`
    ADD INDEX IF NOT EXISTS `card_bin` (`card_bin`);
