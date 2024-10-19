CREATE DATABASE if not exists `percona` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

USE percona;

CREATE TABLE IF NOT EXISTS `dsns` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `parent_id` int(11) DEFAULT NULL,
  `dsn` varchar(255) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
