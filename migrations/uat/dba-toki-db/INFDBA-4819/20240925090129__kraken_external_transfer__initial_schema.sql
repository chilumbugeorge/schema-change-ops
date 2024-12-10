-- Kyriba initiated KIA transfers
CREATE TABLE `kyriba_kia_transfers`
(
    `id`                            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    -- Kyriba transfer ID
    `kyriba_id`                     VARCHAR(255) NOT NULL,
    -- Payment instruction ID PmtInfId
    `payment_instruction_id`        VARCHAR(255) NOT NULL,
    -- PAIN 001 info ID
    `pain001_info_id`               BIGINT UNSIGNED NOT NULL,
    -- From Kraken user ID
    `from_user_id`                  INTEGER UNSIGNED,
    -- To Kraken user ID
    `to_user_id`                    INTEGER UNSIGNED,
    -- Asset to transfer. Asset class is always currency
    `asset`                         SMALLINT(5),
    -- Amount scale
    `amount_scale`                  TINYINT UNSIGNED,
    -- Amount high part
    `amount_high`                   BIGINT,
    -- Amount low part
    `amount_low`                    BIGINT,
    -- Internal status
    `status`                        TINYINT UNSIGNED NOT NULL,
    -- Status that has been sent to Kyriba
    `kyriba_status`                 TINYINT UNSIGNED,
    -- Approval request ID
    `approval_id`                   VARCHAR(255),
    -- Business event ID. Maps to treasury master tag, subtype,
    -- and product ID
    `business_event_id`             VARCHAR(255),
    -- AUDIT data
    `created_at`                    BIGINT(20) NOT NULL,
    `updated_at`                    BIGINT(20) NOT NULL,
    UNIQUE (`kyriba_id`)
);

-- PAIN001 XML file info
CREATE TABLE `pain001_info`
(
    `id`                            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    -- Message ID
    `message_id`                    VARCHAR(255) NOT NULL,
    -- Message name ID (filename)
    `message_name_id`               VARCHAR(255) NOT NULL,
    -- AUDIT data
    `created_at`                    BIGINT(20) NOT NULL,
    `updated_at`                    BIGINT(20) NOT NULL,
    UNIQUE (`message_id`)
);
