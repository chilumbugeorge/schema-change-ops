-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
ALTER TABLE `balance`
ADD COLUMN IF NOT EXISTS `digest` BIGINT UNSIGNED NOT NULL DEFAULT 0;
