-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_fsg_custody ;
USE kraken_fsg_custody ;

ALTER TABLE PendingCustodyTransfer ADD COLUMN IF NOT EXISTS vout INT NULL DEFAULT NULL;
