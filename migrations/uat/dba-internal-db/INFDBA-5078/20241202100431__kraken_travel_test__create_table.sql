-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_travel_test ;
USE kraken_travel_test ;

CREATE TABLE IF NOT EXISTS `satoshi_test`
(
    `id`             BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,

    `user_id`        INT UNSIGNED    NOT NULL,
    `address`        VARCHAR(128)    NOT NULL,
    `asset_id`       INT UNSIGNED    NOT NULL,
    `asset_class`    INT UNSIGNED    NOT NULL,
    `network_name`   VARCHAR(255)    NOT NULL,
    `amount`         DECIMAL(46, 10) NOT NULL,
    `expires_at`     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `fsg_reference`  BIGINT          NULL,

    INDEX `satoshi_test_user_id_idx` (`user_id`, `address`),
    INDEX `satoshi_test_address_idx` (`address`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8;
