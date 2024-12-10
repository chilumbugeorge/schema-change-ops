-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough

create table if not exists jobs (
    `id`                BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `name`              VARCHAR(64) NOT NULL,
    `params`            TEXT,
    `description`       VARCHAR(1024),
    `trigger_type`      VARCHAR(64) NOT NULL,
    `selector`          TEXT,
    `selector_context`  TEXT,
    `start_at`          BIGINT(20),
    `progress`          BIGINT NOT NULL,
    `cancel`            BOOLEAN NOT NULL,
    `done`              BOOLEAN NOT NULL,
    `created_at`        BIGINT(20) NOT NULL,
    `updated_at`        BIGINT(20) NOT NULL
);

create index if not exists `idx_jobs_done_trigger_type` ON `jobs` (`done`, `trigger_type`);

create table if not exists user_tasks (
    `id`            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    `job_id`        BIGINT UNSIGNED NOT NULL,
    `user_id`       INTEGER UNSIGNED NOT NULL,
    `name`          VARCHAR(64) NOT NULL,
    `params`        TEXT,
    `status`        VARCHAR(16),
    `report`        TEXT,
    `created_at`    BIGINT(20) NOT NULL,
    `updated_at`    BIGINT(20) NOT NULL,
    UNIQUE(`job_id`, `user_id`)
);

create index if not exists `idx_user_tasks_job_id_status` ON `user_tasks` (`job_id`, `status`);
