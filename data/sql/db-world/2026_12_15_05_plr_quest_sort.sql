-- CosmicCuddle | permanent forward migration; requires matching deployed DBC and native candidate.
-- Requires QuestSort.dbc ID 1011 Plainsrunning on server and matching client patch.
-- Requires migrations 00-03. No character data changes. Dedicated non-force batch.
SET NAMES utf8mb4;
SET SESSION completion_type=0;
CREATE TEMPORARY TABLE plr_sort_guard (id INT PRIMARY KEY) ENGINE=InnoDB;
INSERT INTO plr_sort_guard VALUES (1);
START TRANSACTION;
SET @sort_ok := (BINARY DATABASE()=BINARY 'acore_world'
 AND EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='quest_template' AND ENGINE='InnoDB')
 AND NOT EXISTS (SELECT 1 FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE() AND EVENT_OBJECT_TABLE='quest_template')
 AND (SELECT COUNT(*) FROM quest_template WHERE AllowableRaces=32 AND QuestSortID IN (0,-1011) AND ((ID=91000 AND BINARY LogTitle=BINARY 'A Rite of Passage') OR
       (ID=91001 AND BINARY LogTitle=BINARY 'Preparations for the Rite') OR
       (ID=91002 AND BINARY LogTitle=BINARY 'Voices Within the Smoke') OR
       (ID=91003 AND BINARY LogTitle=BINARY 'Beyond the Plains') OR
       (ID=91004 AND BINARY LogTitle=BINARY 'A Necessary Cull') OR
       (ID=91005 AND BINARY LogTitle=BINARY 'The Burden of Our Ancestors') OR
       (ID=91006 AND BINARY LogTitle=BINARY 'Blessings of Tradition') OR
       (ID=91007 AND BINARY LogTitle=BINARY 'The Path of the Earth Mother') OR
       (ID=91008 AND BINARY LogTitle=BINARY 'A Rite Fulfilled') OR
       (ID=91100 AND BINARY LogTitle=BINARY 'The Path of Our Ancestors')))=10
 AND NOT EXISTS (SELECT 1 FROM quest_template WHERE QuestSortID BETWEEN -1011 AND -1000 AND NOT (ID IN (91000,91001,91002,91003,91004,91005,91006,91007,91008,91100) AND QuestSortID=-1011)));
INSERT INTO plr_sort_guard SELECT 1 FROM DUAL WHERE COALESCE(@sort_ok,0)<>1;
SET @sort_expected := (SELECT COUNT(*) FROM quest_template WHERE ID IN (91000,91001,91002,91003,91004,91005,91006,91007,91008,91100) AND QuestSortID=0);
UPDATE quest_template SET QuestSortID=-1011 WHERE @sort_ok=1 AND ID IN (91000,91001,91002,91003,91004,91005,91006,91007,91008,91100) AND QuestSortID=0;
SET @sort_rows := ROW_COUNT();
SET @sort_success := IF(@sort_ok=1 AND @sort_rows=@sort_expected AND (SELECT COUNT(*) FROM quest_template WHERE ID IN (91000,91001,91002,91003,91004,91005,91006,91007,91008,91100) AND QuestSortID=-1011)=10,1,0);
SELECT @sort_success AS category_success, @sort_rows AS changed_quests;
SET @sort_finish := IF(@sort_success=1,'COMMIT','ROLLBACK');
PREPARE sort_finish FROM @sort_finish;
EXECUTE sort_finish;
DEALLOCATE PREPARE sort_finish;
INSERT INTO plr_sort_guard SELECT 1 FROM DUAL WHERE @sort_success<>1;
DROP TEMPORARY TABLE plr_sort_guard;
