--add your migration sql commands below
drop table employee;
create table employee (
    id int unsigned not null,
    name varchar(256) not null,
    sex enum('m','f','o') default 'o',
    primary key(id)
) engine = memory;
