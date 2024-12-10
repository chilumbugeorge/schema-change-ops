ALTER TABLE `apikeys`
ADD COLUMN `notified` timestamp NULL DEFAULT NULL AFTER `lastused`;
