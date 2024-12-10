-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_rewards ;
USE kraken_rewards ;

-- 20240902101457_update_plan_condition_eval.up.sql
ALTER TABLE referral_plan
    MODIFY `condition_eval` TEXT NULL;
ALTER TABLE referral_plan_instance
    ADD COLUMN IF NOT EXISTS `progress_eval` TEXT NULL;

-- 20240909123555_add_funding_history.up.sql
CREATE TABLE IF NOT EXISTS `funding_history`
(
  `id`                  BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id`             INTEGER UNSIGNED NOT NULL,
  `plan_instance_id`    BIGINT UNSIGNED NOT NULL,
  `asset_id`            SMALLINT UNSIGNED NOT NULL,
  `first_deposit`       BIGINT(20) NOT NULL DEFAULT UNIX_TIMESTAMP(),
  `last_deposit`        BIGINT(20) NOT NULL DEFAULT UNIX_TIMESTAMP(),
  `num_deposits`        INTEGER UNSIGNED NOT NULL,
  `funding_usd_amount`  BIGINT(20) NOT NULL,
  `funding_usd_scale`   TINYINT UNSIGNED NOT NULL,
  `created_at`          BIGINT(20) NOT NULL DEFAULT UNIX_TIMESTAMP(),
  `updated_at`          BIGINT(20) NOT NULL DEFAULT UNIX_TIMESTAMP(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_plan_instance_id_asset_id` (`plan_instance_id`, `asset_id`)
);

-- 20240923102821_legacy_plans.up.sql
ALTER TABLE `referral_plan`
    ADD COLUMN IF NOT EXISTS `condition_legacy` BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE `referral_plan_instance`
    ADD COLUMN IF NOT EXISTS `progress_legacy` BOOLEAN NOT NULL DEFAULT TRUE;
