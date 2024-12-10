-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough

ALTER TABLE `balance`
ADD COLUMN IF NOT EXISTS (
   `seqno` BIGINT UNSIGNED NOT NULL DEFAULT 0,
   `key_id` SMALLINT UNSIGNED NOT NULL DEFAULT 0,
   `digest` BINARY(32) NOT NULL DEFAULT 0x0,
   `system_created_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
   `system_updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
