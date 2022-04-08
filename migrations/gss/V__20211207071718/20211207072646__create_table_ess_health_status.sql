CREATE TABLE ess_health_status (
id int unsigned not null auto_increment,
last_executed_at timestamp NOT NULL,
health_details_id int DEFAULT NULL,
primary key(ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO ess_health_status (id, last_executed_at, health_details_id) VALUES(1, now(), 0);
