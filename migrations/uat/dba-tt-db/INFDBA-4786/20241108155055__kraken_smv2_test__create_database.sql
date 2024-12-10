-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
DROP TABLE IF EXISTS `liquidation_users`;
CREATE TABLE `liquidation_users` (
`userid` int(10) unsigned NOT NULL,
– user margin status –
`status` smallint(5) unsigned NOT NULL DEFAULT 11,
– last time status was updated –
`last_modified` bigint(20) unsigned NOT NULL DEFAULT 0,
– pk –
PRIMARY KEY (`userid`)
);

