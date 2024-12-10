-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_risk_test ;
USE kraken_risk_test ;

CREATE TABLE IF NOT EXISTS kraken_sardine_session_feedback (
    flow_id BINARY(16) PRIMARY KEY,
    transaction_id VARCHAR(100) NULL DEFAULT NULL UNIQUE,

    INDEX idx_transaction_id (transaction_id)
);

ALTER TABLE kraken_sardine_session_scores
    ADD COLUMN flow_id BINARY(16) NULL DEFAULT NULL,
    ADD CONSTRAINT FOREIGN KEY (flow_id) REFERENCES kraken_sardine_session_feedback (flow_id),
    DROP INDEX transaction_id_idx, -- drops the unique index on transaction_id
    ADD INDEX transaction_id_idx (transaction_id); -- non-unique index
