-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough

CREATE DATABASE IF NOT EXISTS kraken_pay_test;
CREATE USER IF NOT EXISTS `kraken_pay_test`@`10.177.%` IDENTIFIED BY PASSWORD '*98F0FE5CCA731AE6B07D3A4A26BBDE93CABEA282';
GRANT SELECT, INSERT, DELETE, UPDATE, DELETE, CREATE, ALTER, INDEX ON kraken_pay_test.* TO `kraken_pay_test`@`10.177.%`;
FLUSH PRIVILEGES;
