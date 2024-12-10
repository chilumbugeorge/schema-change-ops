-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
ALTER TABLE sets 
  ADD COLUMN category_id INT SIGNED NULL,
  ADD COLUMN dynamic_rebalance_enabled BOOL NULL;
