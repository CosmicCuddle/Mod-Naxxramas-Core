-- CosmicCuddle | The Path of Shu'halo | proposed migration 06
-- DEVELOPMENT ONLY. Dedicated non-force session against disposable acore_world.
-- No production execution. Keep migrations 00-05 byte-identical.
SET NAMES utf8mb4;
SET SESSION completion_type=0;
SET SESSION group_concat_max_len=65535;
CREATE TEMPORARY TABLE plr06_guard (id INT PRIMARY KEY) ENGINE=InnoDB;
INSERT INTO plr06_guard VALUES (1);
START TRANSACTION;
-- Recognize only the two known creature entry layouts; unknown/mixed layouts refuse.
SELECT CASE
 WHEN SUM(COLUMN_NAME='id')=1 AND SUM(COLUMN_NAME IN ('id1','id2','id3'))=0 THEN 'single'
 WHEN SUM(COLUMN_NAME='id')=0 AND SUM(COLUMN_NAME IN ('id1','id2','id3'))=3 THEN 'triple'
 ELSE 'unsupported' END INTO @plr06_spawn_layout
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='creature';
SET @plr06_spawn_count := NULL;
SET @plr06_spawn_sql := CASE @plr06_spawn_layout
 WHEN 'single' THEN 'SELECT COUNT(*) INTO @plr06_spawn_count FROM creature WHERE id IN (91007,91008,91009)'
 WHEN 'triple' THEN 'SELECT COUNT(*) INTO @plr06_spawn_count FROM creature WHERE id1 IN (91007,91008,91009) OR id2 IN (91007,91008,91009) OR id3 IN (91007,91008,91009)'
 ELSE 'SELECT NULL INTO @plr06_spawn_count' END;
PREPARE plr06_spawn FROM @plr06_spawn_sql;
EXECUTE plr06_spawn;
DEALLOCATE PREPARE plr06_spawn;
SET @plr06_environment := (
 BINARY DATABASE()=BINARY 'acore_world'
 AND (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE()
 AND TABLE_NAME IN ('creature_template','creature_template_model','quest_template') AND ENGINE='InnoDB')=3
 AND NOT EXISTS (SELECT 1 FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE()
 AND EVENT_OBJECT_TABLE IN ('creature_template','creature_template_model','quest_template'))
 AND (SELECT COUNT(*) FROM creature_template WHERE entry=91000 AND BINARY name=BINARY 'Elder Stonehoof' AND faction>0)=1
 AND (SELECT COUNT(*) FROM quest_template WHERE ID=91002 AND AllowableRaces=32 AND QuestSortID=-1011
 AND RequiredNpcOrGo1=91001 AND RequiredNpcOrGoCount1=1
 AND (BINARY LogTitle=BINARY 'Voices Within the Smoke' OR BINARY LogTitle=BINARY 'Shu''halo of Old'))=1
 AND NOT EXISTS (SELECT 1 FROM quest_template_locale WHERE ID=91002 AND COALESCE(Title,'')<>'')
 AND NOT EXISTS (SELECT 1 FROM creature_equip_template WHERE CreatureID IN (91007,91008,91009))
 AND @plr06_spawn_layout IN ('single','triple') AND COALESCE(@plr06_spawn_count,-1)=0
 AND NOT EXISTS (SELECT 1 FROM creature_queststarter WHERE id IN (91007,91008,91009))
 AND NOT EXISTS (SELECT 1 FROM creature_questender WHERE id IN (91007,91008,91009))
 AND NOT EXISTS (SELECT 1 FROM creature_template_addon WHERE entry IN (91007,91008,91009))
 AND NOT EXISTS (SELECT 1 FROM creature_template_movement WHERE CreatureId IN (91007,91008,91009))
 AND NOT EXISTS (SELECT 1 FROM creature_template_locale WHERE entry IN (91007,91008,91009))
 AND NOT EXISTS (SELECT 1 FROM creature_text WHERE CreatureID IN (91007,91008,91009))
 AND NOT EXISTS (SELECT 1 FROM creature_text_locale WHERE CreatureID IN (91007,91008,91009))
 AND NOT EXISTS (SELECT 1 FROM smart_scripts WHERE source_type=0 AND entryorguid IN (91007,91008,91009))
 AND NOT EXISTS (SELECT 1 FROM creature_onkill_reputation WHERE creature_id IN (91007,91008,91009))
 AND NOT EXISTS (SELECT 1 FROM creature_loot_template WHERE Entry IN (91007,91008,91009))
 AND NOT EXISTS (SELECT 1 FROM creature_default_trainer WHERE CreatureId IN (91007,91008,91009))
 AND NOT EXISTS (SELECT 1 FROM creature_template WHERE difficulty_entry_1 IN (91007,91008,91009) OR difficulty_entry_2 IN (91007,91008,91009) OR difficulty_entry_3 IN (91007,91008,91009) OR KillCredit1 IN (91007,91008,91009) OR KillCredit2 IN (91007,91008,91009))
 AND NOT EXISTS (SELECT 1 FROM conditions WHERE (SourceTypeOrReferenceId IN (1,16,29) AND (SourceEntry IN (91007,91008,91009) OR SourceGroup IN (91007,91008,91009))) OR (ConditionTypeOrReference=29 AND ConditionValue1 IN (91007,91008,91009)) OR (ConditionTypeOrReference=31 AND ConditionValue2 IN (91007,91008,91009)))
 AND (SELECT COUNT(DISTINCT CreatureDisplayID) FROM creature_template_model WHERE CreatureDisplayID IN (2083,14496,4513) AND CreatureID NOT IN (91007,91008,91009))=3
 AND (SELECT COUNT(*) FROM creature_model_info WHERE DisplayID IN (2083,14496,4513))=3
);
CREATE TEMPORARY TABLE plr06_exp_template LIKE creature_template;
CREATE TEMPORARY TABLE plr06_exp_model LIKE creature_template_model;
INSERT INTO plr06_exp_template
(entry,name,subname,minlevel,maxlevel,faction,npcflag,`rank`,unit_class,unit_flags,type,MovementType,BaseAttackTime,RangeAttackTime,ExperienceModifier)
SELECT v.entry,v.name,'Ancestral Spirit',60,60,e.faction,0,0,1,770,7,0,2000,2000,0
FROM creature_template e CROSS JOIN (
 SELECT 91007 AS entry,'Tahok Thunderhorn' AS name
 UNION ALL SELECT 91008,'Kahan Plainswalker'
 UNION ALL SELECT 91009,'Mahala Earthsong'
) v WHERE e.entry=91000 AND @plr06_environment=1;
INSERT INTO plr06_exp_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability)
VALUES (91007,0,2083,1,1),(91008,0,14496,1,1),(91009,0,4513,1,1);
-- Compare every column, including schema defaults, not just names/counts.
SELECT GROUP_CONCAT(CONCAT('BINARY a.`',COLUMN_NAME,'` <=> BINARY e.`',COLUMN_NAME,'`') ORDER BY ORDINAL_POSITION SEPARATOR ' AND ')
 INTO @plr06_cmp_template FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='creature_template';
