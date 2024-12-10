-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
ALTER TABLE `scheduled_actions`
ADD COLUMN `action_bundle_top_up_bundle_id` VARCHAR(100)
,ADD COLUMN `action_bundle_top_up_amount` VARCHAR(100)
,ADD COLUMN `action_bundle_top_up_asset` VARCHAR(32)
,ADD KEY scheduled_actions_bundle_id(action_bundle_top_up_bundle_id);
