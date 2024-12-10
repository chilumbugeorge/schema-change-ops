USE kraken_transfer;

ALTER TABLE `transfers` MODIFY equiv_amount DECIMAL(46,10) DEFAULT NULL;
