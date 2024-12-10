-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_fsgv2_test ;
USE kraken_fsgv2_test ;

CREATE TABLE IF NOT EXISTS deposit_accounts
(
    id             BIGINT PRIMARY KEY,
    vendor_kind    INT          NOT NULL,
    vendor_variant VARCHAR(64)  DEFAULT '',
    account_number VARCHAR(42)  NOT NULL, # Max length of an IBAN with spaces
    status         TINYINT      NOT NULL DEFAULT 0, # "Unclaimed" = 0, "Claimed" = 1
    iiban          VARCHAR(19) NULL,     # max length of iiban
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    modified_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX(vendor_kind, vendor_variant, account_number, status),
    INDEX(vendor_kind, vendor_variant, iiban)
);
