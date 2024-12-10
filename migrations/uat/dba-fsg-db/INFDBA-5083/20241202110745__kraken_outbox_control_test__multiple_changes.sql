-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_outbox_control_test ;
USE kraken_outbox_control_test ;

CREATE TABLE IF NOT EXISTS command (
	id INT UNSIGNED NOT NULL AUTO_INCREMENT,
	operation VARCHAR(16) NOT NULL,
	args TEXT NOT NULL,

	PRIMARY KEY (id)
);

