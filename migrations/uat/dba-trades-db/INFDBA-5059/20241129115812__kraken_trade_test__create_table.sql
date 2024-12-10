USE kraken_trade_test ;

CREATE TABLE IF NOT EXISTS `open_orders_equities`
(
    `id`              bigint(20)           NOT NULL,
    `lastupdate`      bigint(20)           NOT NULL DEFAULT 0,
    `refid`           bigint(20)           NOT NULL DEFAULT 0,
    `userref`         bigint(20)                    DEFAULT NULL,
    `userid`          int(10) unsigned     NOT NULL,
    `version`         tinyint(4)           NOT NULL,
    `status`          tinyint(4)           NOT NULL DEFAULT 0,
    `flags`           int(10) unsigned     NOT NULL DEFAULT 0,
    `starts`          timestamp            NOT NULL DEFAULT '0000-00-00 00:00:00',
    `expires`         timestamp            NOT NULL DEFAULT '0000-00-00 00:00:00',
    `link`            bigint(20) unsigned  NOT NULL DEFAULT 0,
    `aclass`          tinyint(4)           NOT NULL,
    `asset`           smallint(5) unsigned NOT NULL,
    `type`            tinyint(3) unsigned  NOT NULL,
    `ordertype`       tinyint(4)           NOT NULL,
    `leverage`        tinyint(4)           NOT NULL,
    `orderflags`      bigint(20) unsigned  NOT NULL DEFAULT 0,
    `position`        bigint(20)           NOT NULL DEFAULT 0,
    `volume`          bigint(20)           NOT NULL DEFAULT 0,
    `volexecuted`     bigint(20)           NOT NULL DEFAULT 0,
    `price`           bigint(20)           NOT NULL DEFAULT 0,
    `price2`          bigint(20)           NOT NULL DEFAULT 0,
    `eordertype`      tinyint(4)                    DEFAULT NULL,
    `eorderflags`     bigint(20) unsigned  NOT NULL DEFAULT 0,
    `eprice`          bigint(20)           NOT NULL DEFAULT 0,
    `eprice2`         bigint(20)           NOT NULL DEFAULT 0,
    `cost`            bigint(20)           NOT NULL DEFAULT 0,
    `fee`             bigint(20)           NOT NULL DEFAULT 0,
    `val`             bigint(20)                    DEFAULT NULL,
    `val2`            bigint(20)                    DEFAULT NULL,
    `price3`          bigint(20)           NOT NULL DEFAULT 0,
    `extordid`        bigint(20)           NOT NULL DEFAULT 0,
    `pricedecimals`   tinyint(4)           NOT NULL DEFAULT 0,
    `costdecimals`    tinyint(4)           NOT NULL DEFAULT 0,
    `userref2`        bigint(20)                    DEFAULT NULL,
    `senderid`        bigint(20)                    DEFAULT NULL,
    `senderid2`       bigint(20)                    DEFAULT NULL,
    `vendor_id`       TINYINT UNSIGNED     NOT NULL,
    `vendor_order_id` VARCHAR(128)         NOT NULL,
    PRIMARY KEY (`id`),
    KEY `userid` (`userid`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb3
  COLLATE = utf8mb3_general_ci;

CREATE TABLE IF NOT EXISTS `closed_orders_equities`
(
    `id`              bigint(20) unsigned  NOT NULL,
    `dayofweek`       tinyint(1)           NOT NULL DEFAULT dayofweek(current_timestamp()),
    `refid`           bigint(20) unsigned  NOT NULL DEFAULT 0,
    `userref`         bigint(20)                    DEFAULT NULL,
    `userid`          int(10) unsigned     NOT NULL,
    `version`         tinyint(4)           NOT NULL,
    `status`          tinyint(4)           NOT NULL DEFAULT 0,
    `reason`          int(11)              NOT NULL DEFAULT 0,
    `closetime`       bigint(20) unsigned  NOT NULL,
    `flags`           int(10) unsigned     NOT NULL DEFAULT 0,
    `starts`          timestamp            NOT NULL DEFAULT '0000-00-00 00:00:00',
    `expires`         timestamp            NOT NULL DEFAULT '0000-00-00 00:00:00',
    `link`            bigint(20) unsigned  NOT NULL DEFAULT 0,
    `aclass`          tinyint(4)           NOT NULL,
    `asset`           smallint(5) unsigned NOT NULL,
    `type`            tinyint(3) unsigned  NOT NULL,
    `ordertype`       tinyint(4)           NOT NULL,
    `leverage`        tinyint(4)           NOT NULL,
    `orderflags`      bigint(20) unsigned  NOT NULL DEFAULT 0,
    `position`        bigint(20)           NOT NULL DEFAULT 0,
    `volume`          bigint(20)           NOT NULL DEFAULT 0,
    `volexecuted`     bigint(20)           NOT NULL DEFAULT 0,
    `price`           bigint(20)           NOT NULL DEFAULT 0,
    `price2`          bigint(20)           NOT NULL DEFAULT 0,
    `eordertype`      tinyint(4)                    DEFAULT NULL,
    `eorderflags`     bigint(20) unsigned  NOT NULL DEFAULT 0,
    `eprice`          bigint(20)           NOT NULL DEFAULT 0,
    `eprice2`         bigint(20)           NOT NULL DEFAULT 0,
    `cost`            bigint(20)           NOT NULL DEFAULT 0,
    `fee`             bigint(20)           NOT NULL DEFAULT 0,
    `val`             bigint(20)                    DEFAULT NULL,
    `val2`            bigint(20)                    DEFAULT NULL,
    `price3`          bigint(20)           NOT NULL DEFAULT 0,
    `extordid`        bigint(20)           NOT NULL DEFAULT 0,
    `pricedecimals`   tinyint(3) unsigned  NOT NULL DEFAULT 0,
    `costdecimals`    tinyint(3) unsigned  NOT NULL DEFAULT 0,
    `userref2`        bigint(20)                    DEFAULT NULL,
    `senderid`        bigint(20)                    DEFAULT NULL,
    `senderid2`       bigint(20)                    DEFAULT NULL,
    `vendor_id`       TINYINT UNSIGNED     NOT NULL,
    `vendor_order_id` VARCHAR(128)         NOT NULL,
    PRIMARY KEY (`id`, `dayofweek`),
    UNIQUE KEY `userid` (`userid`, `closetime`, `dayofweek`),
    UNIQUE KEY `userid_2` (`userid`, `id`, `dayofweek`),
    KEY `userref` (`userid`, `userref`),
    KEY `refid` (`refid`),
    KEY `aclass` (`aclass`, `asset`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb3
  COLLATE = utf8mb3_general_ci
    PARTITION BY HASH (`dayofweek`);

CREATE TABLE IF NOT EXISTS `trades_equities`
(
    `id`                bigint(20)           NOT NULL,
    `userid`            int(10) unsigned     NOT NULL,
    `orderid`           bigint(20)           NOT NULL,
    `reftradeid`        bigint(20)                    DEFAULT NULL,
    `consolidateparent` bigint(20)                    DEFAULT NULL,
    `exchange`          char(4)              NOT NULL DEFAULT '',
    `exsite`            tinyint(3) unsigned  NOT NULL DEFAULT 0,
    `exnode`            smallint(5) unsigned NOT NULL DEFAULT 0,
    `otxid`             bigint(20) unsigned  NOT NULL,
    `aclass`            tinyint(4)           NOT NULL,
    `asset`             smallint(5) unsigned NOT NULL,
    `flags`             int(10) unsigned     NOT NULL,
    `price`             bigint(20)           NOT NULL,
    `cost`              bigint(20)           NOT NULL,
    `fee`               bigint(20)           NOT NULL,
    `exprice`           bigint(20)           NOT NULL DEFAULT 0,
    `excost`            bigint(20)           NOT NULL DEFAULT 0,
    `volume`            bigint(20)           NOT NULL DEFAULT 0,
    `margin`            bigint(20)           NOT NULL DEFAULT 0,
    `leverage`          tinyint(4)           NOT NULL DEFAULT 0,
    `roottrade`         tinyint(3) unsigned           DEFAULT NULL,
    `tradeid`           bigint(20)                    DEFAULT 0,
    `pricedecimals`     tinyint(4)           NOT NULL DEFAULT 0,
    `costdecimals`      tinyint(4)           NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    KEY `userid` (`userid`, `flags`),
    KEY `orderid` (`orderid`),
    KEY `reftradeid` (`reftradeid`),
    KEY `roottrade` (`userid`, `roottrade`),
    KEY `tradeid` (`aclass`, `asset`, `tradeid`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb3
  COLLATE = utf8mb3_general_ci;

CREATE TABLE IF NOT EXISTS `outbox_equities_gateway_s0`
(
    `id`      BIGINT UNSIGNED NOT NULL PRIMARY KEY AUTO_INCREMENT,
    `key`     VARBINARY(255),           -- ignore-lint Part of the outbox framework
    `payload` BLOB            NOT NULL, -- ignore-lint Part of the outbox framework
    `headers` BLOB                      -- ignore-lint Part of the outbox framework
); -- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
