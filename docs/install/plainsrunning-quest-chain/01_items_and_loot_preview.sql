-- The Rite of the Eternal Plains | CosmicCuddle | planner v1.5
-- DEVELOPMENT PREVIEW ONLY. Disposable world database, no concurrent writers.
-- Not an automatic migration. Run in one session; stop on any error.
-- Cracked scales value 250 copper and ineligible loot behaviour remain provisional.
START TRANSACTION;

SET @plr_assets_ok := (
    NOT EXISTS (SELECT 1 FROM item_template WHERE entry BETWEEN 91000 AND 91099)
    AND NOT EXISTS (SELECT 1 FROM creature_loot_template WHERE Item BETWEEN 91000 AND 91003)
    AND (SELECT COUNT(*) FROM item_template WHERE
        (entry=13464 AND displayid=24690) OR (entry=45197 AND displayid=58200)
        OR (entry=4092 AND displayid=4433) OR (entry=3168 AND displayid=6629))=4
    AND (SELECT COUNT(*) FROM item_template WHERE entry IN (8831,4589))=2
    AND (SELECT COUNT(*) FROM creature_template WHERE
        (entry=7726 AND name='Grimtotem Naturalist' AND lootid=7726)
        OR (entry=5254 AND name='Woodpaw Mystic' AND lootid=5254)
        OR (entry=780 AND name='Skullsplitter Mystic' AND lootid=780)
        OR (entry=670 AND name='Skullsplitter Witch Doctor' AND lootid=670)
        OR (entry=5419 AND name='Glasshide Basilisk' AND lootid=5419)
        OR (entry=5420 AND name='Glasshide Gazer' AND lootid=5420)
        OR (entry=5421 AND name='Glasshide Petrifier' AND lootid=5421))=7
    AND (SELECT COUNT(*) FROM creature_template WHERE lootid IN (7726,5254,780,670,5419,5420,5421))=7
    AND (SELECT COUNT(DISTINCT Entry) FROM creature_loot_template
        WHERE Entry IN (7726,5254,780,670,5419,5420,5421))=7
    AND NOT EXISTS (SELECT 1 FROM creature_loot_template WHERE Entry IN (5419,5420,5421) AND GroupId=1)
);
SELECT DATABASE() AS selected_schema, @plr_assets_ok AS all_preconditions_passed;

INSERT INTO item_template
(entry,`class`,subclass,name,displayid,Quality,BuyPrice,SellPrice,InventoryType,AllowableClass,AllowableRace,
 ItemLevel,RequiredLevel,stackable,bonding)
SELECT v.entry,v.itemclass,0,v.name,v.displayid,v.quality,0,v.sellprice,0,-1,-1,1,0,20,v.bonding
FROM (
    SELECT 91000 AS entry,12 AS itemclass,'Spiritroot' AS name,24690 AS displayid,1 AS quality,0 AS sellprice,4 AS bonding
    UNION ALL SELECT 91001,12,'Seer''s Bark',58200,1,0,4
    UNION ALL SELECT 91002,12,'Glasshide Scales',4433,1,0,4
    UNION ALL SELECT 91003,15,'Cracked Glasshide Scales',6629,0,250,0
) v WHERE @plr_assets_ok=1;
SELECT ROW_COUNT() AS inserted_item_rows_expected_4;

INSERT INTO creature_loot_template (Entry,Item,Reference,Chance,QuestRequired,LootMode,GroupId,MinCount,MaxCount,Comment)
SELECT v.entry,v.item,0,v.chance,v.questrequired,1,v.groupid,1,v.maxcount,v.comment
FROM (
    SELECT 7726 AS entry,91000 AS item,15 AS chance,1 AS questrequired,0 AS groupid,1 AS maxcount,'PLR Q2 - Spiritroot' AS comment
    UNION ALL SELECT 5254,91000,15,1,0,1,'PLR Q2 - Spiritroot'
    UNION ALL SELECT 780,91001,28,1,0,1,'PLR Q2 - Seer''s Bark'
    UNION ALL SELECT 670,91001,28,1,0,1,'PLR Q2 - Seer''s Bark'
    UNION ALL SELECT 5419,91002,27,1,1,2,'PLR Q7 - Glasshide Scales'
    UNION ALL SELECT 5419,91003,73,0,1,2,'PLR - Cracked Glasshide Scales'
    UNION ALL SELECT 5420,91002,27,1,1,2,'PLR Q7 - Glasshide Scales'
    UNION ALL SELECT 5420,91003,73,0,1,2,'PLR - Cracked Glasshide Scales'
    UNION ALL SELECT 5421,91002,27,1,1,2,'PLR Q7 - Glasshide Scales'
    UNION ALL SELECT 5421,91003,73,0,1,2,'PLR - Cracked Glasshide Scales'
) v WHERE @plr_assets_ok=1;
SELECT ROW_COUNT() AS inserted_loot_rows_expected_10;
SELECT entry,name,displayid,Quality,SellPrice,stackable,bonding FROM item_template WHERE entry BETWEEN 91000 AND 91003 ORDER BY entry;
SELECT Entry,Item,Chance,QuestRequired,GroupId,MinCount,MaxCount FROM creature_loot_template
WHERE Item BETWEEN 91000 AND 91003 ORDER BY Entry,Item;
-- No persistent writes: do not replace with COMMIT.
ROLLBACK;
