CREATE DATABASE IF NOT EXISTS kraken_trade_test;
USE kraken_trade_test;

-- Drop the existing table
DROP TABLE IF EXISTS `open_orders_equities`;

-- Create it with a new name and schema
CREATE TABLE `equities_gateway_open_orders`
(
    `id`            bigint(20)           NOT NULL,
    `lastupdate`    bigint(20)           NOT NULL DEFAULT 0,
    `refid`         bigint(20)           NOT NULL DEFAULT 0,
    `userref`       bigint(20)                    DEFAULT NULL,
    `userid`        int(10) unsigned     NOT NULL,
    `version`       tinyint(4)           NOT NULL,
    `status`        tinyint(4)           NOT NULL DEFAULT 0,
    `flags`         int(10) unsigned     NOT NULL DEFAULT 0,
    `starts`        timestamp            NOT NULL DEFAULT '0000-00-00 00:00:00',
    `expires`       timestamp            NOT NULL DEFAULT '0000-00-00 00:00:00',
    `link`          bigint(20) unsigned  NOT NULL DEFAULT 0,
    `aclass`        tinyint(4)           NOT NULL,
    `asset`         smallint(5) unsigned NOT NULL,
    `type`          tinyint(3) unsigned  NOT NULL,
    `ordertype`     tinyint(4)           NOT NULL,
    `leverage`      tinyint(4)           NOT NULL,
    `orderflags`    bigint(20) unsigned  NOT NULL DEFAULT 0,
    `position`      bigint(20)           NOT NULL DEFAULT 0,
    `volume`        bigint(20)           NOT NULL DEFAULT 0,
    `volexecuted`   bigint(20)           NOT NULL DEFAULT 0,
    `price`         bigint(20)           NOT NULL DEFAULT 0,
    `price2`        bigint(20)           NOT NULL DEFAULT 0,
    `eordertype`    tinyint(4)                    DEFAULT NULL,
    `eorderflags`   bigint(20) unsigned  NOT NULL DEFAULT 0,
    `eprice`        bigint(20)           NOT NULL DEFAULT 0,
    `eprice2`       bigint(20)           NOT NULL DEFAULT 0,
    `cost`          bigint(20)           NOT NULL DEFAULT 0,
    `fee`           bigint(20)           NOT NULL DEFAULT 0,
    `val`           bigint(20)                    DEFAULT NULL,
    `val2`          bigint(20)                    DEFAULT NULL,
    `price3`        bigint(20)           NOT NULL DEFAULT 0,
    `extordid`      bigint(20)           NOT NULL DEFAULT 0,
    `pricedecimals` tinyint(4)           NOT NULL DEFAULT 0,
    `costdecimals`  tinyint(4)           NOT NULL DEFAULT 0,
    `userref2`      bigint(20)                    DEFAULT NULL,
    `senderid`      bigint(20)                    DEFAULT NULL,
    `senderid2`     bigint(20)                    DEFAULT NULL,
    PRIMARY KEY (`id`, `aclass`),
    KEY `userid` (`userid`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb3
  COLLATE = utf8mb3_general_ci;

-- Delete the temporary unused tables
DROP TABLE IF EXISTS `closed_orders_equities`;
DROP TABLE IF EXISTS `trades_equities`;

CREATE TABLE `equities_gateway_vendor`
(
    `order_id`           BIGINT(20) UNSIGNED NOT NULL,
    `vendor_id`          TINYINT UNSIGNED    NOT NULL,
    `vendor_order_id`    VARCHAR(128)        NOT NULL,
    `system_inserted_at` TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP() ON UPDATE CURRENT_TIMESTAMP(),
    `system_updated_at`  TIMESTAMP           NOT NULL DEFAULT CURRENT_TIMESTAMP() ON UPDATE CURRENT_TIMESTAMP(),
    PRIMARY KEY (`order_id`)
);
