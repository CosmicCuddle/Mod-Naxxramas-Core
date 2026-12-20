-- CosmicCuddle — read-only preflight for the 27-table candidate.
-- Use ONLY a restored disposable copy, before creating candidate tables.
-- No mutations, no receipt payloads, no character identities.
-- Empty mismatch/collision/trigger result sets are necessary, not sufficient.
-- Compare metadata to pinned Core ddead98be68e5f489a8768f791693afc4c8e12b7.
-- Do not run the candidate automatically from these results.
-- CHECK enforcement must be verified with a disposable constraint test;
-- do not assume a portable session variable for CHECK enforcement.

SELECT DATABASE() AS selected_schema, VERSION() AS mysql_version,
       @@SESSION.sql_mode AS session_sql_mode,
       @@SESSION.foreign_key_checks AS foreign_key_checks,
       @@lower_case_table_names AS lower_case_table_names;

-- Any row: stop; compare exact names, type, engine, full DDL and contents.
-- Case-insensitive comparison intentionally catches case variants.
SELECT TABLE_NAME, TABLE_TYPE, ENGINE
FROM information_schema.TABLES
WHERE TABLE_SCHEMA=DATABASE()
  AND LOWER(TABLE_NAME) IN (
    'ip_alt_reference',
    'ip_alt_operation',
    'ip_alt_active_operation',
    'ip_alt_resolution',
    'ip_alt_travel',
    'ip_alt_purchased_milestone',
    'ip_alt_legacy_authorization',
    'ip_alt_event_observation',
    'ip_alt_trust_scope',
    'ip_alt_trust_generation',
    'ip_alt_trusted_occurrence',
    'ip_alt_trusted_attempt',
    'ip_alt_natural_authority',
    'ip_alt_natural_event',
    'ip_alt_allocation_intent',
    'ip_alt_settlement_intent',
    'cosmic_character_owner_epoch',
    'cosmic_character_owner_active',
    'cosmic_character_owner_release',
    'cosmic_character_money_save',
    'cosmic_character_money_save_check',
    'cosmic_character_full_save',
    'cosmic_character_reference_change',
    'ip_alt_managed_assertion',
    'ip_alt_managed_reserved_fence',
    'ip_alt_managed_cancel',
    'ip_alt_managed_effect')
ORDER BY TABLE_NAME;

-- Expected base tables; missing or non-InnoDB rows require review.
WITH expected AS (
    SELECT 'characters' AS table_name
    UNION ALL SELECT 'character_settings'
    UNION ALL SELECT 'character_queststatus'
    UNION ALL SELECT 'character_queststatus_rewarded'
)
SELECT e.table_name AS expected_table, t.TABLE_NAME AS actual_table, t.TABLE_TYPE, t.ENGINE
FROM expected e
LEFT JOIN information_schema.TABLES t
  ON t.TABLE_SCHEMA=DATABASE() AND BINARY t.TABLE_NAME=BINARY e.table_name
WHERE t.TABLE_NAME IS NULL OR t.TABLE_TYPE<>'BASE TABLE' OR t.ENGINE<>'InnoDB';

-- Exact current base-column contracts. Display widths on older engines
-- may differ; report rather than coerce or auto-fix. No character rows read.
WITH expected AS (
    SELECT 'characters' AS table_name, 'guid' AS column_name, 'int unsigned' AS column_type, 'NO' AS nullable
    UNION ALL SELECT 'characters', 'account', 'int unsigned', 'NO'
    UNION ALL SELECT 'characters', 'money', 'int unsigned', 'NO'
    UNION ALL SELECT 'characters', 'online', 'tinyint unsigned', 'NO'
    UNION ALL SELECT 'characters', 'deleteDate', 'int unsigned', 'YES'
    UNION ALL SELECT 'character_settings', 'guid', 'int unsigned', 'NO'
    UNION ALL SELECT 'character_settings', 'source', 'varchar(40)', 'NO'
    UNION ALL SELECT 'character_settings', 'data', 'text', 'YES'
    UNION ALL SELECT 'character_queststatus', 'guid', 'int unsigned', 'NO'
    UNION ALL SELECT 'character_queststatus', 'quest', 'int unsigned', 'NO'
    UNION ALL SELECT 'character_queststatus', 'status', 'tinyint unsigned', 'NO'
    UNION ALL SELECT 'character_queststatus_rewarded', 'guid', 'int unsigned', 'NO'
    UNION ALL SELECT 'character_queststatus_rewarded', 'quest', 'int unsigned', 'NO'
    UNION ALL SELECT 'character_queststatus_rewarded', 'active', 'tinyint unsigned', 'NO'
)
SELECT e.table_name, e.column_name, e.column_type AS expected_type,
       c.COLUMN_TYPE AS actual_type, e.nullable AS expected_nullable,
       c.IS_NULLABLE AS actual_nullable, c.COLLATION_NAME
