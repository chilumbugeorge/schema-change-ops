-- Update sla_start to last time case was queued
UPDATE `case` c, (
  SELECT 
    case_id,
    timestamp,
    ROW_NUMBER() OVER (PARTITION BY case_id ORDER BY timestamp DESC) rownum
  FROM case_audit_log
  WHERE
    attribute = "Status"
    AND new_value LIKE '% (queued)'
) u
SET c.sla_start = u.timestamp
WHERE 
  c.sla_start IS NULL
  AND c.case_id = u.case_id
  AND u.rownum = 1;

-- Update sla_stop to first time case was in not-queued after `sla_start`
UPDATE `case` c, (
  SELECT 
    a.case_id,
    a.timestamp,
    ROW_NUMBER() OVER (PARTITION BY a.case_id ORDER BY a.timestamp ASC) rownum
  FROM case_audit_log a
    JOIN `case` c USING(case_id) 
  WHERE
    a.attribute = "Status"
    AND a.new_value NOT LIKE '% (queued)'
    AND a.timestamp > c.sla_start
) u
SET c.sla_stop = u.timestamp
WHERE 
  c.sla_stop IS NULL
  AND c.case_id = u.case_id
  AND u.rownum = 1;
