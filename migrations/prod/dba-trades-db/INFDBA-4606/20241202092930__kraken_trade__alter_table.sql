-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_trade ;
USE kraken_trade ;

ALTER TABLE balance ADD COLUMN IF NOT EXISTS (`seqno` BIGINT UNSIGNED NOT NULL DEFAULT 0, `key_id` SMALLINT UNSIGNED NOT NULL DEFAULT 0,`digest` BIGINT UNSIGNED NOT NULL DEFAULT 0);
