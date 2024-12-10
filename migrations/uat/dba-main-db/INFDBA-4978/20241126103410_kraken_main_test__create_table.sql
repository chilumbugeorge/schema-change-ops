USE kraken_main_test;
CREATE TABLE IF NOT EXISTS outbox_kyt_s0 (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `key` VARBINARY(255),
    payload MEDIUMBLOB,
    headers BLOB,
    PRIMARY KEY (id)
);
