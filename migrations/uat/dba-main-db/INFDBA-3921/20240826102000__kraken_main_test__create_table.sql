-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- NOTE: Unless creating a new database schema, DO NOT include schema names e.g, kraken_trade_test.closed_oders.

CREATE TABLE IF NOT EXISTS  `account_attributes` (
	`id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
	`name` VARCHAR(255) NOT NULL UNIQUE,
	`type` VARCHAR(20) NOT NULL,
        `metadata` JSON NOT NULL
);

CREATE TABLE IF NOT EXISTS `account_user_attributes` (
	`id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
	`user_id` INT UNSIGNED NOT NULL,
	`attribute_id` INT UNSIGNED NOT NULL,
	`attribute_value` JSON NOT NULL,
	UNIQUE (`user_id`, `attribute_id`)
);
