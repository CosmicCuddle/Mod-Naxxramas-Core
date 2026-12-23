-- CosmicCuddle: combined remaining RFC equipment, ordinary drops and quest rewards.
-- REVIEW ONLY: not registered with the automatic updater; activation requires
-- matching source/DBC validation, exact installed preimages, backup and approval.
-- Rare equipment is delivered by a single native ordinary death proposal,
-- not by three independent creature/reference rows.
SET NAMES utf8mb4;
SET SESSION sql_mode='STRICT_ALL_TABLES,NO_ENGINE_SUBSTITUTION';
SET SESSION completion_type=0;
DELIMITER //
CREATE PROCEDURE acore_world.rfc_remaining_loot_install()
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
           ('item_template','creature_template','creature_loot_template','reference_loot_template','quest_template','spell_dbc','spell_bonus_data','spell_proc','spell_script_names','conditions') AND ENGINE='InnoDB') <> 10
       OR EXISTS (SELECT 1 FROM information_schema.TRIGGERS
           WHERE TRIGGER_SCHEMA=DATABASE() AND EVENT_OBJECT_TABLE IN
           ('item_template','creature_loot_template','quest_template')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC remaining schema or trigger guard refused';
    END IF;
    START TRANSACTION;
    IF (SELECT COUNT(*) FROM item_template WHERE entry BETWEEN 102000 AND 102024 AND bonding=1 AND stackable=1) <> 25
       OR NOT EXISTS (SELECT 1 FROM item_template WHERE entry=14148 AND Quality=3 AND ItemLevel=19)
       OR (SELECT COUNT(*) FROM item_template WHERE Quality=2 AND bonding=2 AND stackable=1 AND
        ((entry BETWEEN 102025 AND 102029 AND itemset=910) OR (entry BETWEEN 102030 AND 102034 AND itemset=911))) <> 10
       OR (SELECT COUNT(*) FROM creature_loot_template WHERE Item BETWEEN 102025 AND 102034) <> 10
       OR (SELECT COUNT(*) FROM spell_script_names WHERE spell_id IN (90100,90101,90104)
           AND ScriptName='spell_naxx_rfc_boss_area_proc') <> 3
       OR (SELECT COUNT(*) FROM spell_script_names WHERE spell_id IN (90116,90119)
           AND ScriptName='spell_naxx_rfc_set_listener') <> 2
       OR (SELECT COUNT(*) FROM spell_proc WHERE SpellId IN (90116,90119)) <> 2 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC Stage 2/3 dependency guard refused';
    END IF;
    IF (SELECT COUNT(*) FROM creature_template WHERE entry BETWEEN 11318 AND 11324 AND lootid=entry) <> 7
       OR (SELECT COUNT(*) FROM creature_template WHERE lootid BETWEEN 11318 AND 11324) <> 7
       OR EXISTS (SELECT 1 FROM creature_loot_template WHERE Item BETWEEN 102035 AND 102049)
       OR EXISTS (SELECT 1 FROM reference_loot_template WHERE Item BETWEEN 102035 AND 102049)
       OR EXISTS (SELECT 1 FROM quest_template WHERE RewardChoiceItemID1 BETWEEN 102035 AND 102049 OR RewardChoiceItemID2 BETWEEN 102035 AND 102049 OR RewardChoiceItemID3 BETWEEN 102035 AND 102049 OR RewardChoiceItemID4 BETWEEN 102035 AND 102049 OR RewardChoiceItemID5 BETWEEN 102035 AND 102049 OR RewardChoiceItemID6 BETWEEN 102035 AND 102049)
       OR EXISTS (SELECT 1 FROM spell_dbc WHERE ID IN (90107,90108))
       OR EXISTS (SELECT 1 FROM spell_bonus_data WHERE entry IN (90107,90108))
       OR EXISTS (SELECT 1 FROM spell_proc WHERE ABS(SpellId) IN (90107,90108))
       OR EXISTS (SELECT 1 FROM spell_script_names WHERE ABS(spell_id) IN (90107,90108))
       OR EXISTS (SELECT 1 FROM conditions WHERE
           (SourceTypeOrReferenceId IN (1,10) AND SourceEntry BETWEEN 102035 AND 102049)
           OR (SourceTypeOrReferenceId=24 AND ABS(SourceEntry) IN (90107,90108))) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC remaining source or asset collision';
    END IF;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `FlagsExtra`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `RequiredSkill`, `RequiredSkillRank`, `requiredspell`, `requiredhonorrank`, `RequiredCityRank`, `RequiredReputationFaction`, `RequiredReputationRank`, `maxcount`, `stackable`, `ContainerSlots`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `stat_type3`, `stat_value3`, `stat_type4`, `stat_value4`, `stat_type5`, `stat_value5`, `stat_type6`, `stat_value6`, `stat_type7`, `stat_value7`, `stat_type8`, `stat_value8`, `stat_type9`, `stat_value9`, `stat_type10`, `stat_value10`, `ScalingStatDistribution`, `ScalingStatValue`, `dmg_min1`, `dmg_max1`, `dmg_type1`, `dmg_min2`, `dmg_max2`, `dmg_type2`, `armor`, `holy_res`, `fire_res`, `nature_res`, `frost_res`, `shadow_res`, `arcane_res`, `delay`, `ammo_type`, `RangedModRange`, `spellid_1`, `spelltrigger_1`, `spellcharges_1`, `spellppmRate_1`, `spellcooldown_1`, `spellcategory_1`, `spellcategorycooldown_1`, `spellid_2`, `spelltrigger_2`, `spellcharges_2`, `spellppmRate_2`, `spellcooldown_2`, `spellcategory_2`, `spellcategorycooldown_2`, `spellid_3`, `spelltrigger_3`, `spellcharges_3`, `spellppmRate_3`, `spellcooldown_3`, `spellcategory_3`, `spellcategorycooldown_3`, `spellid_4`, `spelltrigger_4`, `spellcharges_4`, `spellppmRate_4`, `spellcooldown_4`, `spellcategory_4`, `spellcategorycooldown_4`, `spellid_5`, `spelltrigger_5`, `spellcharges_5`, `spellppmRate_5`, `spellcooldown_5`, `spellcategory_5`, `spellcategorycooldown_5`, `bonding`, `description`, `PageText`, `LanguageID`, `PageMaterial`, `startquest`, `lockid`, `Material`, `sheath`, `RandomProperty`, `RandomSuffix`, `block`, `itemset`, `MaxDurability`, `area`, `Map`, `BagFamily`, `TotemCategory`, `socketColor_1`, `socketContent_1`, `socketColor_2`, `socketContent_2`, `socketColor_3`, `socketContent_3`, `socketBonus`, `GemProperties`, `RequiredDisenchantSkill`, `ArmorDamageModifier`, `duration`, `ItemLimitCategory`, `HolidayId`, `ScriptName`, `DisenchantID`, `FoodType`, `minMoneyLoot`, `maxMoneyLoot`, `flagsCustom`, `VerifiedBuild`)
