--add your migration sql commands below
create table employee (
    id int not null,
    first varchar(32) not null,
    last varchar(256) not null,
    sex enum('m','f','o') default 'o',
    UNIQUE KEY unq_last(last)
);
