-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
create index if not exists scheduled_actions_bundle_id ON scheduled_actions (action_bundle_top_up_bundle_id);
