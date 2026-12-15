-- CosmicCuddle: rename PLR quest 91003, review candidate only.
-- Dedicated non-force session, verified backup, no concurrent writers.
CREATE TEMPORARY TABLE plr_title_guard (id INT PRIMARY KEY) ENGINE=InnoDB;
INSERT INTO plr_title_guard VALUES (1);
SET SESSION completion_type=0;
START TRANSACTION;
SET @title_ok := (BINARY DATABASE()=BINARY 'acore_world'
 AND EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='quest_template' AND ENGINE='InnoDB')
 AND NOT EXISTS (SELECT 1 FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE() AND EVENT_OBJECT_TABLE='quest_template')
 AND (SELECT COUNT(*) FROM quest_template WHERE ID=91003 AND AllowableRaces=32 AND MinLevel=40 AND (BINARY LogTitle=BINARY 'Beyond the Sacred Plains' OR BINARY LogTitle=BINARY 'Beyond the Plains'))=1);
INSERT INTO plr_title_guard SELECT 1 FROM DUAL WHERE COALESCE(@title_ok,0)<>1;
UPDATE quest_template SET LogTitle='Beyond the Plains'
WHERE @title_ok=1 AND ID=91003 AND BINARY LogTitle=BINARY 'Beyond the Sacred Plains';
SET @title_changed := ROW_COUNT();
SET @title_success := IF(@title_ok=1 AND @title_changed IN (0,1) AND EXISTS (SELECT 1 FROM quest_template WHERE ID=91003 AND BINARY LogTitle=BINARY 'Beyond the Plains'),1,0);
SET @title_finish := IF(@title_success=1,'COMMIT','ROLLBACK');
PREPARE title_finish FROM @title_finish;
EXECUTE title_finish;
DEALLOCATE PREPARE title_finish;
INSERT INTO plr_title_guard SELECT 1 FROM DUAL WHERE @title_success<>1;
SELECT @title_success AS rename_success,@title_changed AS affected_rows;
DROP TEMPORARY TABLE plr_title_guard;
