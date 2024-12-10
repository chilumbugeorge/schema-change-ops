--add your migration sql commands below
create table dept (
    id int unsigned not null auto_increment,
    name varchar(256) not null,
    sex enum('m','f','o') default 'o',
    primary key(id)
);
