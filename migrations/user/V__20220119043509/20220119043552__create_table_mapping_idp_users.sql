CREATE TABLE mapping_idp_users (
  id int(11) NOT NULL AUTO_INCREMENT,
  idp_uuid varchar(50) COLLATE utf8_unicode_ci NOT NULL,
  user_id int(11) NOT NULL,
  created_at datetime NOT NULL,
  updated_at datetime NOT NULL,
  PRIMARY KEY (id),
  KEY index_mapping_idp_users_on_user_id (user_id),
  KEY index_mapping_idp_users_on_idp_uuid (idp_uuid)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_unicode_ci;
