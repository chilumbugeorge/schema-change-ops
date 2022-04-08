UPDATE templates SET connection_priority='["LAN"]' where lanip_enabled=true and connection_priority is null; 
UPDATE lan_shared_secrets SET connection_priority='["LAN"]' where connection_priority is null;
