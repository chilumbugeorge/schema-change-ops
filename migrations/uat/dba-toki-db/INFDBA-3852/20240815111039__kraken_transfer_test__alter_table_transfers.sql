--Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema.
--***NOTE: If INFDBA has migrations for multiple DB schemas, create a migration file for each DB schema under the same INFDBA value

ALTER TABLE `transfers` ADD `batch_index` INT UNSIGNED NULL DEFAULT NULL;
