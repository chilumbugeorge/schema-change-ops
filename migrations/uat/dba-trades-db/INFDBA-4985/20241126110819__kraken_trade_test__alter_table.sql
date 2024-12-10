-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_trade_test ;
USE kraken_trade_test ;

ALTER TABLE limits_rate_limits ADD COLUMN IF NOT EXISTS max_group_orders INT(10) UNSIGNED NOT NULL DEFAULT 100;
