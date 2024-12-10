-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough

ALTER TABLE
    alerts_poll
    MODIFY COLUMN
        `vendor` enum(
        'chainalysis',
        'elliptic',
        'hummingbird',
        'hummingbird_reprocess'
        )
        NOT NULL;

INSERT INTO alerts_poll (vendor, last_started_at) VALUES ('hummingbird_reprocess', '2023-12-01 00:00:00');
