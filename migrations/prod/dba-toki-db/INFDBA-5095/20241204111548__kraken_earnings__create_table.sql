-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS kraken_earnings ;
USE kraken_earnings ;

CREATE TABLE IF NOT EXISTS `remediation_forecasts` (
    -- Unique ID used for updates
    `id`                            BIGINT UNSIGNED NOT NULL PRIMARY KEY AUTO_INCREMENT,
    -- The encoded form of the approval id like `72226f02-b2c3-4f43-b061-ed33b6dcc981`
    `approval_id`                   VARCHAR(64) NOT NULL,
    -- Changes made to the strategies for this remediation
    `patch`                         JSON NOT NULL,
    -- The ecc feedback as computed by projector before passing on to jobs
    projector_feedback              JSON NOT NULL,
    -- Result of the remediation forecast
    `report`                        JSON,

    -- AUDIT data
    `created_at`                    BIGINT(20) NOT NULL,
    `updated_at`                    BIGINT(20) NOT NULL
);