FROM expected e
LEFT JOIN information_schema.COLUMNS c ON c.TABLE_SCHEMA=DATABASE()
  AND BINARY c.TABLE_NAME=BINARY e.table_name AND BINARY c.COLUMN_NAME=BINARY e.column_name
WHERE c.COLUMN_NAME IS NULL OR c.COLUMN_TYPE<>e.column_type OR c.IS_NULLABLE<>e.nullable
ORDER BY e.table_name,e.column_name;

-- Compare exact ordered primary keys. Any returned row requires review.
WITH expected AS (
    SELECT 'characters' AS table_name,'guid' AS pk_columns
    UNION ALL SELECT 'character_settings','guid,source'
    UNION ALL SELECT 'character_queststatus','guid,quest'
    UNION ALL SELECT 'character_queststatus_rewarded','guid,quest'
), actual AS (
    SELECT TABLE_NAME,GROUP_CONCAT(COLUMN_NAME ORDER BY ORDINAL_POSITION SEPARATOR ',') AS pk_columns
    FROM information_schema.KEY_COLUMN_USAGE
    WHERE TABLE_SCHEMA=DATABASE() AND CONSTRAINT_NAME='PRIMARY'
      AND TABLE_NAME IN ('characters', 'character_settings', 'character_queststatus', 'character_queststatus_rewarded')
    GROUP BY TABLE_NAME
)
SELECT e.table_name,e.pk_columns AS expected_pk,a.pk_columns AS actual_pk
FROM expected e LEFT JOIN actual a ON BINARY a.TABLE_NAME=BINARY e.table_name
WHERE a.pk_columns IS NULL OR BINARY a.pk_columns<>BINARY e.pk_columns;

-- Inspect receipt source/data collation separately; exact BINARY source
-- comparisons in the runtime are deliberate. Compare to pinned base schema.
SELECT TABLE_NAME,COLUMN_NAME,CHARACTER_SET_NAME,COLLATION_NAME
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA=DATABASE() AND BINARY TABLE_NAME=BINARY 'character_settings'
  AND COLUMN_NAME IN ('source','data');

-- Any trigger may alter protected state or affect candidate DDL; manual review.
SELECT TRIGGER_NAME,EVENT_OBJECT_TABLE,ACTION_TIMING,EVENT_MANIPULATION
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA=DATABASE()
  AND (LOWER(EVENT_OBJECT_TABLE) IN ('characters', 'character_settings', 'character_queststatus', 'character_queststatus_rewarded') OR LOWER(EVENT_OBJECT_TABLE) IN (
    'ip_alt_reference',
    'ip_alt_operation',
    'ip_alt_active_operation',
    'ip_alt_resolution',
    'ip_alt_travel',
    'ip_alt_purchased_milestone',
    'ip_alt_legacy_authorization',
    'ip_alt_event_observation',
    'ip_alt_trust_scope',
    'ip_alt_trust_generation',
    'ip_alt_trusted_occurrence',
    'ip_alt_trusted_attempt',
    'ip_alt_natural_authority',
    'ip_alt_natural_event',
    'ip_alt_allocation_intent',
    'ip_alt_settlement_intent',
    'cosmic_character_owner_epoch',
    'cosmic_character_owner_active',
    'cosmic_character_owner_release',
    'cosmic_character_money_save',
    'cosmic_character_money_save_check',
    'cosmic_character_full_save',
    'cosmic_character_reference_change',
    'ip_alt_managed_assertion',
    'ip_alt_managed_reserved_fence',
    'ip_alt_managed_cancel',
    'ip_alt_managed_effect'))
ORDER BY EVENT_OBJECT_TABLE,TRIGGER_NAME;

-- Foreign-key constraint name conflicts anywhere in selected schema.
SELECT TABLE_NAME,CONSTRAINT_NAME
FROM information_schema.TABLE_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA=DATABASE() AND CONSTRAINT_TYPE='FOREIGN KEY'
  AND (LOWER(CONSTRAINT_NAME) LIKE 'ip!_alt!_%' ESCAPE '!'
    OR LOWER(CONSTRAINT_NAME) LIKE 'cosmic!_%' ESCAPE '!'
    OR LOWER(CONSTRAINT_NAME) LIKE 'trust!_%' ESCAPE '!'
    OR LOWER(CONSTRAINT_NAME) LIKE 'natural!_%' ESCAPE '!')
ORDER BY TABLE_NAME,CONSTRAINT_NAME;
