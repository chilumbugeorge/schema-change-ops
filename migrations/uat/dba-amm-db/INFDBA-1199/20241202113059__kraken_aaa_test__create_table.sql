-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_aaa_test ;
USE kraken_aaa_test ;

alter table tb1
  ADD COLUMN IF NOT EXISTS name varchar(32),
  ADD INDEX IF NOT EXISTS idx_name(name);
