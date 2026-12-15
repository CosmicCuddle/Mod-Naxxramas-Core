-- The Rite of the Eternal Plains | CosmicCuddle
-- SELECT-only clean-baseline screening. Select the intended world schema in your SQL client first.
-- Based on synthetic-tested candidate blob 7614a71ded0e4d215eb4516a9a51d25b5aa3bea3.
-- Never installs, modifies or removes any records. No temporary tables.
-- Expected clean pre-install result: all baseline flags 1, reserved counts 0, trainer price 1000000.
-- Diagnostic only: not proof of full runtime, schema/defaults, metadata visibility or production readiness.
SELECT DATABASE() AS world_schema, VERSION() AS database_version, @@sql_mode AS sql_mode;
SELECT ((SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME IN ('item_template','creature_loot_template','creature_template','creature_template_model','creature_equip_template','npc_text','gossip_menu','quest_template','quest_template_addon','quest_offer_reward','quest_request_items','creature_queststarter','creature_questender','conditions','gossip_menu_option','trainer_spell','creature_default_trainer','spell_ranks','playercreateinfo_spell_custom') AND ENGINE='InnoDB')=19 AND NOT EXISTS (SELECT 1 FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE() AND EVENT_OBJECT_TABLE IN ('item_template','creature_loot_template','creature_template','creature_template_model','creature_equip_template','npc_text','gossip_menu','quest_template','quest_template_addon','quest_offer_reward','creature_queststarter','creature_questender','conditions','gossip_menu_option','trainer_spell'))) AS engine_and_visible_trigger_check,
 (SELECT COUNT(DISTINCT TABLE_NAME) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE()
  AND TABLE_NAME IN ('item_template','creature_loot_template','creature_template','creature_template_model','creature_equip_template','npc_text','gossip_menu','quest_template','quest_template_addon','quest_offer_reward','conditions','creature_queststarter','creature_questender','gossip_menu_option') AND INDEX_NAME='PRIMARY')=14) AS owned_primary_keys_check,
 ((SELECT COUNT(*) FROM creature_template WHERE name='Cairne Bloodhoof')=1
 AND (SELECT COUNT(*) FROM creature_template WHERE entry=3057 AND name='Cairne Bloodhoof')=1
 AND (SELECT COUNT(*) FROM creature_template WHERE entry=2984 AND name='Seer Wiserunner' AND faction>0)=1) AS npc_identity_check;
