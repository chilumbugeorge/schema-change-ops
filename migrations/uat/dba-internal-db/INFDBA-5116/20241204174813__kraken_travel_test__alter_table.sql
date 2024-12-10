-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_travel_test ;
USE kraken_travel_test ;

ALTER TABLE screening_whitelist
    MODIFY reason ENUM (
        'initially_whitelisted',
        'pii_match_withdrawal',
        'pii_match_deposit',
        'added_in_ecc',
        'satoshi_test_completed',
        'self_attestation',
        'hosted_custody_declared',
        'hosted_custody_found'
        ) NOT NULL;
