-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_aaa_test ;
USE kraken_aaa_test ;

alter table `company_az` 
   add column `branch` varchar(16);