SELECT (
 (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE()
  AND TABLE_NAME IN ('item_template','creature_loot_template','creature_template','creature_template_model','creature_equip_template','npc_text','gossip_menu','quest_template','quest_template_addon','quest_offer_reward','quest_request_items','creature_queststarter','creature_questender','conditions','gossip_menu_option','trainer_spell','creature_default_trainer','spell_ranks','playercreateinfo_spell_custom') AND ENGINE='InnoDB')=19
 AND (SELECT COUNT(*) FROM item_template WHERE (entry=13464 AND displayid=24690) OR (entry=45197 AND displayid=58200) OR (entry=4092 AND displayid=4433) OR (entry=3168 AND displayid=6629))=4
 AND (SELECT COUNT(*) FROM item_template WHERE entry IN (8831,4589))=2
 AND (SELECT COUNT(*) FROM item_template WHERE entry=2495 AND displayid=7310)=1
 AND (SELECT COUNT(*) FROM creature_template_model WHERE CreatureID=2984 AND CreatureDisplayID=3815)=1
 AND (SELECT COUNT(*) FROM creature_template WHERE
 (entry=7726 AND name='Grimtotem Naturalist' AND lootid=7726) OR (entry=5254 AND name='Woodpaw Mystic' AND lootid=5254)
 OR (entry=780 AND name='Skullsplitter Mystic' AND lootid=780) OR (entry=670 AND name='Skullsplitter Witch Doctor' AND lootid=670)
 OR (entry=5419 AND name='Glasshide Basilisk' AND lootid=5419) OR (entry=5420 AND name='Glasshide Gazer' AND lootid=5420)
 OR (entry=5421 AND name='Glasshide Petrifier' AND lootid=5421))=7
 AND (SELECT COUNT(*) FROM creature_template WHERE lootid IN (7726,5254,780,670,5419,5420,5421))=7
 AND (SELECT COUNT(DISTINCT Entry) FROM creature_loot_template WHERE Entry IN (7726,5254,780,670,5419,5420,5421))=7
 AND NOT EXISTS (SELECT 1 FROM creature_loot_template WHERE Entry IN (5419,5420,5421) AND GroupId=1 AND Item NOT IN (91002,91003))
 AND (SELECT COUNT(*) FROM creature_template WHERE (entry=5286 AND name='Longtooth Runner') OR (entry=4658 AND name='Maraudine Stormer') OR (entry=4659 AND name='Maraudine Marauder'))=3
 AND (SELECT COUNT(*) FROM creature_template WHERE
 (entry=3057 AND name='Cairne Bloodhoof' AND gossip_menu_id=5851 AND npcflag=3 AND ScriptName='npc_cairne_bloodhoof')
 OR (entry=5769 AND name='Arch Druid Hamuul Runetotem' AND gossip_menu_id=1629 AND npcflag=3 AND ScriptName='' AND AIName='')
 OR (entry=7875 AND name='Hadoken Swiftstrider' AND gossip_menu_id=6228 AND npcflag=3 AND ScriptName='' AND AIName='')
 OR (entry=3690 AND name='Kar Stormsinger' AND (npcflag&2)=2))=4
 AND (SELECT COUNT(*) FROM creature_template WHERE gossip_menu_id IN (5851,1629,6228))=3
 AND NOT EXISTS (SELECT 1 FROM creature_template WHERE gossip_menu_id BETWEEN 31000 AND 31099 AND NOT ((entry=91000 AND gossip_menu_id=31000) OR (entry=11823 AND gossip_menu_id=31020) OR (entry=10428 AND gossip_menu_id=31030)))
 AND (SELECT COUNT(*) FROM gossip_menu WHERE MenuID IN (5851,1629,6228))=3
 AND NOT EXISTS (SELECT 1 FROM gossip_menu_option WHERE MenuID IN (1629,6228) AND OptionID<>90)
 AND (SELECT COUNT(*) FROM gossip_menu_option WHERE MenuID=5851 AND OptionID=0 AND ActionMenuID=5852)=1
 AND NOT EXISTS (SELECT 1 FROM conditions WHERE SourceTypeOrReferenceId=14 AND SourceGroup BETWEEN 31000 AND 31099)
 AND NOT EXISTS (SELECT 1 FROM quest_request_items WHERE ID BETWEEN 91000 AND 91099)
 AND (SELECT COUNT(*) FROM trainer_spell WHERE SpellId IN (90067,90068,90069))=1
 AND (SELECT COUNT(*) FROM creature_default_trainer WHERE TrainerId=37)=5
 AND (SELECT COUNT(*) FROM creature_default_trainer WHERE TrainerId=37 AND CreatureId IN (3690,4732,4752,4773,7953))=5
 AND (SELECT COUNT(*) FROM creature_default_trainer WHERE CreatureId=3690)=1
 AND (SELECT COUNT(*) FROM spell_ranks WHERE first_spell_id IN (90067,90068,90069) OR spell_id IN (90067,90068,90069))=2
 AND (SELECT COUNT(*) FROM spell_ranks WHERE first_spell_id=90067 AND ((spell_id=90067 AND `rank`=1) OR (spell_id=90068 AND `rank`=2)))=2
 AND (SELECT COUNT(*) FROM playercreateinfo_spell_custom WHERE Spell IN (90067,90068,90069))=1
 AND (SELECT COUNT(*) FROM playercreateinfo_spell_custom WHERE Spell=90067 AND racemask=32 AND classmask=0)=1) AS external_dependencies_match,
 ((SELECT COUNT(*) FROM creature_template WHERE entry IN (11823,10428) AND ((entry=11823 AND name='Vark Battlescar') OR (entry=10428 AND name='Motega Firemane')) AND npcflag=2 AND gossip_menu_id=0 AND ScriptName='' AND AIName='')=2) AS original_npc_fields_match,
 (SELECT MoneyCost FROM trainer_spell WHERE TrainerId=37 AND SpellId=90068 AND ReqSkillLine=0 AND ReqSkillRank=0 AND ReqAbility1=90067 AND ReqAbility2=0 AND ReqAbility3=0 AND ReqLevel=40 AND VerifiedBuild=0) AS original_trainer_price;
