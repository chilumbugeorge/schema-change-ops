CREATE TABLE IF NOT EXISTS kraken_whitelist (
    id INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    userid INT UNSIGNED NOT NULL,
    rule INT UNSIGNED NOT NULL,
    created_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP(3) NOT NULL DEFAULT 0,
    INDEX active_rules_idx (deleted_at, userid),
    UNIQUE active_user_rule_idx (userid, rule, deleted_at)
);
