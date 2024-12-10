USE kraken_risk_test;

ALTER TABLE kraken_sardine_session_scores
    DROP FOREIGN KEY kraken_sardine_session_scores_ibfk_1,
    DROP FOREIGN KEY kraken_sardine_session_scores_ibfk_2,
    DROP COLUMN flow_id;

DROP TABLE kraken_sardine_session_feedback;
