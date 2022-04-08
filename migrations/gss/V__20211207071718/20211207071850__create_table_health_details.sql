CREATE TABLE health_details (
  id int unsigned  NOT NULL AUTO_INCREMENT,
  health_details json DEFAULT NULL,
  last_executed_at timestamp NOT NULL,
  health_details_type int DEFAULT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB CHARSET=utf8mb4;
