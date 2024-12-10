
ALTER TABLE accounts
ADD INDEX idx_usertype (usertype),
ADD INDEX idx_domain_usertype (domain, usertype);
