-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
create database if not exists kraken_blah_test;

use kraken_blah_test;

alter table blahblah ADD COLUMN IF NOT EXISTS name varchar(32) default null;