SELECT (NOT EXISTS (SELECT 1 FROM item_template WHERE entry BETWEEN 91000 AND 91099)
 AND NOT EXISTS (SELECT 1 FROM creature_loot_template WHERE Item BETWEEN 91000 AND 91003)
 AND NOT EXISTS (SELECT 1 FROM creature_template WHERE entry BETWEEN 91000 AND 91099)
 AND NOT EXISTS (SELECT 1 FROM creature_template_model WHERE CreatureID BETWEEN 91000 AND 91099)
 AND NOT EXISTS (SELECT 1 FROM creature_equip_template WHERE CreatureID BETWEEN 91000 AND 91099)
 AND NOT EXISTS (SELECT 1 FROM npc_text WHERE ID BETWEEN 91000 AND 91099)
 AND NOT EXISTS (SELECT 1 FROM gossip_menu WHERE (MenuID BETWEEN 31000 AND 31099 OR TextID BETWEEN 91000 AND 91099))
 AND NOT EXISTS (SELECT 1 FROM quest_template WHERE ID BETWEEN 91000 AND 91099)
 AND NOT EXISTS (SELECT 1 FROM quest_template_addon WHERE ID BETWEEN 91000 AND 91099)
 AND NOT EXISTS (SELECT 1 FROM quest_offer_reward WHERE ID BETWEEN 91000 AND 91099)
 AND NOT EXISTS (SELECT 1 FROM conditions WHERE ((SourceTypeOrReferenceId=19 AND SourceEntry BETWEEN 91000 AND 91099) OR (SourceTypeOrReferenceId=15 AND (SourceGroup BETWEEN 31000 AND 31099 OR (SourceGroup IN (5851,1629,6228) AND SourceEntry=90)))))
 AND NOT EXISTS (SELECT 1 FROM creature_queststarter WHERE quest BETWEEN 91000 AND 91099)
 AND NOT EXISTS (SELECT 1 FROM creature_questender WHERE quest BETWEEN 91000 AND 91099)
 AND NOT EXISTS (SELECT 1 FROM gossip_menu_option WHERE (MenuID BETWEEN 31000 AND 31099 OR (MenuID IN (5851,1629,6228) AND OptionID=90)))) AS owned_scopes_empty;
SELECT 'item_template' AS checked_table,COUNT(*) AS existing_reserved_rows FROM item_template WHERE entry BETWEEN 91000 AND 91099
UNION ALL SELECT 'creature_loot_template' AS checked_table,COUNT(*) AS existing_reserved_rows FROM creature_loot_template WHERE Item BETWEEN 91000 AND 91003
UNION ALL SELECT 'creature_template' AS checked_table,COUNT(*) AS existing_reserved_rows FROM creature_template WHERE entry BETWEEN 91000 AND 91099
UNION ALL SELECT 'creature_template_model' AS checked_table,COUNT(*) AS existing_reserved_rows FROM creature_template_model WHERE CreatureID BETWEEN 91000 AND 91099
UNION ALL SELECT 'creature_equip_template' AS checked_table,COUNT(*) AS existing_reserved_rows FROM creature_equip_template WHERE CreatureID BETWEEN 91000 AND 91099
UNION ALL SELECT 'npc_text' AS checked_table,COUNT(*) AS existing_reserved_rows FROM npc_text WHERE ID BETWEEN 91000 AND 91099
UNION ALL SELECT 'gossip_menu' AS checked_table,COUNT(*) AS existing_reserved_rows FROM gossip_menu WHERE (MenuID BETWEEN 31000 AND 31099 OR TextID BETWEEN 91000 AND 91099)
UNION ALL SELECT 'quest_template' AS checked_table,COUNT(*) AS existing_reserved_rows FROM quest_template WHERE ID BETWEEN 91000 AND 91099
UNION ALL SELECT 'quest_template_addon' AS checked_table,COUNT(*) AS existing_reserved_rows FROM quest_template_addon WHERE ID BETWEEN 91000 AND 91099
UNION ALL SELECT 'quest_offer_reward' AS checked_table,COUNT(*) AS existing_reserved_rows FROM quest_offer_reward WHERE ID BETWEEN 91000 AND 91099
UNION ALL SELECT 'conditions' AS checked_table,COUNT(*) AS existing_reserved_rows FROM conditions WHERE ((SourceTypeOrReferenceId=19 AND SourceEntry BETWEEN 91000 AND 91099) OR (SourceTypeOrReferenceId=15 AND (SourceGroup BETWEEN 31000 AND 31099 OR (SourceGroup IN (5851,1629,6228) AND SourceEntry=90))))
UNION ALL SELECT 'creature_queststarter' AS checked_table,COUNT(*) AS existing_reserved_rows FROM creature_queststarter WHERE quest BETWEEN 91000 AND 91099
UNION ALL SELECT 'creature_questender' AS checked_table,COUNT(*) AS existing_reserved_rows FROM creature_questender WHERE quest BETWEEN 91000 AND 91099
UNION ALL SELECT 'gossip_menu_option' AS checked_table,COUNT(*) AS existing_reserved_rows FROM gossip_menu_option WHERE (MenuID BETWEEN 31000 AND 31099 OR (MenuID IN (5851,1629,6228) AND OptionID=90));
SELECT entry,name,npcflag,gossip_menu_id,AIName,ScriptName FROM creature_template
WHERE entry IN (2984,3057,5769,7875,11823,10428,3690) ORDER BY entry;
SELECT TrainerId,SpellId,MoneyCost,ReqSkillLine,ReqSkillRank,ReqAbility1,ReqAbility2,ReqAbility3,ReqLevel,VerifiedBuild
FROM trainer_spell WHERE SpellId IN (90067,90068,90069);
-- If any flag is zero/NULL or any reserved scope nonempty, stop and review. Do not repair live.