SELECT candidate.* FROM (
SELECT 102035 AS `entry`, 4 AS `class`, 2 AS `subclass`, -1 AS `SoundOverrideSubclass`, 'Earthborer Hide Vest' AS `name`, 17214 AS `displayid`, 2 AS `Quality`, 0 AS `Flags`, 0 AS `FlagsExtra`, 1 AS `BuyCount`, 3446 AS `BuyPrice`, 689 AS `SellPrice`, 5 AS `InventoryType`, -1 AS `AllowableClass`, -1 AS `AllowableRace`, 20 AS `ItemLevel`, 15 AS `RequiredLevel`, 0 AS `RequiredSkill`, 0 AS `RequiredSkillRank`, 0 AS `requiredspell`, 0 AS `requiredhonorrank`, 0 AS `RequiredCityRank`, 0 AS `RequiredReputationFaction`, 0 AS `RequiredReputationRank`, 0 AS `maxcount`, 1 AS `stackable`, 0 AS `ContainerSlots`, 3 AS `stat_type1`, 4 AS `stat_value1`, 7 AS `stat_type2`, 4 AS `stat_value2`, 0 AS `stat_type3`, 0 AS `stat_value3`, 0 AS `stat_type4`, 0 AS `stat_value4`, 0 AS `stat_type5`, 0 AS `stat_value5`, 0 AS `stat_type6`, 0 AS `stat_value6`, 0 AS `stat_type7`, 0 AS `stat_value7`, 0 AS `stat_type8`, 0 AS `stat_value8`, 0 AS `stat_type9`, 0 AS `stat_value9`, 0 AS `stat_type10`, 0 AS `stat_value10`, 0 AS `ScalingStatDistribution`, 0 AS `ScalingStatValue`, 0 AS `dmg_min1`, 0 AS `dmg_max1`, 0 AS `dmg_type1`, 0 AS `dmg_min2`, 0 AS `dmg_max2`, 0 AS `dmg_type2`, 80 AS `armor`, 0 AS `holy_res`, 0 AS `fire_res`, 0 AS `nature_res`, 0 AS `frost_res`, 0 AS `shadow_res`, 0 AS `arcane_res`, 0 AS `delay`, 0 AS `ammo_type`, 0 AS `RangedModRange`, 0 AS `spellid_1`, 0 AS `spelltrigger_1`, 0 AS `spellcharges_1`, 0 AS `spellppmRate_1`, -1 AS `spellcooldown_1`, 0 AS `spellcategory_1`, -1 AS `spellcategorycooldown_1`, 0 AS `spellid_2`, 0 AS `spelltrigger_2`, 0 AS `spellcharges_2`, 0 AS `spellppmRate_2`, -1 AS `spellcooldown_2`, 0 AS `spellcategory_2`, -1 AS `spellcategorycooldown_2`, 0 AS `spellid_3`, 0 AS `spelltrigger_3`, 0 AS `spellcharges_3`, 0 AS `spellppmRate_3`, -1 AS `spellcooldown_3`, 0 AS `spellcategory_3`, -1 AS `spellcategorycooldown_3`, 0 AS `spellid_4`, 0 AS `spelltrigger_4`, 0 AS `spellcharges_4`, 0 AS `spellppmRate_4`, -1 AS `spellcooldown_4`, 0 AS `spellcategory_4`, -1 AS `spellcategorycooldown_4`, 0 AS `spellid_5`, 0 AS `spelltrigger_5`, 0 AS `spellcharges_5`, 0 AS `spellppmRate_5`, -1 AS `spellcooldown_5`, 0 AS `spellcategory_5`, -1 AS `spellcategorycooldown_5`, 2 AS `bonding`, '' AS `description`, 0 AS `PageText`, 0 AS `LanguageID`, 0 AS `PageMaterial`, 0 AS `startquest`, 0 AS `lockid`, 8 AS `Material`, 0 AS `sheath`, 0 AS `RandomProperty`, 0 AS `RandomSuffix`, 0 AS `block`, 0 AS `itemset`, 70 AS `MaxDurability`, 0 AS `area`, 0 AS `Map`, 0 AS `BagFamily`, 0 AS `TotemCategory`, 0 AS `socketColor_1`, 0 AS `socketContent_1`, 0 AS `socketColor_2`, 0 AS `socketContent_2`, 0 AS `socketColor_3`, 0 AS `socketContent_3`, 0 AS `socketBonus`, 0 AS `GemProperties`, 1 AS `RequiredDisenchantSkill`, 0 AS `ArmorDamageModifier`, 0 AS `duration`, 0 AS `ItemLimitCategory`, 0 AS `HolidayId`, '' AS `ScriptName`, 2 AS `DisenchantID`, 0 AS `FoodType`, 0 AS `minMoneyLoot`, 0 AS `maxMoneyLoot`, 0 AS `flagsCustom`, NULL AS `VerifiedBuild`
UNION ALL
SELECT 102036, 4, 2, -1, 'Earthborer Clawgrips', 17178, 2, 0, 0, 1, 1695, 339, 10, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 3, 3, 4, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 49, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 2, '', 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102037, 4, 3, -1, 'Molten Iron Girdle', 7932, 2, 0, 0, 1, 2099, 419, 6, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 4, 4, 7, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 96, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 2, '', 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 30, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102038, 4, 2, -1, 'Ragefire Mystic''s Tunic', 9739, 2, 0, 0, 1, 4113, 822, 5, -1, -1, 21, 16, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 5, 4, 6, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 82, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 2, '', 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 70, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 3, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102039, 4, 1, -1, 'Searing Blade Sash', 16833, 2, 0, 0, 1, 1393, 278, 6, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 5, 3, 6, 2, 7, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 19, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 2, '', 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 20, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102040, 2, 8, -1, 'Blade of the Burning Depths', 20071, 3, 0, 0, 1, 16302, 3260, 17, -1, -1, 22, 16, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 4, 3, 7, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 35, 57, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3200, 0, 0, 90107, 2, 0, 2, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 2, '', 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 80, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 41, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102041, 4, 0, -1, 'Heart of Ragefire', 9839, 3, 524288, 0, 1, 3250, 812, 11, -1, -1, 22, 16, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 5, 3, 7, 3, 45, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 2, '', 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 41, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102042, 2, 3, -1, 'Molten Shot', 21071, 3, 0, 0, 1, 7280, 1456, 26, -1, -1, 22, 16, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 23, 41, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2600, 3, 0, 90108, 2, 0, 2, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 2, '', 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 60, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 41, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102043, 2, 2, -1, 'Bow of Orgrimmar', 20550, 2, 0, 0, 1, 4861, 972, 15, -1, -1, 20, 14, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 18, 32, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2400, 2, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 45, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 22, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102044, 4, 6, -1, 'Shield of Orgrimmar', 18696, 2, 0, 0, 1, 5111, 1022, 14, -1, -1, 20, 14, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 7, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 365, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 1, 4, 0, 0, 6, 0, 65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 23, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102045, 4, 3, -1, 'Grimtotem Wristguards', 25766, 2, 0, 0, 1, 1865, 373, 9, -1, -1, 19, 14, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 4, 2, 7, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 73, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 30, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102046, 4, 2, -1, 'Featherwoven Bindings', 13355, 2, 0, 0, 1, 2360, 472, 9, -1, -1, 19, 14, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 5, 2, 6, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 35, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 3, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102047, 4, 2, -1, 'Darkweave Leggings', 1978, 2, 0, 0, 1, 4024, 804, 7, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 5, 4, 6, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 69, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 55, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 3, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102048, 4, 0, -1, 'Ring of the Beast Slayer', 9837, 2, 524288, 0, 1, 3350, 837, 11, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 3, 2, 7, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 3, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102049, 4, 0, -1, 'Ring of Fel Knowledge', 9837, 2, 524288, 0, 1, 3350, 837, 11, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 5, 2, 6, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 3, 0, 0, 0, 0, NULL
) AS candidate
CROSS JOIN (SELECT COUNT(*) AS conflicts FROM item_template
WHERE entry BETWEEN 102035 AND 102049 OR name IN ('Earthborer Hide Vest', 'Earthborer Clawgrips', 'Molten Iron Girdle', 'Ragefire Mystic''s Tunic', 'Searing Blade Sash', 'Blade of the Burning Depths', 'Heart of Ragefire', 'Molten Shot', 'Bow of Orgrimmar', 'Shield of Orgrimmar', 'Grimtotem Wristguards', 'Featherwoven Bindings', 'Darkweave Leggings', 'Ring of the Beast Slayer', 'Ring of Fel Knowledge')) AS guard
WHERE guard.conflicts = 0;
    IF ROW_COUNT() <> 15 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC remaining item guard refused';
    END IF;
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
    IF ROW_COUNT() <> 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC remaining ordinary loot guard refused';
    END IF;
