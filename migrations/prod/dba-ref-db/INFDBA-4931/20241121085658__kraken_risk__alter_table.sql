ALTER TABLE kraken_sardine_session_scores
    DROP INDEX IF EXISTS transaction_id_idx, -- drops the unique index on transaction_id
    ADD INDEX IF NOT EXISTS transaction_id_idx (transaction_id); -- non-unique index
