-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough

CREATE TABLE IF NOT EXISTS `api_keys` (
    `api_key` BINARY(40) NOT NULL,
    `user_id` INT(10) UNSIGNED NOT NULL,
    `valid_until` DATETIME DEFAULT NULL,
    `options_enc` BLOB NOT NULL,
    `key_iv` TINYBLOB NOT NULL,
    `key_version` BIGINT UNSIGNED NOT NULL,
    `row_created_at` DATETIME NOT NULL DEFAULT current_timestamp(),
    `row_updated_at` DATETIME NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
    PRIMARY KEY (`api_key`),
    KEY (`user_id`)
);

grant select on kraken_trade_test.api_keys to 'admin-gc'@'localhost';
grant select on kraken_trade_test.api_keys to 'root'@'localhost';
