-- CosmicCuddle: RFC Stage 3 combined world migration candidate.
-- REVIEW ONLY, outside automatic updater until source/DBC/runtime gates pass.
-- Requires stopped game services, fresh equivalent backup, matched Stage 2/3
-- binaries and DBCs. First installation only; no blanket overwrite/replay.
-- All 24 DML additions commit together, or the prior state remains unchanged.
SET NAMES utf8mb4;
SET SESSION sql_mode='STRICT_ALL_TABLES,NO_ENGINE_SUBSTITUTION';
SET SESSION completion_type=0;
DELIMITER //
CREATE PROCEDURE acore_world.rfc_stage3_module_install()
SQL SECURITY INVOKER
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    IF COALESCE(BINARY DATABASE(), '') <> BINARY 'acore_world'
       OR (SELECT COUNT(*) FROM information_schema.TABLES
           WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME IN
           ('item_template','creature_template','creature_loot_template','reference_loot_template','spell_proc','spell_script_names','spell_dbc','spell_bonus_data','conditions')
           AND ENGINE='InnoDB') <> 9
       OR EXISTS (SELECT 1 FROM information_schema.TRIGGERS
           WHERE TRIGGER_SCHEMA=DATABASE() AND EVENT_OBJECT_TABLE IN
           ('item_template','creature_loot_template','spell_proc','spell_script_names')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC Stage 3 schema or trigger guard refused';
    END IF;
    START TRANSACTION;
    IF (SELECT COUNT(*) FROM item_template WHERE entry BETWEEN 102000 AND 102024 AND bonding=1 AND stackable=1) <> 25
       OR NOT EXISTS (SELECT 1 FROM item_template WHERE entry=14148 AND Quality=3 AND ItemLevel=19)
       OR (SELECT COUNT(*) FROM spell_script_names WHERE spell_id IN (90100,90101,90104)
           AND ScriptName='spell_naxx_rfc_boss_area_proc') <> 3 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC Stage 2 dependency guard refused';
    END IF;
    IF EXISTS (SELECT 1 FROM spell_dbc WHERE ID IN (90114,90115,90116,90117,90118,90119,90120,90121,90122,90123,90124,90125))
       OR EXISTS (SELECT 1 FROM spell_bonus_data WHERE entry IN (90114,90115,90116,90117,90118,90119,90120,90121,90122,90123,90124,90125))
       OR EXISTS (SELECT 1 FROM spell_proc WHERE ABS(SpellId) IN (90114,90115,90116,90117,90118,90119,90120,90121,90122,90123,90124,90125) AND ABS(SpellId) NOT IN (90116,90119))
       OR EXISTS (SELECT 1 FROM spell_script_names WHERE ABS(spell_id) IN (90114,90115,90116,90117,90118,90119,90120,90121,90122,90123,90124,90125) AND ABS(spell_id) NOT IN (90116,90119))
       OR EXISTS (SELECT 1 FROM conditions WHERE
           (SourceTypeOrReferenceId IN (1,10) AND SourceEntry BETWEEN 102025 AND 102034)
           OR (SourceTypeOrReferenceId=24 AND ABS(SourceEntry) IN (90114,90115,90116,90117,90118,90119,90120,90121,90122,90123,90124,90125))) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC Stage 3 spell or condition override collision';
    END IF;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `FlagsExtra`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `RequiredSkill`, `RequiredSkillRank`, `requiredspell`, `requiredhonorrank`, `RequiredCityRank`, `RequiredReputationFaction`, `RequiredReputationRank`, `maxcount`, `stackable`, `ContainerSlots`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `stat_type3`, `stat_value3`, `stat_type4`, `stat_value4`, `stat_type5`, `stat_value5`, `stat_type6`, `stat_value6`, `stat_type7`, `stat_value7`, `stat_type8`, `stat_value8`, `stat_type9`, `stat_value9`, `stat_type10`, `stat_value10`, `ScalingStatDistribution`, `ScalingStatValue`, `dmg_min1`, `dmg_max1`, `dmg_type1`, `dmg_min2`, `dmg_max2`, `dmg_type2`, `armor`, `holy_res`, `fire_res`, `nature_res`, `frost_res`, `shadow_res`, `arcane_res`, `delay`, `ammo_type`, `RangedModRange`, `spellid_1`, `spelltrigger_1`, `spellcharges_1`, `spellppmRate_1`, `spellcooldown_1`, `spellcategory_1`, `spellcategorycooldown_1`, `spellid_2`, `spelltrigger_2`, `spellcharges_2`, `spellppmRate_2`, `spellcooldown_2`, `spellcategory_2`, `spellcategorycooldown_2`, `spellid_3`, `spelltrigger_3`, `spellcharges_3`, `spellppmRate_3`, `spellcooldown_3`, `spellcategory_3`, `spellcategorycooldown_3`, `spellid_4`, `spelltrigger_4`, `spellcharges_4`, `spellppmRate_4`, `spellcooldown_4`, `spellcategory_4`, `spellcategorycooldown_4`, `spellid_5`, `spelltrigger_5`, `spellcharges_5`, `spellppmRate_5`, `spellcooldown_5`, `spellcategory_5`, `spellcategorycooldown_5`, `bonding`, `description`, `PageText`, `LanguageID`, `PageMaterial`, `startquest`, `lockid`, `Material`, `sheath`, `RandomProperty`, `RandomSuffix`, `block`, `itemset`, `MaxDurability`, `area`, `Map`, `BagFamily`, `TotemCategory`, `socketColor_1`, `socketContent_1`, `socketColor_2`, `socketContent_2`, `socketColor_3`, `socketContent_3`, `socketBonus`, `GemProperties`, `RequiredDisenchantSkill`, `ArmorDamageModifier`, `duration`, `ItemLimitCategory`, `HolidayId`, `ScriptName`, `DisenchantID`, `FoodType`, `minMoneyLoot`, `maxMoneyLoot`, `flagsCustom`, `VerifiedBuild`)
