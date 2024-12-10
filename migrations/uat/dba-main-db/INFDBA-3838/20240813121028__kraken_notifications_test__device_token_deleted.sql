--Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema.
--***NOTE: If INFDBA has migrations for multiple DB schemas, create a migration file for each DB schema under the same INFDBA value

CREATE TABLE device_token_deleted
 (
     id              BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
     user_id         INTEGER UNSIGNED NOT NULL,
     token           VARCHAR(255) NOT NULL,
     platform        TINYINT NOT NULL,
     product         TINYINT NOT NULL,
     created_at      BIGINT(20) NOT NULL,
     refreshed_at    BIGINT(20) NOT NULL,
     deleted_at      BIGINT(20) NOT NULL DEFAULT UNIX_TIMESTAMP(),
     PRIMARY KEY (id)
 );
