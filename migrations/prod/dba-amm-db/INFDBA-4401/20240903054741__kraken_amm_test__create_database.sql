-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade.closed_oders when making table changes. Table name is enough

create database kraken_amm;

use kraken_amm;

create table account_amm(
  id int not null,
  name varchar(32) not null,
  primary key(id)
);
