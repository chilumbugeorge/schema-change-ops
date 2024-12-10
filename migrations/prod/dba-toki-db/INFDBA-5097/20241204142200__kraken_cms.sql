CREATE TABLE IF NOT EXISTS case_attribute (
    case_id INT UNSIGNED NOT NULL,
    `name` VARCHAR(30) NOT NULL,
    s_value VARCHAR(64) DEFAULT NULL,
    n_value BIGINT SIGNED DEFAULT NULL,
    INDEX index_case (case_id),
    INDEX index_string_attribute (`name`, s_value),
    INDEX index_numeric_attribute (`name`, n_value)
) ENGINE = InnoDB;

ALTER TABLE `case`
ADD COLUMN IF NOT EXISTS sla_start TIMESTAMP NULL DEFAULT NULL,
ADD COLUMN IF NOT EXISTS sla_stop TIMESTAMP NULL DEFAULT NULL;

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
WHERE c.case_id = u.case_id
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
WHERE c.case_id = u.case_id
  AND u.rownum = 1;
