CREATE TABLE `kyc_flow` (
  `user_id` int(10) unsigned NOT NULL,
  `flow_id` int(10) unsigned NOT NULL,
  `data` blob DEFAULT NULL,
  `created_at` timestamp(6) NOT NULL DEFAULT NOW(),
  `updated_at` timestamp(6) NOT NULL DEFAULT NOW(),
  PRIMARY KEY (`user_id`, `flow_id`),
  INDEX kyc_flow_user_id (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4; 


CREATE TABLE `kyc_flows` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(128) NOT NULL,
  PRIMARY KEY (`id`, `name`),
  INDEX kyc_flow_id (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
