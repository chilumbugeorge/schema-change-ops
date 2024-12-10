CREATE TABLE allocations (    
 id BIGINT UNSIGNED NOT NULL,    
 set_id INT UNSIGNED NOT NULL,    
 asset_id INT UNSIGNED NOT NULL,    
 weight INT UNSIGNED NOT NULL,
 PRIMARY KEY(id)
);

CREATE TABLE sets (    
id BIGINT UNSIGNED NOT NULL,    
name VARCHAR(64) NOT NULL,    
user_id INT UNSIGNED NOT NULL,    
bm_wallet_type INT UNSIGNED NOT NULL,    
bm_wallet_id INT UNSIGNED NOT NULL,
allocation_id BIGINT UNSIGNED  NOT NULL,    
created_at DATETIME NOT NULL, 
last_updated_at DATETIME NOT NULL, 
UNIQUE (name, user_id),
PRIMARY KEY (id)
);
