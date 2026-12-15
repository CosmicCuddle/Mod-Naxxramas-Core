-- The Rite of the Eternal Plains | CosmicCuddle | planner v1.5 Q3
-- DEVELOPMENT PREVIEW ONLY. Assembled disposable world copy; InnoDB; no concurrent writers.
-- Requires 02,03 fixture records; native adapter must be compiled/tested before activation.
START TRANSACTION;
SET @plr_ceremony_ok := (
 (SELECT COUNT(*) FROM creature_template WHERE entry=91000 AND gossip_menu_id=31000 AND (npcflag & 3)=3)=1
 AND (SELECT COUNT(*) FROM gossip_menu WHERE MenuID=31000 AND TextID=91000)=1
 AND (SELECT COUNT(*) FROM gossip_menu WHERE MenuID=31000)=1
 AND NOT EXISTS (SELECT 1 FROM gossip_menu_option WHERE MenuID=31000)
 AND NOT EXISTS (SELECT 1 FROM conditions WHERE SourceTypeOrReferenceId=15 AND SourceGroup=31000)
 AND (SELECT COUNT(*) FROM quest_template WHERE ID=91002 AND RequiredNpcOrGo1=91001 AND RequiredNpcOrGoCount1=1 AND AllowableRaces=32)=1
);
SELECT DATABASE() AS selected_schema,@plr_ceremony_ok AS all_preconditions_passed;
INSERT INTO gossip_menu_option (MenuID,OptionID,OptionIcon,OptionText,OptionType,OptionNpcFlag,ActionMenuID)
SELECT 31000,1,0,'I am ready to begin the ceremony.',1,1,0 FROM DUAL WHERE @plr_ceremony_ok=1;
SELECT ROW_COUNT() AS options_expected_1;
INSERT INTO conditions
(SourceTypeOrReferenceId,SourceGroup,SourceEntry,SourceId,ElseGroup,ConditionTypeOrReference,ConditionTarget,ConditionValue1,ConditionValue2,ConditionValue3,NegativeCondition,Comment)
SELECT 15,31000,1,0,0,9,0,91002,0,0,0,'PLR Q3 active and incomplete' FROM DUAL WHERE @plr_ceremony_ok=1
UNION ALL SELECT 15,31000,1,0,0,48,0,91002,0,1,1,'PLR Q3 not yet credited' FROM DUAL WHERE @plr_ceremony_ok=1;
SELECT ROW_COUNT() AS conditions_expected_2;
SELECT * FROM gossip_menu_option WHERE MenuID=31000;
SELECT * FROM conditions WHERE SourceTypeOrReferenceId=15 AND SourceGroup=31000;
ROLLBACK;
