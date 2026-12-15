-- CosmicCuddle | PLR ancestral ritual migration 06 preflight
-- READ ONLY: run against acore_world before approving installation.
-- Read-only SELECT and session variables/prepared SELECTs; no persistent data changes.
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
SELECT (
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
) AS environment_ok;
SELECT COUNT(*) AS existing_spirit_templates FROM creature_template WHERE entry IN (91007,91008,91009);
SELECT COUNT(*) AS existing_spirit_models FROM creature_template_model WHERE CreatureID IN (91007,91008,91009);
SELECT ID,LogTitle,QuestSortID,AllowableRaces,RequiredNpcOrGo1,RequiredNpcOrGoCount1 FROM quest_template WHERE ID=91002;
SELECT @plr06_spawn_layout AS creature_entry_layout,@plr06_spawn_count AS spirit_spawn_collisions;
SET @plr06_elder_sql := CASE @plr06_spawn_layout
 WHEN 'single' THEN 'SELECT COUNT(*) AS elder_spawns FROM creature WHERE id=91000'
 WHEN 'triple' THEN 'SELECT COUNT(*) AS elder_spawns FROM creature WHERE id1=91000 OR id2=91000 OR id3=91000'
 ELSE 'SELECT NULL AS elder_spawns' END;
PREPARE plr06_elder FROM @plr06_elder_sql;
EXECUTE plr06_elder;
DEALLOCATE PREPARE plr06_elder;
SELECT MoneyCost AS greater_plainsrunning_price FROM trainer_spell WHERE TrainerId=37 AND SpellId=90068;
SELECT COUNT(*) AS quests_in_category FROM quest_template WHERE ID IN (91000,91001,91002,91003,91004,91005,91006,91007,91008,91100) AND QuestSortID=-1011;
