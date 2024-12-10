create table dbatoki_test(
 id int not null auto_increment,
 first varchar(256) not null,
 last varchar(32) not null,
 sex enum('m','f'),
 primary key(id)
) ENGINE=MEMORY;

CREATE TABLE dbtest_toki_child (
    id INT,
    parent_id INT,
    INDEX par_ind (parent_id),
    FOREIGN KEY (parent_id)
        REFERENCES dbatoki_test(id)
        ON DELETE CASCADE
) ENGINE=INNODB;

CREATE TABLE account ( 
acct_num INT, 
amount DECIMAL(10,2)
);

CREATE VIEW v_account (account) AS SELECT amount;

CREATE TRIGGER ins_sum BEFORE INSERT ON account
       FOR EACH ROW SET @sum = @sum + NEW.amount;


delimiter //

CREATE PROCEDURE citycount (IN country CHAR(3), OUT cities INT)
       BEGIN
         SELECT COUNT(*) INTO cities FROM world.city
         WHERE CountryCode = country;
       END//

delimiter ;

CREATE FUNCTION hello (s CHAR(20))
