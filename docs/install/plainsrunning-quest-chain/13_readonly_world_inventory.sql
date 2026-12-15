-- The Rite of the Eternal Plains | CosmicCuddle
-- READ ONLY inventory report, NOT an installer or replay authorisation.
-- Run on a reviewed world schema. No database selection or writes.
-- Counts are necessary but not sufficient: incorrect values or keys can still match.
-- Expected counts refer to the frozen 09_combined_world_preview.sql.
SELECT DATABASE() AS selected_schema;
SELECT scope, expected_rows, actual_rows,
       CASE WHEN expected_rows=actual_rows THEN 'COUNT MATCH' ELSE 'REVIEW' END AS count_status
FROM (
 SELECT 'items' AS scope, 4 AS expected_rows, (SELECT COUNT(*) FROM item_template WHERE entry BETWEEN 91000 AND 91099) AS actual_rows
 UNION ALL SELECT 'loot', 10, (SELECT COUNT(*) FROM creature_loot_template WHERE Item BETWEEN 91000 AND 91003)
 UNION ALL SELECT 'creature templates', 7, (SELECT COUNT(*) FROM creature_template WHERE entry BETWEEN 91000 AND 91099)
 UNION ALL SELECT 'creature models', 7, (SELECT COUNT(*) FROM creature_template_model WHERE CreatureID BETWEEN 91000 AND 91099)
 UNION ALL SELECT 'equipment', 1, (SELECT COUNT(*) FROM creature_equip_template WHERE CreatureID BETWEEN 91000 AND 91099)
 UNION ALL SELECT 'NPC texts', 22, (SELECT COUNT(*) FROM npc_text WHERE ID BETWEEN 91000 AND 91099)
 UNION ALL SELECT 'gossip menus', 22, (SELECT COUNT(*) FROM gossip_menu WHERE MenuID BETWEEN 31000 AND 31099 OR TextID BETWEEN 91000 AND 91099)
 UNION ALL SELECT 'quests', 9, (SELECT COUNT(*) FROM quest_template WHERE ID BETWEEN 91000 AND 91099)
 UNION ALL SELECT 'quest addons', 9, (SELECT COUNT(*) FROM quest_template_addon WHERE ID BETWEEN 91000 AND 91099)
 UNION ALL SELECT 'quest reward texts', 9, (SELECT COUNT(*) FROM quest_offer_reward WHERE ID BETWEEN 91000 AND 91099)
 UNION ALL SELECT 'quest conditions', 13, (SELECT COUNT(*) FROM conditions WHERE SourceTypeOrReferenceId=19 AND SourceEntry BETWEEN 91000 AND 91008)
 UNION ALL SELECT 'quest starters', 11, (SELECT COUNT(*) FROM creature_queststarter WHERE quest BETWEEN 91000 AND 91008)
 UNION ALL SELECT 'quest enders', 11, (SELECT COUNT(*) FROM creature_questender WHERE quest BETWEEN 91000 AND 91008)
 UNION ALL SELECT 'reserved gossip options', 17, (SELECT COUNT(*) FROM gossip_menu_option WHERE MenuID BETWEEN 31000 AND 31099)
 UNION ALL SELECT 'additive gossip options', 3, (SELECT COUNT(*) FROM gossip_menu_option WHERE MenuID IN (5851,1629,6228) AND OptionID=90)
 UNION ALL SELECT 'reserved gossip conditions', 39, (SELECT COUNT(*) FROM conditions WHERE SourceTypeOrReferenceId=15 AND SourceGroup BETWEEN 31000 AND 31099)
 UNION ALL SELECT 'additive gossip conditions', 7, (SELECT COUNT(*) FROM conditions WHERE SourceTypeOrReferenceId=15 AND SourceGroup IN (5851,1629,6228) AND SourceEntry=90)
) AS plr_inventory;
-- Three existing-row changes. Inspect exact values, do not infer other columns unchanged.
SELECT entry,name,npcflag,gossip_menu_id,
 CASE WHEN npcflag=3 AND ((entry=11823 AND gossip_menu_id=31020) OR (entry=10428 AND gossip_menu_id=31030))
 THEN 'SELECTED VALUES MATCH' ELSE 'REVIEW' END AS selected_status
 FROM creature_template WHERE entry IN (11823,10428) ORDER BY entry;
SELECT TrainerId,SpellId,MoneyCost,ReqSkillLine,ReqSkillRank,ReqAbility1,ReqAbility2,ReqAbility3,ReqLevel,VerifiedBuild,
 CASE WHEN MoneyCost=150000 AND ReqSkillLine=0 AND ReqSkillRank=0 AND ReqAbility1=90067
 AND ReqAbility2=0 AND ReqAbility3=0 AND ReqLevel=40 AND VerifiedBuild=0
 THEN 'SELECTED VALUES MATCH' ELSE 'REVIEW' END AS selected_status
 FROM trainer_spell WHERE TrainerId=37 AND SpellId=90068;
-- Missing rows in these last two result sets must also be investigated.
-- No automated success verdict; full row identity/value verification and baseline checks remain required.
