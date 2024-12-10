-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough

CREATE DATABASE IF NOT EXISTS kraken_bbb_test;

use kraken_bbb_test;

CREATE TABLE IF NOT EXISTS account(
  id int unsigned not null,
  name varchar(32) not null,
  primary key(id) 
);

alter table account ADD INDEX IF NOT EXISTS idx_name(name);
