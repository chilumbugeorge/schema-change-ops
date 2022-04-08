CREATE TABLE IF NOT EXISTS SCHEMA_CHANGE_LOGS (
  id int unsigned not null auto_increment,
  version varchar(32) not null,
  executed_by varchar(32) not null,
  table_schemas varchar(255) not null default '',
  command varchar(32) not null default '',
  script varchar(255) not null default '',
  executed_at datetime not null default current_timestamp,
  primary key(id),
  UNIQUE KEY unq_version_script(version,script)
);
