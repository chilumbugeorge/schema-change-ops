-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
CREATE OR REPLACE TABLE categories (
    id               INT SIGNED        NOT NULL,
    name             VARCHAR(64)       NOT NULL,
    last_updated_at  DATETIME(3)       NOT NULL,
    next_update_time DATETIME(3)       NOT NULL,
    status           TINYINT UNSIGNED  NOT NULL,

    PRIMARY KEY (id),
    UNIQUE KEY `name` (`name`)
);

CREATE OR REPLACE TABLE category_allocations (
    category_id INT SIGNED       NOT NULL,
    asset_id    INT UNSIGNED     NOT NULL,
    weight      DECIMAL(24,12)   NOT NULL,
    PRIMARY KEY (category_id, asset_id)
);

