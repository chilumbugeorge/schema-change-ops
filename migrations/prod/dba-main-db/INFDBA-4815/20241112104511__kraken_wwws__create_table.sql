-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE TABLE `account_recovery_token` (
  `userid` int(10) unsigned NOT NULL,
  `token` binary(33) NOT NULL,
  `email_link_expires_at` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00',
  `form_submit_expires_at` timestamp NOT NULL DEFAULT '0000-00-00 00:00:00', 
  PRIMARY KEY (`userid`),
  UNIQUE KEY `token` (`token`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