UPDATE quest_template
SET RewardChoiceItemID5=102043, RewardChoiceItemQuantity5=1, RewardChoiceItemID6=102044, RewardChoiceItemQuantity6=1
WHERE ID=5730
  AND RewardChoiceItemID1 IN (15424,15443,15444,15445) AND RewardChoiceItemQuantity1=1
  AND RewardChoiceItemID2 IN (15424,15443,15444,15445) AND RewardChoiceItemQuantity2=1
  AND RewardChoiceItemID3 IN (15424,15443,15444,15445) AND RewardChoiceItemQuantity3=1
  AND RewardChoiceItemID4 IN (15424,15443,15444,15445) AND RewardChoiceItemQuantity4=1
  AND RewardChoiceItemID5=0 AND RewardChoiceItemQuantity5=0
  AND RewardChoiceItemID6=0 AND RewardChoiceItemQuantity6=0
  AND 15424 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3,RewardChoiceItemID4)
  AND 15443 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3,RewardChoiceItemID4)
  AND 15444 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3,RewardChoiceItemID4)
  AND 15445 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3,RewardChoiceItemID4)
  AND (SELECT COUNT(*) FROM item_template WHERE entry IN (102043,102044) AND bonding=1 AND Quality=2 AND stackable=1)=2;
    IF ROW_COUNT() <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC remaining quest 5730 guard refused';
    END IF;
