-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, company_accounts.deposits when making table changes. Table name is enough
CREATE DATABASE IF NOT EXISTS employee ;
USE employee ;

CREATE TABLE tb1(
  id int not null auto_increment,
  name varchar(256) not null,
  sex enum('M','F') not null,
) Engine = MyRocks;
