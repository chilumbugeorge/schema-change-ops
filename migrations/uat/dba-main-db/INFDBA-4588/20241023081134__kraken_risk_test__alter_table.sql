-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
ALTER TABLE kraken_sardine_session_scores
ADD COLUMN IF NOT EXISTS feedback_id BINARY(16) NULL DEFAULT NULL,
ADD COLUMN IF NOT EXISTS transaction_id VARCHAR(100) NULL DEFAULT NULL,
ADD UNIQUE INDEX transaction_id_idx (transaction_id),
ADD INDEX session_key_idx (session_key),
ADD INDEX userid_received_at_idx (userid, received_at);