UPDATE quest_template
SET RewardChoiceItemID3=102045, RewardChoiceItemQuantity3=1, RewardChoiceItemID4=102046, RewardChoiceItemQuantity4=1
WHERE ID=5724
  AND RewardChoiceItemID1 IN (15452,15453) AND RewardChoiceItemQuantity1=1
  AND RewardChoiceItemID2 IN (15452,15453) AND RewardChoiceItemQuantity2=1
  AND RewardChoiceItemID3=0 AND RewardChoiceItemQuantity3=0
  AND RewardChoiceItemID4=0 AND RewardChoiceItemQuantity4=0
  AND RewardChoiceItemID5=0 AND RewardChoiceItemQuantity5=0
  AND RewardChoiceItemID6=0 AND RewardChoiceItemQuantity6=0
  AND 15452 IN (RewardChoiceItemID1,RewardChoiceItemID2)
  AND 15453 IN (RewardChoiceItemID1,RewardChoiceItemID2)
  AND (SELECT COUNT(*) FROM item_template WHERE entry IN (102045,102046) AND bonding=1 AND Quality=2 AND stackable=1)=2;
    IF ROW_COUNT() <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC remaining quest 5724 guard refused';
    END IF;
UPDATE quest_template
SET RewardChoiceItemID4=102047, RewardChoiceItemQuantity4=1
WHERE ID=5725
  AND RewardChoiceItemID1 IN (15449,15450,15451) AND RewardChoiceItemQuantity1=1
  AND RewardChoiceItemID2 IN (15449,15450,15451) AND RewardChoiceItemQuantity2=1
  AND RewardChoiceItemID3 IN (15449,15450,15451) AND RewardChoiceItemQuantity3=1
  AND RewardChoiceItemID4=0 AND RewardChoiceItemQuantity4=0
  AND RewardChoiceItemID5=0 AND RewardChoiceItemQuantity5=0
  AND RewardChoiceItemID6=0 AND RewardChoiceItemQuantity6=0
  AND 15449 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3)
  AND 15450 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3)
  AND 15451 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3)
  AND (SELECT COUNT(*) FROM item_template WHERE entry IN (102047) AND bonding=1 AND Quality=2 AND stackable=1)=1;
    IF ROW_COUNT() <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC remaining quest 5725 guard refused';
    END IF;
