-- CosmicCuddle: RFC Stage 2 boss equipment, private owner playtest candidate.
-- Apply through the normal Naxxramas Core world updater only after backup
-- verification, exact matching compiled scripts and all four server/client DBCs.
-- Initial install only. Unchanged updater ledger skips this file.
-- Forced replay or existing/drifted rows refuse, never delete or replace.
-- Keep this migration immutable after application; use reviewed forward repair
-- migrations for later drift. Backups and service isolation are operator gates.
SET NAMES utf8mb4;
SET SESSION sql_mode='STRICT_ALL_TABLES,NO_ENGINE_SUBSTITUTION';
SET SESSION completion_type=0;
DELIMITER //
CREATE PROCEDURE acore_world.rfc_stage2_module_install()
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
           ('item_template','spell_script_names','spell_dbc','spellcategory_dbc')
           AND ENGINE='InnoDB') <> 4
       OR EXISTS (SELECT 1 FROM information_schema.TRIGGERS
           WHERE TRIGGER_SCHEMA=DATABASE() AND EVENT_OBJECT_TABLE IN
           ('item_template','spell_script_names')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC schema or trigger guard refused';
    END IF;
    START TRANSACTION;
    IF EXISTS (SELECT 1 FROM spellcategory_dbc WHERE ID=65000)
       OR EXISTS (SELECT 1 FROM spell_dbc WHERE Category=65000 OR ID IN
           (90100,90101,90102,90103,90104,90105,90106,90109,90110,90111,90112,90113)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC spell override collision';
    END IF;
    IF (SELECT COUNT(*) FROM item_template WHERE entry IN (14145,14147,14149,14150,14151)
        AND Quality=2 AND bonding=1 AND stackable=1) <> 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC preserved legacy item guard refused';
    END IF;
INSERT INTO `item_template` (`entry`, `class`, `subclass`, `SoundOverrideSubclass`, `name`, `displayid`, `Quality`, `Flags`, `FlagsExtra`, `BuyCount`, `BuyPrice`, `SellPrice`, `InventoryType`, `AllowableClass`, `AllowableRace`, `ItemLevel`, `RequiredLevel`, `RequiredSkill`, `RequiredSkillRank`, `requiredspell`, `requiredhonorrank`, `RequiredCityRank`, `RequiredReputationFaction`, `RequiredReputationRank`, `maxcount`, `stackable`, `ContainerSlots`, `stat_type1`, `stat_value1`, `stat_type2`, `stat_value2`, `stat_type3`, `stat_value3`, `stat_type4`, `stat_value4`, `stat_type5`, `stat_value5`, `stat_type6`, `stat_value6`, `stat_type7`, `stat_value7`, `stat_type8`, `stat_value8`, `stat_type9`, `stat_value9`, `stat_type10`, `stat_value10`, `ScalingStatDistribution`, `ScalingStatValue`, `dmg_min1`, `dmg_max1`, `dmg_type1`, `dmg_min2`, `dmg_max2`, `dmg_type2`, `armor`, `holy_res`, `fire_res`, `nature_res`, `frost_res`, `shadow_res`, `arcane_res`, `delay`, `ammo_type`, `RangedModRange`, `spellid_1`, `spelltrigger_1`, `spellcharges_1`, `spellppmRate_1`, `spellcooldown_1`, `spellcategory_1`, `spellcategorycooldown_1`, `spellid_2`, `spelltrigger_2`, `spellcharges_2`, `spellppmRate_2`, `spellcooldown_2`, `spellcategory_2`, `spellcategorycooldown_2`, `spellid_3`, `spelltrigger_3`, `spellcharges_3`, `spellppmRate_3`, `spellcooldown_3`, `spellcategory_3`, `spellcategorycooldown_3`, `spellid_4`, `spelltrigger_4`, `spellcharges_4`, `spellppmRate_4`, `spellcooldown_4`, `spellcategory_4`, `spellcategorycooldown_4`, `spellid_5`, `spelltrigger_5`, `spellcharges_5`, `spellppmRate_5`, `spellcooldown_5`, `spellcategory_5`, `spellcategorycooldown_5`, `bonding`, `description`, `PageText`, `LanguageID`, `PageMaterial`, `startquest`, `lockid`, `Material`, `sheath`, `RandomProperty`, `RandomSuffix`, `block`, `itemset`, `MaxDurability`, `area`, `Map`, `BagFamily`, `TotemCategory`, `socketColor_1`, `socketContent_1`, `socketColor_2`, `socketContent_2`, `socketColor_3`, `socketContent_3`, `socketBonus`, `GemProperties`, `RequiredDisenchantSkill`, `ArmorDamageModifier`, `duration`, `ItemLimitCategory`, `HolidayId`, `ScriptName`, `DisenchantID`, `FoodType`, `minMoneyLoot`, `maxMoneyLoot`, `flagsCustom`, `VerifiedBuild`)
SELECT candidate.* FROM (
SELECT 102000 AS `entry`, 2 AS `class`, 4 AS `subclass`, -1 AS `SoundOverrideSubclass`, 'Oggleflint''s Bonecrusher' AS `name`, 9117 AS `displayid`, 3 AS `Quality`, 0 AS `Flags`, 0 AS `FlagsExtra`, 1 AS `BuyCount`, 10129 AS `BuyPrice`, 2025 AS `SellPrice`, 13 AS `InventoryType`, -1 AS `AllowableClass`, -1 AS `AllowableRace`, 19 AS `ItemLevel`, 14 AS `RequiredLevel`, 0 AS `RequiredSkill`, 0 AS `RequiredSkillRank`, 0 AS `requiredspell`, 0 AS `requiredhonorrank`, 0 AS `RequiredCityRank`, 0 AS `RequiredReputationFaction`, 0 AS `RequiredReputationRank`, 0 AS `maxcount`, 1 AS `stackable`, 0 AS `ContainerSlots`, 4 AS `stat_type1`, 2 AS `stat_value1`, 7 AS `stat_type2`, 2 AS `stat_value2`, 0 AS `stat_type3`, 0 AS `stat_value3`, 0 AS `stat_type4`, 0 AS `stat_value4`, 0 AS `stat_type5`, 0 AS `stat_value5`, 0 AS `stat_type6`, 0 AS `stat_value6`, 0 AS `stat_type7`, 0 AS `stat_value7`, 0 AS `stat_type8`, 0 AS `stat_value8`, 0 AS `stat_type9`, 0 AS `stat_value9`, 0 AS `stat_type10`, 0 AS `stat_value10`, 0 AS `ScalingStatDistribution`, 0 AS `ScalingStatValue`, 17 AS `dmg_min1`, 33 AS `dmg_max1`, 0 AS `dmg_type1`, 0 AS `dmg_min2`, 0 AS `dmg_max2`, 0 AS `dmg_type2`, 0 AS `armor`, 0 AS `holy_res`, 0 AS `fire_res`, 0 AS `nature_res`, 0 AS `frost_res`, 0 AS `shadow_res`, 0 AS `arcane_res`, 2400 AS `delay`, 0 AS `ammo_type`, 0 AS `RangedModRange`, 90100 AS `spellid_1`, 2 AS `spelltrigger_1`, 0 AS `spellcharges_1`, 2.0 AS `spellppmRate_1`, -1 AS `spellcooldown_1`, 0 AS `spellcategory_1`, -1 AS `spellcategorycooldown_1`, 0 AS `spellid_2`, 0 AS `spelltrigger_2`, 0 AS `spellcharges_2`, 0 AS `spellppmRate_2`, -1 AS `spellcooldown_2`, 0 AS `spellcategory_2`, -1 AS `spellcategorycooldown_2`, 0 AS `spellid_3`, 0 AS `spelltrigger_3`, 0 AS `spellcharges_3`, 0 AS `spellppmRate_3`, -1 AS `spellcooldown_3`, 0 AS `spellcategory_3`, -1 AS `spellcategorycooldown_3`, 0 AS `spellid_4`, 0 AS `spelltrigger_4`, 0 AS `spellcharges_4`, 0 AS `spellppmRate_4`, -1 AS `spellcooldown_4`, 0 AS `spellcategory_4`, -1 AS `spellcategorycooldown_4`, 0 AS `spellid_5`, 0 AS `spelltrigger_5`, 0 AS `spellcharges_5`, 0 AS `spellppmRate_5`, -1 AS `spellcooldown_5`, 0 AS `spellcategory_5`, -1 AS `spellcategorycooldown_5`, 1 AS `bonding`, '' AS `description`, 0 AS `PageText`, 0 AS `LanguageID`, 0 AS `PageMaterial`, 0 AS `startquest`, 0 AS `lockid`, 2 AS `Material`, 3 AS `sheath`, 0 AS `RandomProperty`, 0 AS `RandomSuffix`, 0 AS `block`, 0 AS `itemset`, 55 AS `MaxDurability`, 0 AS `area`, 0 AS `Map`, 0 AS `BagFamily`, 0 AS `TotemCategory`, 0 AS `socketColor_1`, 0 AS `socketContent_1`, 0 AS `socketColor_2`, 0 AS `socketContent_2`, 0 AS `socketColor_3`, 0 AS `socketContent_3`, 0 AS `socketBonus`, 0 AS `GemProperties`, 25 AS `RequiredDisenchantSkill`, 0 AS `ArmorDamageModifier`, 0 AS `duration`, 0 AS `ItemLimitCategory`, 0 AS `HolidayId`, '' AS `ScriptName`, 41 AS `DisenchantID`, 0 AS `FoodType`, 0 AS `minMoneyLoot`, 0 AS `maxMoneyLoot`, 0 AS `flagsCustom`, NULL AS `VerifiedBuild`
UNION ALL
SELECT 102001, 4, 6, -1, 'Troggbone Bulwark', 23835, 3, 0, 0, 1, 5323, 1064, 14, -1, -1, 19, 14, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 7, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 380, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 1, 4, 0, 0, 7, 0, 75, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 41, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102002, 2, 2, -1, 'Flintstone Bow', 20652, 3, 0, 0, 1, 11202, 2240, 15, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 20, 34, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2400, 2, 0, 90101, 2, 0, 2.0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 41, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102003, 4, 2, -1, 'Rockhide Leggings', 1978, 2, 0, 0, 1, 4024, 804, 7, -1, -1, 19, 14, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 3, 3, 7, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 68, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 55, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102004, 4, 0, -1, 'Trogg Chieftain''s Band', 9837, 2, 524288, 0, 1, 3350, 837, 11, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 4, 2, 7, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102005, 2, 10, -1, 'Earthcaller''s Staff', 20402, 2, 0, 0, 1, 7489, 1497, 17, -1, -1, 19, 14, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 5, 4, 6, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 30, 46, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2800, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 2, 2, 0, 0, 0, 0, 65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 22, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102006, 2, 7, -1, 'Blazing Felblade', 24981, 3, 0, 0, 1, 8712, 1742, 13, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 23, 43, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2600, 0, 0, 90102, 2, 0, 2.0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 41, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102007, 2, 7, -1, 'Hungerer''s Felblade', 24981, 3, 0, 0, 1, 8712, 1742, 13, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 4, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 22, 42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2600, 0, 0, 90103, 2, 0, 1.5, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 65, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 41, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102008, 2, 1, -1, 'Hungerer''s Cleaver', 19221, 3, 0, 0, 1, 10421, 2084, 17, -1, -1, 21, 16, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 4, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 39, 61, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 3400, 0, 0, 90104, 2, 0, 1.5, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 75, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 41, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102009, 4, 1, -1, 'Subterranean Shroud', 24985, 3, 0, 0, 1, 3086, 617, 16, -1, -1, 19, 14, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 5, 4, 6, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 41, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102010, 4, 3, -1, 'Emberforged Gauntlets', 6842, 2, 0, 0, 1, 2027, 405, 10, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 4, 3, 7, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 110, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 35, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102011, 4, 0, -1, 'Smouldering Ember', 11410, 2, 0, 0, 1, 2665, 666, 23, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 5, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 90109, 1, 0, 0.0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, 'An ember that refuses to extinguish.', 0, 0, 0, 0, 0, -1, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102012, 2, 15, -1, 'Invoker''s Ritual Blade', 24990, 3, 0, 0, 1, 12546, 2509, 13, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 5, 3, 45, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 10, 20, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1500, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 41, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102013, 2, 19, -1, 'Invoker''s Wand', 21011, 3, 0, 0, 1, 8301, 1660, 26, -1, -1, 23, 16, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 24, 42, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1800, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 45, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 41, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102014, 4, 0, -1, 'Searing Blade Grimoire', 11410, 2, 0, 0, 1, 2665, 666, 23, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 5, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 90110, 1, 0, 0.0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, -1, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102015, 4, 0, -1, 'Pendant of Dark Rituals', 9854, 2, 0, 0, 1, 6000, 1500, 2, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 5, 2, 6, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102016, 2, 15, -1, 'Bazzalan''s Fang', 20590, 3, 0, 0, 1, 12546, 2509, 13, -1, -1, 21, 16, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 16, 30, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1800, 0, 0, 90105, 2, 0, 2.0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 45, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 41, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102017, 2, 15, -1, 'Bazzalan''s Wicked Fang', 20590, 3, 0, 0, 1, 12546, 2509, 13, -1, -1, 21, 16, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 3, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12, 23, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1400, 0, 0, 90106, 2, 0, 1.5, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 1, 3, 0, 0, 0, 0, 45, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 41, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102018, 4, 2, -1, 'Satyrhide Footpads', 703, 3, 0, 0, 1, 5375, 1075, 8, -1, -1, 21, 16, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 3, 4, 7, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 58, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 40, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 41, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102019, 4, 1, -1, 'Cloak of the Betrayer', 15120, 2, 0, 0, 1, 3150, 630, 16, -1, -1, 20, 15, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 3, 3, 7, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 18, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, '', 2, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102020, 4, 2, -1, 'Shadowstalker Belt', 28384, 2, 0, 0, 1, 2028, 405, 6, -1, -1, 21, 16, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 3, 3, 7, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 46, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 8, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 3, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102021, 4, 1, -1, 'Gloves of Forbidden Rituals', 16966, 2, 0, 0, 1, 1823, 364, 10, -1, -1, 21, 16, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 5, 4, 6, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 7, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 0, 0, '', 3, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102022, 4, 0, -1, 'Horn of Bazzalan', 13081, 3, 524288, 0, 1, 3200, 800, 12, -1, -1, 21, 16, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 90111, 0, 0, 0.0, 300000, 65000, 300000, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 90, 0, '', 41, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102023, 4, 0, -1, 'Enchanted Horn of Bazzalan', 13122, 3, 524288, 0, 1, 3200, 800, 12, -1, -1, 21, 16, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 90112, 0, 0, 0.0, 300000, 65000, 300000, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 90, 0, '', 41, 0, 0, 0, 0, NULL
UNION ALL
SELECT 102024, 4, 0, -1, 'Hardened Horn of Bazzalan', 956, 3, 524288, 0, 1, 3200, 800, 12, -1, -1, 21, 16, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 90113, 0, 0, 0.0, 300000, 65000, 300000, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 0, 0, 0, 0, -1, 0, -1, 1, '', 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 25, 0, 0, 90, 0, '', 41, 0, 0, 0, 0, NULL
) AS candidate
CROSS JOIN (SELECT COUNT(*) AS conflicts FROM `item_template`
 WHERE `entry` BETWEEN 102000 AND 102024 OR `name` IN ('Oggleflint''s Bonecrusher', 'Troggbone Bulwark', 'Flintstone Bow', 'Rockhide Leggings', 'Trogg Chieftain''s Band', 'Earthcaller''s Staff', 'Blazing Felblade', 'Hungerer''s Felblade', 'Hungerer''s Cleaver', 'Subterranean Shroud', 'Emberforged Gauntlets', 'Smouldering Ember', 'Invoker''s Ritual Blade', 'Invoker''s Wand', 'Searing Blade Grimoire', 'Pendant of Dark Rituals', 'Bazzalan''s Fang', 'Bazzalan''s Wicked Fang', 'Satyrhide Footpads', 'Cloak of the Betrayer', 'Shadowstalker Belt', 'Gloves of Forbidden Rituals', 'Horn of Bazzalan', 'Enchanted Horn of Bazzalan', 'Hardened Horn of Bazzalan') OR `spellcategory_1` = 65000 OR `spellcategory_2` = 65000 OR `spellcategory_3` = 65000 OR `spellcategory_4` = 65000 OR `spellcategory_5` = 65000) AS guard
WHERE guard.conflicts = 0;
    IF ROW_COUNT() <> 25 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC item guard refused';
    END IF;
UPDATE `item_template` SET `Quality` = 3, `ItemLevel` = 19, `RequiredLevel` = 14, `stat_value2` = 3, `stat_type3` = 45, `stat_value3` = 4, `armor` = 16, `DisenchantID` = 41
WHERE `entry` <=> 14148
  AND `class` <=> 4
  AND `subclass` <=> 1
  AND `SoundOverrideSubclass` <=> -1
  AND CAST(`name` AS BINARY) <=> CAST('Crystalline Cuffs' AS BINARY)
  AND `displayid` <=> 24983
  AND `Quality` <=> 2
  AND `Flags` <=> 0
  AND `FlagsExtra` <=> 0
  AND `BuyCount` <=> 1
  AND `BuyPrice` <=> 1043
  AND `SellPrice` <=> 208
  AND `InventoryType` <=> 9
  AND `AllowableClass` <=> -1
  AND `AllowableRace` <=> -1
  AND `ItemLevel` <=> 18
  AND `RequiredLevel` <=> 13
  AND `RequiredSkill` <=> 0
  AND `RequiredSkillRank` <=> 0
  AND `requiredspell` <=> 0
  AND `requiredhonorrank` <=> 0
  AND `RequiredCityRank` <=> 0
  AND `RequiredReputationFaction` <=> 0
  AND `RequiredReputationRank` <=> 0
  AND `maxcount` <=> 0
  AND `stackable` <=> 1
  AND `ContainerSlots` <=> 0
  AND `stat_type1` <=> 6
  AND `stat_value1` <=> 2
  AND `stat_type2` <=> 5
  AND `stat_value2` <=> 1
  AND `stat_type3` <=> 0
  AND `stat_value3` <=> 0
  AND `stat_type4` <=> 0
  AND `stat_value4` <=> 0
  AND `stat_type5` <=> 0
  AND `stat_value5` <=> 0
  AND `stat_type6` <=> 0
  AND `stat_value6` <=> 0
  AND `stat_type7` <=> 0
  AND `stat_value7` <=> 0
  AND `stat_type8` <=> 0
  AND `stat_value8` <=> 0
  AND `stat_type9` <=> 0
  AND `stat_value9` <=> 0
  AND `stat_type10` <=> 0
  AND `stat_value10` <=> 0
  AND `ScalingStatDistribution` <=> 0
  AND `ScalingStatValue` <=> 0
  AND `dmg_min1` <=> 0
  AND `dmg_max1` <=> 0
  AND `dmg_type1` <=> 0
  AND `dmg_min2` <=> 0
  AND `dmg_max2` <=> 0
  AND `dmg_type2` <=> 0
  AND `armor` <=> 14
  AND `holy_res` <=> 0
  AND `fire_res` <=> 0
  AND `nature_res` <=> 0
  AND `frost_res` <=> 0
  AND `shadow_res` <=> 0
  AND `arcane_res` <=> 0
  AND `delay` <=> 0
  AND `ammo_type` <=> 0
  AND `RangedModRange` <=> 0
  AND `spellid_1` <=> 0
  AND `spelltrigger_1` <=> 0
  AND `spellcharges_1` <=> 0
  AND `spellppmRate_1` <=> 0
  AND `spellcooldown_1` <=> -1
  AND `spellcategory_1` <=> 0
  AND `spellcategorycooldown_1` <=> -1
  AND `spellid_2` <=> 0
  AND `spelltrigger_2` <=> 0
  AND `spellcharges_2` <=> 0
  AND `spellppmRate_2` <=> 0
  AND `spellcooldown_2` <=> -1
  AND `spellcategory_2` <=> 0
  AND `spellcategorycooldown_2` <=> -1
  AND `spellid_3` <=> 0
  AND `spelltrigger_3` <=> 0
  AND `spellcharges_3` <=> 0
  AND `spellppmRate_3` <=> 0
  AND `spellcooldown_3` <=> -1
  AND `spellcategory_3` <=> 0
  AND `spellcategorycooldown_3` <=> -1
  AND `spellid_4` <=> 0
  AND `spelltrigger_4` <=> 0
  AND `spellcharges_4` <=> 0
  AND `spellppmRate_4` <=> 0
  AND `spellcooldown_4` <=> -1
  AND `spellcategory_4` <=> 0
  AND `spellcategorycooldown_4` <=> -1
  AND `spellid_5` <=> 0
  AND `spelltrigger_5` <=> 0
  AND `spellcharges_5` <=> 0
  AND `spellppmRate_5` <=> 0
  AND `spellcooldown_5` <=> -1
  AND `spellcategory_5` <=> 0
  AND `spellcategorycooldown_5` <=> -1
  AND `bonding` <=> 1
  AND CAST(`description` AS BINARY) <=> CAST('' AS BINARY)
  AND `PageText` <=> 0
  AND `LanguageID` <=> 0
  AND `PageMaterial` <=> 0
  AND `startquest` <=> 0
  AND `lockid` <=> 0
  AND `Material` <=> 7
  AND `sheath` <=> 0
  AND `RandomProperty` <=> 0
  AND `RandomSuffix` <=> 0
  AND `block` <=> 0
  AND `itemset` <=> 0
  AND `MaxDurability` <=> 20
  AND `area` <=> 0
  AND `Map` <=> 0
  AND `BagFamily` <=> 0
  AND `TotemCategory` <=> 0
  AND `socketColor_1` <=> 0
  AND `socketContent_1` <=> 0
  AND `socketColor_2` <=> 0
  AND `socketContent_2` <=> 0
  AND `socketColor_3` <=> 0
  AND `socketContent_3` <=> 0
  AND `socketBonus` <=> 0
  AND `GemProperties` <=> 0
  AND `RequiredDisenchantSkill` <=> 25
  AND `ArmorDamageModifier` <=> 0
  AND `duration` <=> 0
  AND `ItemLimitCategory` <=> 0
  AND `HolidayId` <=> 0
  AND CAST(`ScriptName` AS BINARY) <=> CAST('' AS BINARY)
  AND `DisenchantID` <=> 2
  AND `FoodType` <=> 0
  AND `minMoneyLoot` <=> 0
  AND `maxMoneyLoot` <=> 0
  AND `flagsCustom` <=> 0
  AND `VerifiedBuild` <=> 12340;
    IF ROW_COUNT() <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC Cuffs guard refused';
    END IF;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`)
SELECT candidate.spell_id, candidate.ScriptName
FROM (
    SELECT 90100 AS spell_id, 'spell_naxx_rfc_boss_area_proc' AS ScriptName
    UNION ALL SELECT 90101, 'spell_naxx_rfc_boss_area_proc'
    UNION ALL SELECT 90104, 'spell_naxx_rfc_boss_area_proc'
) AS candidate
CROSS JOIN (
    SELECT COUNT(*) AS conflicts FROM `spell_script_names`
    WHERE `spell_id` IN (90100,90101,90104,-90100,-90101,-90104)
       OR `ScriptName` = 'spell_naxx_rfc_boss_area_proc'
) AS guard
WHERE guard.conflicts = 0;
    IF ROW_COUNT() <> 3 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='RFC binding guard refused';
    END IF;
    COMMIT;
    SELECT 'RFC_STAGE2_MODULE_INSTALL_COMMITTED' AS outcome, 25 AS items, 1 AS cuffs, 3 AS bindings;
END//
DELIMITER ;
CALL acore_world.rfc_stage2_module_install();
DROP PROCEDURE acore_world.rfc_stage2_module_install;
