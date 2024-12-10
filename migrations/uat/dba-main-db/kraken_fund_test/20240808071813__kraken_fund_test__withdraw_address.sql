--add your migration sql commands below
ALTER TABLE withdraw_address ADD COLUMN IF NOT EXISTS description BLOB DEFAULT NULL;