UPDATE quest_template
SET RewardChoiceItemID4=102047, RewardChoiceItemQuantity4=1
WHERE ID=14356
  AND RewardChoiceItemID1 IN (15449,15450,15451) AND RewardChoiceItemQuantity1=1
  AND RewardChoiceItemID2 IN (15449,15450,15451) AND RewardChoiceItemQuantity2=1
  AND RewardChoiceItemID3 IN (15449,15450,15451) AND RewardChoiceItemQuantity3=1
  AND RewardChoiceItemID4=0 AND RewardChoiceItemQuantity4=0
  AND RewardChoiceItemID5=0 AND RewardChoiceItemQuantity5=0
  AND RewardChoiceItemID6=0 AND RewardChoiceItemQuantity6=0
  AND 15449 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3)
  AND 15450 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3)
  AND 15451 IN (RewardChoiceItemID1,RewardChoiceItemID2,RewardChoiceItemID3)
  AND (SELECT COUNT(*) FROM item_template WHERE entry IN (102047) AND bonding=1 AND Quality=2 AND stackable=1)=1;
    IF ROW_COUNT() <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC remaining quest 14356 guard refused';
    END IF;
UPDATE quest_template
SET RewardChoiceItemID1=102048, RewardChoiceItemQuantity1=1, RewardChoiceItemID2=102049, RewardChoiceItemQuantity2=1
WHERE ID=5761
  AND RewardChoiceItemID1=0 AND RewardChoiceItemQuantity1=0
  AND RewardChoiceItemID2=0 AND RewardChoiceItemQuantity2=0
  AND RewardChoiceItemID3=0 AND RewardChoiceItemQuantity3=0
  AND RewardChoiceItemID4=0 AND RewardChoiceItemQuantity4=0
  AND RewardChoiceItemID5=0 AND RewardChoiceItemQuantity5=0
  AND RewardChoiceItemID6=0 AND RewardChoiceItemQuantity6=0
  AND (SELECT COUNT(*) FROM item_template WHERE entry IN (102048,102049) AND bonding=1 AND Quality=2 AND stackable=1)=2;
    IF ROW_COUNT() <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC remaining quest 5761 guard refused';
    END IF;
    COMMIT;
    SELECT 'RFC_REMAINING_LOOT_INSTALL_COMMITTED' AS outcome, 15 AS items, 5 AS drops, 5 AS quests, 8 AS new_choices;
END//
DELIMITER ;
CALL acore_world.rfc_remaining_loot_install();
DROP PROCEDURE acore_world.rfc_remaining_loot_install;
