-- Add your migration sql commands below. Make sure all table migrations below belong to the same DB schema
-- DO NOT include database names e.g, kraken_trade_test.closed_oders when making table changes. Table name is enough

alter table custody_transfers drop index if exists incoming_crypto_withdrawal_fsgref;
alter table custody_transfers add unique key incoming_crypto_withdrawal_fsgref(asset, incoming_crypto_withdrawal_fsgref);
