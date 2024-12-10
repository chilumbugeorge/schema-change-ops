USE kraken_transfer_test;

UPDATE `transfers` SET equiv_amount = NULL;

ALTER TABLE `transfers` MODIFY
    equiv_amount DECIMAL(46, 10) DEFAULT NULL;
