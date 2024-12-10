-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE TABLE IF NOT EXISTS `counterparty`
(
    `iiban`          VARCHAR(20) NOT NULL,
    `account_number` VARCHAR(25) NOT NULL,
    `account_id`     VARCHAR(36) NOT NULL,
    `created`        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `modified`       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`iiban`, `account_number`, `account_id`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8; 

CREATE TABLE IF NOT EXISTS `transfer_deposits`
(
    `id`             BIGINT(20)     NOT NULL, /* funding id */
    `transaction_id` VARCHAR(36)    NOT NULL, /* transaction id at payment provider */
    `gateway`        INT(2)         NOT NULL,
    `amount`         DECIMAL(15, 2) DEFAULT 0,
    `iiban`          VARCHAR(64) DEFAULT NULL,
    `asset`          VARCHAR(4)  NOT NULL,
    `counterparty`   VARCHAR(36) NOT NULL,
    `created`        TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `modified`       TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `transaction_id` (`transaction_id`),
    KEY `iiban` (`iiban`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8; 
