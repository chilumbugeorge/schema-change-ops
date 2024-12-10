--add your migration sql commands below
alter table employee add column sex enum('m','f','o') default 'o';
