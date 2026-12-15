-- The Rite of the Eternal Plains | CosmicCuddle | planner v1.5 Q4/Q8
-- DEVELOPMENT PREVIEW ONLY. Assembled disposable world, InnoDB, stop on errors.
-- Requires 05 reserved menus, conditions and options. Native adapter required.
START TRANSACTION;
SET @plr_entry_ok := (
 (SELECT COUNT(*) FROM creature_template WHERE
  (entry=3057 AND name='Cairne Bloodhoof' AND gossip_menu_id=5851 AND npcflag=3 AND ScriptName='npc_cairne_bloodhoof')
  OR (entry=5769 AND name='Arch Druid Hamuul Runetotem' AND gossip_menu_id=1629 AND npcflag=3 AND ScriptName='' AND AIName='')
  OR (entry=7875 AND name='Hadoken Swiftstrider' AND gossip_menu_id=6228 AND npcflag=3 AND ScriptName='' AND AIName='')
  OR (entry=11823 AND name='Vark Battlescar' AND gossip_menu_id=0 AND npcflag=2 AND ScriptName='' AND AIName='')
  OR (entry=10428 AND name='Motega Firemane' AND gossip_menu_id=0 AND npcflag=2 AND ScriptName='' AND AIName=''))=5
 AND (SELECT COUNT(*) FROM creature_template WHERE gossip_menu_id IN (5851,1629,6228))=3
 AND NOT EXISTS (SELECT 1 FROM creature_template WHERE gossip_menu_id BETWEEN 31010 AND 31055)
 AND NOT EXISTS (SELECT 1 FROM gossip_menu_option WHERE MenuID IN (5851,1629,6228) AND OptionID=90)
 AND NOT EXISTS (SELECT 1 FROM conditions WHERE SourceTypeOrReferenceId=15 AND SourceGroup IN (5851,1629,6228) AND SourceEntry=90)
 AND (SELECT COUNT(*) FROM gossip_menu WHERE MenuID IN (5851,1629,6228))=3
 AND (SELECT COUNT(*) FROM gossip_menu_option WHERE MenuID IN (1629,6228))=0
 AND (SELECT COUNT(*) FROM gossip_menu_option WHERE MenuID=5851 AND OptionID=0 AND ActionMenuID=5852)=1
 AND (SELECT COUNT(*) FROM gossip_menu_option WHERE MenuID IN (31010,31020,31030,31040,31050) AND OptionID=90 AND OptionType=1)=5
 AND (SELECT COUNT(*) FROM conditions WHERE SourceTypeOrReferenceId=15 AND SourceGroup IN (31010,31040,31050) AND SourceEntry=90)=7
);
SELECT DATABASE() AS selected_schema,@plr_entry_ok AS all_preconditions_passed;
-- Existing menu text IDs and ordinary options are not overwritten.
-- Copy the first actual dialogue choice, not an extra introductory click.
INSERT INTO gossip_menu_option
(MenuID,OptionID,OptionIcon,OptionText,OptionBroadcastTextID,OptionType,OptionNpcFlag,ActionMenuID,ActionPoiID,BoxCoded,BoxMoney,BoxText,BoxBroadcastTextID,VerifiedBuild)
SELECT m.base,o.OptionID,o.OptionIcon,o.OptionText,o.OptionBroadcastTextID,o.OptionType,o.OptionNpcFlag,o.ActionMenuID,o.ActionPoiID,o.BoxCoded,o.BoxMoney,o.BoxText,o.BoxBroadcastTextID,o.VerifiedBuild
FROM gossip_menu_option o JOIN (
 SELECT 31010 AS custom_menu,6228 AS base UNION ALL SELECT 31040,1629 UNION ALL SELECT 31050,5851
) m ON o.MenuID=m.custom_menu WHERE o.OptionID=90 AND @plr_entry_ok=1;
SELECT ROW_COUNT() AS additive_options_expected_3;
INSERT INTO conditions (SourceTypeOrReferenceId,SourceGroup,SourceEntry,SourceId,ElseGroup,ConditionTypeOrReference,ConditionTarget,ConditionValue1,ConditionValue2,ConditionValue3,NegativeCondition,ErrorType,ErrorTextId,ScriptName,Comment)
SELECT c.SourceTypeOrReferenceId,m.base,c.SourceEntry,c.SourceId,c.ElseGroup,c.ConditionTypeOrReference,c.ConditionTarget,c.ConditionValue1,c.ConditionValue2,c.ConditionValue3,c.NegativeCondition,c.ErrorType,c.ErrorTextId,c.ScriptName,c.Comment
FROM conditions c JOIN (
 SELECT 31010 AS custom_menu,6228 AS base UNION ALL SELECT 31040,1629 UNION ALL SELECT 31050,5851
) m ON c.SourceGroup=m.custom_menu WHERE c.SourceTypeOrReferenceId=15 AND c.SourceEntry=90 AND @plr_entry_ok=1;
SELECT ROW_COUNT() AS additive_conditions_expected_7;
-- These two NPCs had only questgiver flag 2. Add gossip bit, preserving questgiver.
-- Ordinary quest list remains prepared by the core. Test non-participants and spawn-level flag overrides.
UPDATE creature_template SET npcflag=npcflag|1, gossip_menu_id=CASE entry WHEN 11823 THEN 31020 WHEN 10428 THEN 31030 END
WHERE entry IN (11823,10428) AND @plr_entry_ok=1;
SELECT ROW_COUNT() AS new_gossip_npcs_expected_2;
SELECT entry,name,gossip_menu_id,npcflag,ScriptName FROM creature_template WHERE entry IN (3057,5769,7875,11823,10428);
SELECT * FROM gossip_menu_option WHERE MenuID IN (5851,1629,6228,31020,31030) ORDER BY MenuID,OptionID;
ROLLBACK;
