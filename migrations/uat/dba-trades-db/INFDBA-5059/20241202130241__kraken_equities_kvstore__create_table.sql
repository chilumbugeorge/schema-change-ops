CREATE DATABASE IF NOT EXISTS kraken_trade_test ;
USE kraken_trade_test ;

CREATE TABLE `equities_gateway_kvstore`
(
    `key` VARCHAR(255) NOT NULL,
    `value` VARCHAR(255) NOT NULL,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP() ON UPDATE CURRENT_TIMESTAMP(),
    CONSTRAINT `unique_equities_gateway_kvstore_key` UNIQUE (`key`)
);
