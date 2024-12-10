-- Create the new table for batch transfers
CREATE TABLE IF NOT EXISTS transfer_batches
(
    `id`                  BIGINT UNSIGNED   NOT NULL AUTO_INCREMENT,
    `approval_id`         BINARY(16)        UNIQUE NOT NULL,
    `status`              TINYINT(4)        NOT NULL,
    `external_file_id`    BIGINT            UNSIGNED NOT NULL,

    PRIMARY KEY (`id`)
);

-- Reference the batch table from transfer requests
ALTER TABLE `transfer_requests` ADD `batch_id` BIGINT UNSIGNED NULL;
