ALTER TABLE loan_history ADD COLUMN IF NOT EXISTS interest_rate bigint(20) DEFAULT 0;
ALTER TABLE loans ADD COLUMN IF NOT EXISTS orig_interest_rate bigint(20) DEFAULT 0;
