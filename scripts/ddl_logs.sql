CREATE TABLE IF NOT EXISTS DDL_LOGS (
  id int unsigned not null auto_increment,
  version bigint unsigned not null,
  executed_by varchar(20) not null,
  table_schemas varchar(255) not null default '',
  command varchar(20) not null default '',
  script varchar(255) not null default '',
  executed_at datetime not null default current_timestamp,
  primary key(id),
  UNIQUE KEY unq_version(version)
);