SELECT candidate.* FROM (
SELECT 102025 AS `entry`, 4 AS `class`, 1 AS `subclass`, -1 AS `SoundOverrideSubclass`, 'Searing Blade Hood' AS `name`, 15283 AS `displayid`, 2 AS `Quality`, 0 AS `Flags`, 0 AS `FlagsExtra`, 1 AS `BuyCount`, 2400 AS `BuyPrice`, 480 AS `SellPrice`, 1 AS `InventoryType`, -1 AS `AllowableClass`, -1 AS `AllowableRace`, 21 AS `ItemLevel`, 16 AS `RequiredLevel`, 0 AS `RequiredSkill`, 0 AS `RequiredSkillRank`, 0 AS `requiredspell`, 0 AS `requiredhonorrank`, 0 AS `RequiredCityRank`, 0 AS `RequiredReputationFaction`, 0 AS `RequiredReputationRank`, 0 AS `maxcount`, 1 AS `stackable`, 0 AS `ContainerSlots`, 5 AS `stat_type1`, 4 AS `stat_value1`, 6 AS `stat_type2`, 3 AS `stat_value2`, 0 AS `stat_type3`, 0 AS `stat_value3`, 0 AS `stat_type4`, 0 AS `stat_value4`, 0 AS `stat_type5`, 0 AS `stat_value5`, 0 AS `stat_type6`, 0 AS `stat_value6`, 0 AS `stat_type7`, 0 AS `stat_value7`, 0 AS `stat_type8`, 0 AS `stat_value8`, 0 AS `stat_type9`, 0 AS `stat_value9`, 0 AS `stat_type10`, 0 AS `stat_value10`, 0 AS `ScalingStatDistribution`, 0 AS `ScalingStatValue`, 0 AS `dmg_min1`, 0 AS `dmg_max1`, 0 AS `dmg_type1`, 0 AS `dmg_min2`, 0 AS `dmg_max2`, 0 AS `dmg_type2`, 27 AS `armor`, 0 AS `holy_res`, 0 AS `fire_res`, 0 AS `nature_res`, 0 AS `frost_res`, 0 AS `shadow_res`, 0 AS `arcane_res`, 0 AS `delay`, 0 AS `ammo_type`, 0 AS `RangedModRange`, 0 AS `spellid_1`, 0 AS `spelltrigger_1`, 0 AS `spellcharges_1`, 0 AS `spellppmRate_1`, -1 AS `spellcooldown_1`, 0 AS `spellcategory_1`, -1 AS `spellcategorycooldown_1`, 0 AS `spellid_2`, 0 AS `spelltrigger_2`, 0 AS `spellcharges_2`, 0 AS `spellppmRate_2`, -1 AS `spellcooldown_2`, 0 AS `spellcategory_2`, -1 AS `spellcategorycooldown_2`, 0 AS `spellid_3`, 0 AS `spelltrigger_3`, 0 AS `spellcharges_3`, 0 AS `spellppmRate_3`, -1 AS `spellcooldown_3`, 0 AS `spellcategory_3`, -1 AS `spellcategorycooldown_3`, 0 AS `spellid_4`, 0 AS `spelltrigger_4`, 0 AS `spellcharges_4`, 0 AS `spellppmRate_4`, -1 AS `spellcooldown_4`, 0 AS `spellcategory_4`, -1 AS `spellcategorycooldown_4`, 0 AS `spellid_5`, 0 AS `spelltrigger_5`, 0 AS `spellcharges_5`, 0 AS `spellppmRate_5`, -1 AS `spellcooldown_5`, 0 AS `spellcategory_5`, -1 AS `spellcategorycooldown_5`, 2 AS `bonding`, '' AS `description`, 0 AS `PageText`, 0 AS `LanguageID`, 0 AS `PageMaterial`, 0 AS `startquest`, 0 AS `lockid`, 7 AS `Material`, 0 AS `sheath`, 0 AS `RandomProperty`, 0 AS `RandomSuffix`, 0 AS `block`, 910 AS `itemset`, 35 AS `MaxDurability`, 0 AS `area`, 0 AS `Map`, 0 AS `BagFamily`, 0 AS `TotemCategory`, 0 AS `socketColor_1`, 0 AS `socketContent_1`, 0 AS `socketColor_2`, 0 AS `socketContent_2`, 0 AS `socketColor_3`, 0 AS `socketContent_3`, 0 AS `socketBonus`, 0 AS `GemProperties`, 25 AS `RequiredDisenchantSkill`, 0 AS `ArmorDamageModifier`, 0 AS `duration`, 0 AS `ItemLimitCategory`, 0 AS `HolidayId`, '' AS `ScriptName`, 3 AS `DisenchantID`, 0 AS `FoodType`, 0 AS `minMoneyLoot`, 0 AS `maxMoneyLoot`, 0 AS `flagsCustom`, NULL AS `VerifiedBuild`
UNION ALL
SELECT 102026, 4, 1, -1, 'Searing Blade Leggings', 3179, 2, 0, 0, 1, 2787, 557, 7, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 5, 4, 7, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 31, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 2, '', 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 910, 45, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102027, 4, 1, -1, 'Searing Blade Slippers', 4615, 2, 0, 0, 1, 2083, 416, 8, -1, -1, 19, 14, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 5, 3, 6, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 2, '', 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 910, 30, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102028, 4, 1, -1, 'Searing Blade Bindings', 14566, 2, 0, 0, 1, 2169, 433, 9, -1, -1, 19, 14, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 5, 2, 6, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 15, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 2, '', 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 910, 20, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102029, 4, 1, -1, 'Searing Blade Gloves', 16966, 2, 0, 0, 1, 1823, 364, 10, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 5, 3, 6, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 2, '', 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 910, 20, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102030, 4, 3, -1, 'Ragefire Breastplate', 25769, 2, 0, 0, 1, 5009, 1001, 5, -1, -1, 21, 16, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 4, 4, 7, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 185, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 2, '', 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 911, 85, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 3, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102031, 4, 3, -1, 'Ragefire Legguards', 685, 2, 0, 0, 1, 4054, 810, 7, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 4, 4, 7, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 155, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 2, '', 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 911, 60, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102032, 4, 3, -1, 'Ragefire Sabatons', 6841, 2, 0, 0, 1, 2842, 568, 8, -1, -1, 19, 14, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 4, 3, 7, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 105, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 2, '', 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 911, 40, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102033, 4, 3, -1, 'Ragefire Bracers', 25766, 2, 0, 0, 1, 1865, 373, 9, -1, -1, 19, 14, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 4, 2, 7, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 75, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 2, '', 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 911, 30, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102034, 4, 3, -1, 'Ragefire Gauntlets', 6842, 2, 0, 0, 1, 2027, 405, 10, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 4, 3, 7, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 110, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 2, '', 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 911, 30, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
) AS candidate
CROSS JOIN (
    SELECT COUNT(*) AS conflicts FROM `item_template`
    WHERE `entry` BETWEEN 102025 AND 102034 OR `name` IN ('Searing Blade Hood', 'Searing Blade Leggings', 'Searing Blade Slippers', 'Searing Blade Bindings', 'Searing Blade Gloves', 'Ragefire Breastplate', 'Ragefire Legguards', 'Ragefire Sabatons', 'Ragefire Bracers', 'Ragefire Gauntlets') OR `itemset` IN (910,911)
) AS guard
WHERE guard.conflicts = 0;
    IF ROW_COUNT() <> 10 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC Stage 3 item guard refused';
    END IF;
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
    IF ROW_COUNT() <> 10 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC Stage 3 loot guard refused';
    END IF;
