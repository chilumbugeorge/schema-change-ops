-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough

ALTER TABLE `balance`
DROP IF EXISTS `system_created_at`,
DROP IF EXISTS `system_updated_at`,
DROP IF EXISTS `digest`;
