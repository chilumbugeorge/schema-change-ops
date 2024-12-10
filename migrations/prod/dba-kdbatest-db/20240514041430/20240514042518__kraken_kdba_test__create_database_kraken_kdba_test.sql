create table dbatoki_test(
 id int not null auto_increment,
 first varchar(256) not null,
 last varchar(32) not null,
 sex enum('m','f'),
 primary key(id)
) ENGINE=MEMORY;
