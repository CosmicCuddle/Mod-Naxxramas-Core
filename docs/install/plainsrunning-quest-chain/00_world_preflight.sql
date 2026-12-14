-- The Rite of the Eternal Plains | CosmicCuddle
-- Read-only world schema discovery; select the intended world schema first.
SELECT DATABASE() AS selected_schema;
SELECT TABLE_NAME, ENGINE FROM information_schema.TABLES
WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME IN
('item_template','creature_template','creature_template_model','creature_equip_template',
 'creature','creature_loot_template','quest_template','quest_template_addon',
 'quest_request_items','quest_offer_reward','creature_queststarter','creature_questender',
 'gossip_menu','gossip_menu_option','npc_text','conditions','smart_scripts','trainer_spell');
SELECT 'quest_template' AS checked_table,COUNT(*) AS reserved_rows FROM quest_template WHERE ID BETWEEN 91000 AND 91099
UNION ALL SELECT 'quest_template_addon',COUNT(*) FROM quest_template_addon WHERE ID BETWEEN 91000 AND 91099
UNION ALL SELECT 'item_template',COUNT(*) FROM item_template WHERE entry BETWEEN 91000 AND 91099
UNION ALL SELECT 'creature_template',COUNT(*) FROM creature_template WHERE entry BETWEEN 91000 AND 91099
UNION ALL SELECT 'creature_template_model',COUNT(*) FROM creature_template_model WHERE CreatureID BETWEEN 91000 AND 91099
UNION ALL SELECT 'creature_equip_template',COUNT(*) FROM creature_equip_template WHERE CreatureID BETWEEN 91000 AND 91099
UNION ALL SELECT 'npc_text',COUNT(*) FROM npc_text WHERE ID BETWEEN 91000 AND 91099
UNION ALL SELECT 'gossip_menu',COUNT(*) FROM gossip_menu WHERE MenuID BETWEEN 31000 AND 31099;
SELECT entry,name,faction,npcflag,unit_flags,unit_flags2,gossip_menu_id,AIName,ScriptName
FROM creature_template WHERE entry IN (2984,3690,7875,11823,10428)
OR name IN ('Cairne Bloodhoof','Hamuul Runetotem');
SELECT CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability
FROM creature_template_model WHERE CreatureID=2984;
SELECT entry,name,displayid,`class`,subclass,Quality,bonding,stackable,Material,SellPrice
FROM item_template WHERE entry IN (13464,45197,4092,3168,2495,8831,4589);
SELECT entry,name,lootid,minlevel,maxlevel FROM creature_template
WHERE entry IN (7726,5254,780,670,5419,5420,5421,5300,5286,4658,4659)
OR lootid IN (7726,5254,780,670,5419,5420,5421) ORDER BY entry;
SELECT Entry,Item,Reference,Chance,QuestRequired,LootMode,GroupId,MinCount,MaxCount
FROM creature_loot_template WHERE Entry IN (7726,5254,780,670,5419,5420,5421)
OR Item BETWEEN 91000 AND 91003 ORDER BY Entry,GroupId,Item;
SELECT * FROM gossip_menu_option WHERE MenuID IN (
SELECT gossip_menu_id FROM creature_template WHERE entry IN (3690,7875,11823,10428)
OR name IN ('Cairne Bloodhoof','Hamuul Runetotem')) ORDER BY MenuID;
SELECT * FROM trainer_spell WHERE SpellId IN (90067,90068,90069);
-- No INSERT, UPDATE, DELETE or schema modifications.
