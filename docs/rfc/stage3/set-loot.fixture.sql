-- Stage 3 review only: approved ordinary-creature set drop rows.
-- DO NOT INSTALL: needs matching ItemSet/Spell/Item data, validated source
-- preimages and an exact-rate native path. Global uncommon rate must not
-- silently reduce the approved 2%/3% chances. No existing loot row is changed.
START TRANSACTION;
INSERT INTO creature_loot_template
    (Entry, Item, Reference, Chance, QuestRequired, LootMode, GroupId, MinCount, MaxCount, Comment)
SELECT c.Entry, c.Item, 0, c.Chance, 0, 1, 0, 1, 1, CONCAT('RFC Stage 3: ', c.Comment)
FROM (
SELECT 11324 AS Entry, 102025 AS Item, 2 AS Chance, 'Searing Blade Hood' AS Comment
UNION ALL
SELECT 11322, 102026, 2, 'Searing Blade Leggings'
UNION ALL
SELECT 11324, 102027, 3, 'Searing Blade Slippers'
UNION ALL
SELECT 11322, 102028, 3, 'Searing Blade Bindings'
UNION ALL
SELECT 11324, 102029, 2, 'Searing Blade Gloves'
UNION ALL
SELECT 11323, 102030, 2, 'Ragefire Breastplate'
UNION ALL
SELECT 11318, 102031, 2, 'Ragefire Legguards'
UNION ALL
SELECT 11318, 102032, 3, 'Ragefire Sabatons'
UNION ALL
SELECT 11319, 102033, 3, 'Ragefire Bracers'
UNION ALL
SELECT 11323, 102034, 2, 'Ragefire Gauntlets'
) AS c
WHERE (SELECT COUNT(*) FROM creature_template
       WHERE entry IN (11318,11319,11322,11323,11324) AND lootid=entry) = 5
  AND (SELECT COUNT(*) FROM creature_template
       WHERE lootid IN (11318,11319,11322,11323,11324)) = 5
  AND (SELECT COUNT(*) FROM item_template
       WHERE Quality=2 AND bonding=2 AND stackable=1 AND
       ((entry BETWEEN 102025 AND 102029 AND itemset=910) OR
        (entry BETWEEN 102030 AND 102034 AND itemset=911))) = 10
  AND NOT EXISTS (SELECT 1 FROM creature_loot_template WHERE Item BETWEEN 102025 AND 102034)
  AND NOT EXISTS (SELECT 1 FROM reference_loot_template WHERE Item BETWEEN 102025 AND 102034);
SELECT ROW_COUNT() AS inserted_set_loot_fixture_rows;
ROLLBACK;
