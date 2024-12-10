-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough
ALTER TABLE `self_service_workflows`
MODIFY service ENUM('plaid-us', 'cbit', 'monoova', 'worldpay')
COMMENT 'name of service that will handle the workflow, can be extended without self-service updates';
