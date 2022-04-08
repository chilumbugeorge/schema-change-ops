CREATE TABLE timezones (
id int(10) unsigned NOT NULL AUTO_INCREMENT,
timezone_id varchar(36) DEFAULT NULL,
dst_valid bit(1) DEFAULT NULL,
dst_active bit(1) DEFAULT NULL,
dst_next_change_date_time_in_utc timestamp NULL DEFAULT NULL,
created_at timestamp NULL DEFAULT NULL,
updated_at timestamp NULL DEFAULT NULL,
PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
