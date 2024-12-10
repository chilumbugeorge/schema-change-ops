USE kraken_aml_test;
CREATE TABLE IF NOT EXISTS `kyc_flow_simulation_specs` (
  `hash` binary(32) PRIMARY KEY NOT NULL,
  `data` blob DEFAULT NULL,
  `created_at` timestamp(6) NOT NULL DEFAULT NOW(),
  INDEX kyc_flow_simulation_spec_hash (`hash`)
);