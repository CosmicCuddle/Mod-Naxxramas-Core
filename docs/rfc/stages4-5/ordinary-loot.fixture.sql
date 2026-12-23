-- REVIEW ONLY. Existing Stage 3 loot remains untouched.
-- Exact rate integration and source-veto extension required before activation.
-- Names and IDs must match the current world database.
START TRANSACTION;
INSERT INTO creature_loot_template
(Entry,Item,Reference,Chance,QuestRequired,LootMode,GroupId,MinCount,MaxCount,Comment)
SELECT c.Entry,c.Item,0,2,0,1,0,1,1,CONCAT('RFC ordinary: ',c.Name)
FROM (
SELECT 11320 AS Entry,102035 AS Item,'Earthborer Hide Vest' AS Name
UNION ALL SELECT 11320,102036,'Earthborer Clawgrips'
UNION ALL SELECT 11321,102037,'Molten Iron Girdle'
UNION ALL SELECT 11319,102038,'Ragefire Mystic''s Tunic'
UNION ALL SELECT 11322,102039,'Searing Blade Sash'
) AS c
WHERE (SELECT COUNT(*) FROM creature_template WHERE lootid=entry AND
 ((entry=11320 AND name='Earthborer') OR (entry=11321 AND name='Molten Elemental')
 OR (entry=11319 AND name='Ragefire Shaman') OR (entry=11322 AND name='Searing Blade Cultist')))=4
 AND (SELECT COUNT(*) FROM creature_template WHERE lootid IN (11319,11320,11321,11322))=4
 AND (SELECT COUNT(*) FROM item_template WHERE entry BETWEEN 102035 AND 102039
 AND Quality=2 AND bonding=2 AND stackable=1 AND itemset=0)=5
 AND NOT EXISTS (SELECT 1 FROM creature_loot_template WHERE Item BETWEEN 102035 AND 102039)
 AND NOT EXISTS (SELECT 1 FROM reference_loot_template WHERE Item BETWEEN 102035 AND 102039);
SELECT ROW_COUNT() AS inserted_ordinary_fixture_rows;
ROLLBACK;
