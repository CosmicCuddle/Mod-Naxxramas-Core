-- The Rite of the Eternal Plains | CosmicCuddle | planner v1.5 pp. 19,22
-- DEVELOPMENT PREVIEW ONLY. Disposable world copy; all tables must be InnoDB.
-- Single session, no concurrent writers; stop on errors. No spawn or quest relations.
START TRANSACTION;
SET @plr_npc_ok := (
  NOT EXISTS (SELECT 1 FROM creature_template WHERE entry BETWEEN 91000 AND 91099)
  AND NOT EXISTS (SELECT 1 FROM creature_template_model WHERE CreatureID BETWEEN 91000 AND 91099)
  AND NOT EXISTS (SELECT 1 FROM creature_equip_template WHERE CreatureID BETWEEN 91000 AND 91099)
  AND NOT EXISTS (SELECT 1 FROM npc_text WHERE ID BETWEEN 91000 AND 91099)
  AND NOT EXISTS (SELECT 1 FROM gossip_menu WHERE MenuID BETWEEN 31000 AND 31099 OR TextID BETWEEN 91000 AND 91099)
  AND NOT EXISTS (SELECT 1 FROM gossip_menu_option WHERE MenuID BETWEEN 31000 AND 31099)
  AND (SELECT COUNT(*) FROM creature_template WHERE entry=2984 AND name='Seer Wiserunner' AND faction>0)=1
  AND (SELECT COUNT(*) FROM creature_template_model WHERE CreatureID=2984 AND CreatureDisplayID=3815)=1
  AND (SELECT COUNT(*) FROM item_template WHERE entry=2495 AND displayid=7310)=1
);
SELECT DATABASE() AS selected_schema,@plr_npc_ok AS all_preconditions_passed;
-- Provisional faction from local Seer Wiserunner, verify Horde reaction before release.
-- 770 = non-attackable + immune to PC/NPC; selectable. No script until ceremony implementation.
INSERT INTO creature_template
(entry,name,subname,gossip_menu_id,minlevel,maxlevel,faction,npcflag,rank,unit_class,unit_flags,type,
 MovementType,BaseAttackTime,RangeAttackTime,ExperienceModifier)
SELECT 91000,'Elder Stonehoof','Keeper of the Plains',31000,60,60,faction,3,0,1,770,7,0,2000,2000,0
FROM creature_template WHERE entry=2984 AND @plr_npc_ok=1;
SELECT ROW_COUNT() AS elder_expected_1;
-- Six credit-only templates, never spawned. Use a valid existing model for loader compatibility.
INSERT INTO creature_template
(entry,name,minlevel,maxlevel,faction,npcflag,unit_class,unit_flags,type,MovementType,ExperienceModifier)
SELECT v.entry,v.name,1,1,c.faction,0,1,33555202,7,0,0
FROM creature_template c CROSS JOIN (
 SELECT 91001 AS entry,'Witness ancestral ceremony' AS name
 UNION ALL SELECT 91002,'Hear Hadoken''s wisdom'
 UNION ALL SELECT 91003,'Hear Vark''s wisdom'
 UNION ALL SELECT 91004,'Hear Motega''s wisdom'
 UNION ALL SELECT 91005,'Hear Hamuul''s wisdom'
 UNION ALL SELECT 91006,'Hear Cairne''s wisdom'
) v WHERE c.entry=2984 AND @plr_npc_ok=1;
SELECT ROW_COUNT() AS credit_templates_expected_6;
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability)
SELECT entry,0,3815,1,1 FROM creature_template WHERE entry BETWEEN 91000 AND 91006 AND @plr_npc_ok=1;
SELECT ROW_COUNT() AS model_rows_expected_7;
INSERT INTO creature_equip_template (CreatureID,ID,ItemID1,ItemID2,ItemID3)
SELECT 91000,1,2495,0,0 FROM DUAL WHERE @plr_npc_ok=1;
INSERT INTO npc_text (ID,text0_0,text0_1,Probability0)
SELECT 91000,'May the Earth Mother guide your journeys, young one. Remember that wherever your travels take you, the wisdom of our ancestors is never far from you.',
'May the Earth Mother guide your journeys, young one. Remember that wherever your travels take you, the wisdom of our ancestors is never far from you.',1
FROM DUAL WHERE @plr_npc_ok=1;
INSERT INTO gossip_menu (MenuID,TextID) SELECT 31000,91000 FROM DUAL WHERE @plr_npc_ok=1;
SELECT entry,name,subname,faction,npcflag,unit_flags FROM creature_template WHERE entry BETWEEN 91000 AND 91006 ORDER BY entry;
SELECT * FROM creature_template_model WHERE CreatureID BETWEEN 91000 AND 91006 ORDER BY CreatureID;
SELECT * FROM creature_equip_template WHERE CreatureID=91000;
-- No coordinates, GUID, phase or actual spawn chosen. No persistent changes.
ROLLBACK;
