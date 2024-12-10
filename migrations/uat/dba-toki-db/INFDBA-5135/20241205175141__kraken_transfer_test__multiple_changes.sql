-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_transfer_test ;
USE kraken_transfer_test ;

DROP TABLE IF EXISTS `paylink_codes`;

CREATE TABLE IF NOT EXISTS `paylink_codes`
(
    `id`                    BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `transfer_request_id`   BIGINT UNSIGNED NOT NULL,
    `view_code`             VARCHAR(36) NOT NULL,
    `claim_code`            BLOB NOT NULL,
    `claimed`               BOOLEAN NOT NULL DEFAULT FALSE,
    `created_at`            BIGINT(20) NOT NULL DEFAULT UNIX_TIMESTAMP(),
    `expires_at`            BIGINT(20) NOT NULL,
    `claimed_at`            BIGINT(20),
    PRIMARY KEY (`id`),
    UNIQUE KEY (`view_code`)
);
