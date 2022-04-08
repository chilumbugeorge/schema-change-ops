CREATE TABLE IF NOT EXISTS `token` (
  `client_id` varchar(255) NOT NULL,
  `idp` varchar(255) NOT NULL,
  `uuid` varchar(255) NOT NULL,
  `access_token` varchar(2048) NOT NULL,
  `client_secret` varchar(256) NOT NULL,
  `expiration` bigint(20) NOT NULL,
  `is_token_valid` bit(1) NOT NULL,
  `need_refresh` bit(1) NOT NULL,
  `post_url` varchar(1024) NOT NULL,
  `refresh_token` varchar(2048) NOT NULL,
  `refresh_url` varchar(512) NOT NULL,
  `token_type` varchar(32) NOT NULL,
  PRIMARY KEY (`client_id`,`idp`,`uuid`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
