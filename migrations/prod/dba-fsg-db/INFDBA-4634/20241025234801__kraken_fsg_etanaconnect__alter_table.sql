-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough

ALTER TABLE `aml_requests` add column if not exists `request_hash` VARCHAR(64) AFTER `reason`;
ALTER TABLE `aml_requests` ADD INDEX `iiban_index` (`iiban`);
