-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
ALTER TABLE audit_balances DROP FOREIGN KEY `fk_audit_balances_audit_task_id`;

