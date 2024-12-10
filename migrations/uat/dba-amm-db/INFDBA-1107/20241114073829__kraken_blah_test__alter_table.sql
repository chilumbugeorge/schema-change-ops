-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_blah_test ;
USE kraken_blah_test ;

alter table blahblah ADD INDEX IF NOT EXISTS idx_title(title);
