CREATE TABLE IF NOT EXISTS `withdrawal_status`
(
    `id`                   BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,

    `asset_id`             INT UNSIGNED                   NOT NULL,
    `asset_name`           VARCHAR(16)                   NOT NULL,
    `amount`               VARCHAR(64)                   NOT NULL,
    `funding_reference_id` INT UNSIGNED                   NOT NULL,
    `tx_hash`              VARCHAR(128)                   NOT NULL, -- onchain_id in Transaction Rust struct
    `tx_timestamp`         DATETIME                       NOT NULL,
    `to_address`           VARCHAR(128)                   NOT NULL,
    `is_eligible`          BOOLEAN                        NULL, -- NULL means that the eligibility check failed or has not completed
    `user_id`              INT UNSIGNED                   NOT NULL,
    `beneficiary`          BLOB                           NULL, -- stored encrypted, similarly as in Withdrawal event
    CONSTRAINT `withdrawal_status_uc` UNIQUE (`asset_id`, `funding_reference_id`),
    INDEX `withdrawal_status_asset_name_tx_hash` (`asset_name`, `tx_hash`)
) ENGINE = InnoDB;
-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
