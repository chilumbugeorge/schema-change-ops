CREATE TABLE `orders_group` (
  `groupid` bigint(20) UNSIGNED NOT NULL,
  `userid` int(10) unsigned NOT NULL,
  `type` tinyint(4) NOT NULL,
  `status` tinyint(4) NOT NULL DEFAULT 0,
  PRIMARY KEY (`groupid`),
  INDEX `idx_orders_group_status` (`status`),
  INDEX `idx_orders_group_userid` (`userid`)
);
