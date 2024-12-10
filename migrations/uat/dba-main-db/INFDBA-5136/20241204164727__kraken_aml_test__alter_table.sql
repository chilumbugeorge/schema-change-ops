USE kraken_aml_test;
ALTER TABLE verify_request ADD COLUMN `retry_attempts` tinyint(3) unsigned NOT NULL DEFAULT 0;

ALTER TABLE kyc_flow_simulation_specs DROP INDEX IF EXISTS kyc_flow_simulation_spec_hash;