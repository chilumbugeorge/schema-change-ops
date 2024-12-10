-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough

CREATE DATABASE IF NOT EXISTS kraken_xyz_test;

use kraken_xyz_test;

CREATE TABLE IF NOT EXISTS xyz(id int not null primary key); 
