-- CosmicCuddle: approved Chronomancer Vezrath display-name correction.
-- Existing template only. Never recreate template, model or creature spawns.
-- Apply only after stopped-server backup and verified preflight; non-force session.
CREATE TEMPORARY TABLE vezrath_name_guard (id INT PRIMARY KEY) ENGINE=InnoDB;
INSERT INTO vezrath_name_guard VALUES (1);
SET SESSION completion_type=0;
START TRANSACTION;
SET @vezrath_ok := (BINARY DATABASE()=BINARY 'acore_world'
 AND EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='creature_template' AND ENGINE='InnoDB')
 AND NOT EXISTS (SELECT 1 FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE() AND EVENT_OBJECT_TABLE='creature_template')
 AND (SELECT COUNT(*) FROM creature_template WHERE entry=390011 AND BINARY ScriptName=BINARY 'character_services'
      AND BINARY name IN ('Chronomancer Amberwind','Chronomancer Vezath','Chronomancer Vezrath'))=1);
INSERT INTO vezrath_name_guard SELECT 1 FROM DUAL WHERE COALESCE(@vezrath_ok,0)<>1;
UPDATE creature_template SET name='Chronomancer Vezrath'
WHERE @vezrath_ok=1 AND entry=390011 AND BINARY ScriptName=BINARY 'character_services'
 AND BINARY name IN ('Chronomancer Amberwind','Chronomancer Vezath');
SET @vezrath_changed := ROW_COUNT();
SET @vezrath_success := IF(@vezrath_ok=1 AND @vezrath_changed IN (0,1)
 AND EXISTS (SELECT 1 FROM creature_template WHERE entry=390011 AND BINARY ScriptName=BINARY 'character_services'
 AND BINARY name=BINARY 'Chronomancer Vezrath'),1,0);
SET @vezrath_finish := IF(@vezrath_success=1,'COMMIT','ROLLBACK');
PREPARE vezrath_finish FROM @vezrath_finish;
EXECUTE vezrath_finish;
DEALLOCATE PREPARE vezrath_finish;
INSERT INTO vezrath_name_guard SELECT 1 FROM DUAL WHERE @vezrath_success<>1;
SELECT @vezrath_success AS rename_success,@vezrath_changed AS affected_rows;
DROP TEMPORARY TABLE vezrath_name_guard;
