--add your migration sql commands below
drop table if exists employee;
create table employee (
    id int unsigned not null,
    name varchar(32) not null,
    primary key(id)
) engine=innodb;