INSERT INTO spell_proc
(SpellId,SchoolMask,SpellFamilyName,SpellFamilyMask0,SpellFamilyMask1,SpellFamilyMask2,ProcFlags,SpellTypeMask,SpellPhaseMask,HitMask,AttributesMask,DisableEffectsMask,ProcsPerMinute,Chance,Cooldown,Charges)
SELECT candidate.* FROM (
 SELECT 90116 AS SpellId,0 AS SchoolMask,0 AS SpellFamilyName,0 AS SpellFamilyMask0,0 AS SpellFamilyMask1,0 AS SpellFamilyMask2,87312 AS ProcFlags,3 AS SpellTypeMask,2 AS SpellPhaseMask,3 AS HitMask,0 AS AttributesMask,0 AS DisableEffectsMask,0 AS ProcsPerMinute,100 AS Chance,0 AS Cooldown,0 AS Charges
 UNION ALL SELECT 90119,0,0,0,0,0,20,1,2,3,0,0,0,100,0,0
) AS candidate
CROSS JOIN (SELECT COUNT(*) AS conflicts FROM spell_proc WHERE ABS(SpellId) IN (90116,90119)) AS guard
WHERE guard.conflicts=0;
    IF ROW_COUNT() <> 2 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC Stage 3 proc guard refused';
    END IF;
INSERT INTO spell_script_names (spell_id,ScriptName)
SELECT candidate.* FROM (
 SELECT 90116 AS spell_id,'spell_naxx_rfc_set_listener' AS ScriptName
 UNION ALL SELECT 90119,'spell_naxx_rfc_set_listener'
) AS candidate
CROSS JOIN (SELECT COUNT(*) AS conflicts FROM spell_script_names WHERE ABS(spell_id) IN (90116,90119) OR ScriptName='spell_naxx_rfc_set_listener') AS guard
WHERE guard.conflicts=0;
    IF ROW_COUNT() <> 2 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC Stage 3 binding guard refused';
    END IF;
    COMMIT;
    SELECT 'RFC_STAGE3_MODULE_INSTALL_COMMITTED' AS outcome, 10 AS items, 10 AS drops, 2 AS procs, 2 AS bindings;
END//
DELIMITER ;
CALL acore_world.rfc_stage3_module_install();
DROP PROCEDURE acore_world.rfc_stage3_module_install;
