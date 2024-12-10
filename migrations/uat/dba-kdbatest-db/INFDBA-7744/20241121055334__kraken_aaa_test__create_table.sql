-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_aaa_test ;
USE kraken_aaa_test ;

CREATE TABLE IF NOT EXISTS aaa(
id int not null,
primary key(id)
)

CREATE TABLE IF NOT EXISTS bbb(
id int not null,
primary key(id)
)

CREATE TABLE IF NOT EXISTS ccc(
id int not null,
primary key(id)
)