SELECT GROUP_CONCAT(CONCAT('BINARY a.`',COLUMN_NAME,'` <=> BINARY e.`',COLUMN_NAME,'`') ORDER BY ORDINAL_POSITION SEPARATOR ' AND ')
 INTO @plr06_cmp_model FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='creature_template_model';
SET @plr06_qt := CONCAT('SELECT COUNT(*) INTO @plr06_match_t FROM plr06_exp_template e JOIN creature_template a ON a.entry=e.entry WHERE ',@plr06_cmp_template);
SET @plr06_qm := CONCAT('SELECT COUNT(*) INTO @plr06_match_m FROM plr06_exp_model e JOIN creature_template_model a ON a.CreatureID=e.CreatureID AND a.Idx=e.Idx WHERE ',@plr06_cmp_model);
PREPARE plr06_t FROM @plr06_qt;
PREPARE plr06_m FROM @plr06_qm;
EXECUTE plr06_t;
EXECUTE plr06_m;
SET @plr06_count_t := (SELECT COUNT(*) FROM creature_template WHERE entry IN (91007,91008,91009));
SET @plr06_count_m := (SELECT COUNT(*) FROM creature_template_model WHERE CreatureID IN (91007,91008,91009));
SET @plr06_old := (SELECT COUNT(*) FROM quest_template WHERE ID=91002 AND BINARY LogTitle=BINARY 'Voices Within the Smoke');
SET @plr06_mode := CASE
 WHEN COALESCE(@plr06_environment,0)<>1 THEN 'REFUSE'
 WHEN @plr06_count_t=0 AND @plr06_count_m=0 AND @plr06_old=1 THEN 'INSTALL'
 WHEN @plr06_count_t=3 AND @plr06_count_m=3 AND @plr06_match_t=3 AND @plr06_match_m=3 AND @plr06_old=0 THEN 'REPLAY'
 ELSE 'REFUSE' END;
SELECT @plr06_mode AS migration_mode;
INSERT INTO plr06_guard SELECT 1 FROM DUAL WHERE @plr06_mode='REFUSE';
INSERT INTO creature_template SELECT * FROM plr06_exp_template WHERE @plr06_mode='INSTALL';
SET @plr06_written_t := ROW_COUNT();
INSERT INTO creature_template_model SELECT * FROM plr06_exp_model WHERE @plr06_mode='INSTALL';
SET @plr06_written_m := ROW_COUNT();
UPDATE quest_template SET LogTitle='Shu''halo of Old'
 WHERE ID=91002 AND BINARY LogTitle=BINARY 'Voices Within the Smoke' AND @plr06_mode='INSTALL';
SET @plr06_written_q := ROW_COUNT();
EXECUTE plr06_t;
EXECUTE plr06_m;
DEALLOCATE PREPARE plr06_t;
DEALLOCATE PREPARE plr06_m;
SET @plr06_success := (
 @plr06_mode IN ('INSTALL','REPLAY')
 AND @plr06_written_t=IF(@plr06_mode='INSTALL',3,0)
 AND @plr06_written_m=IF(@plr06_mode='INSTALL',3,0)
 AND @plr06_written_q=IF(@plr06_mode='INSTALL',1,0)
 AND @plr06_match_t=3 AND @plr06_match_m=3
 AND (SELECT COUNT(*) FROM creature_template_model WHERE CreatureID IN (91007,91008,91009))=3
 AND (SELECT COUNT(*) FROM quest_template WHERE ID=91002 AND BINARY LogTitle=BINARY 'Shu''halo of Old')=1
);
SELECT @plr06_mode AS migration_mode,@plr06_written_t+@plr06_written_m+@plr06_written_q AS affected, @plr06_success AS success;
SET @plr06_finish := IF(COALESCE(@plr06_success,0)=1,'COMMIT','ROLLBACK');
PREPARE plr06_finish FROM @plr06_finish;
EXECUTE plr06_finish;
DEALLOCATE PREPARE plr06_finish;
INSERT INTO plr06_guard SELECT 1 FROM DUAL WHERE COALESCE(@plr06_success,0)<>1;
DROP TEMPORARY TABLE plr06_guard,plr06_exp_template,plr06_exp_model;
