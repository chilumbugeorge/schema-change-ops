DROP TABLE IF EXISTS sets;
CREATE TABLE sets (
id BIGINT UNSIGNED NOT NULL,
name VARCHAR(64) NOT NULL,
user_id INT UNSIGNED NOT NULL,
bm_wallet_type TINYINT UNSIGNED NOT NULL,
bm_wallet_id SMALLINT UNSIGNED NOT NULL,
created_at DATETIME(3) NOT NULL,
last_updated_at DATETIME(3) NOT NULL,
UNIQUE (name, user_id),
UNIQUE (user_id, bm_wallet_id),
PRIMARY KEY (id)
);

DROP TABLE IF EXISTS allocations;
CREATE TABLE allocations (
set_id BIGINT UNSIGNED NOT NULL,
asset_id INT UNSIGNED NOT NULL,
weight DECIMAL(24,12) NOT NULL,
PRIMARY KEY (set_id, asset_id)
);
