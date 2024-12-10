-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
grant select, insert, update, delete on kraken_main_test.tos_versions to 'kraken_kyc_rs'@'10.177.%';
grant select, insert, update, delete on kraken_main_test.tos_versions to 'kraken_kyc_rs'@'172.16.%';
flush privileges;

INSERT INTO tos_versions(version, country, section, product, overrides_global) VALUES(2024110101, '', '', 771, 0);

DELETE FROM tos_document_versions WHERE version in (2024091100, 2024091101);
DELETE FROM tos_versions WHERE version in (2024091100, 2024091101);
