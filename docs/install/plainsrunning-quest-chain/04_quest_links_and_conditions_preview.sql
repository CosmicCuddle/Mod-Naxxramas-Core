-- The Rite of the Eternal Plains | CosmicCuddle | planner v1.5
-- DEVELOPMENT PREVIEW ONLY. Disposable assembled world copy; InnoDB; no concurrent writers.
-- Requires staged quest and NPC templates from the earlier packages.
-- The individual earlier previews roll back; they do NOT prepare a persistent fixture.
-- Do not start worldserver with this incomplete package. Stop on errors.
START TRANSACTION;
SET @plr_cairne := (SELECT IF(COUNT(*)=1,MAX(entry),NULL) FROM creature_template WHERE name='Cairne Bloodhoof');
SET @plr_links_ok := (
 @plr_cairne IS NOT NULL
 AND (SELECT COUNT(*) FROM quest_template WHERE ID BETWEEN 91000 AND 91008 AND AllowableRaces=32)=9
 AND (SELECT COUNT(*) FROM quest_template_addon WHERE ID BETWEEN 91000 AND 91008)=9
 AND (SELECT COUNT(*) FROM creature_template WHERE
  (entry=91000 AND name='Elder Stonehoof') OR (entry=7875 AND name='Hadoken Swiftstrider')
  OR (entry=11823 AND name='Vark Battlescar') OR (entry=10428 AND name='Motega Firemane')
  OR (entry=3690 AND name='Kar Stormsinger'))=5
 AND (SELECT COUNT(*) FROM creature_template WHERE entry IN (@plr_cairne,91000,7875,11823,10428,3690) AND (npcflag & 2)=2)=6
 AND NOT EXISTS (SELECT 1 FROM creature_queststarter WHERE quest BETWEEN 91000 AND 91099)
 AND NOT EXISTS (SELECT 1 FROM creature_questender WHERE quest BETWEEN 91000 AND 91099)
 AND NOT EXISTS (SELECT 1 FROM conditions WHERE SourceTypeOrReferenceId=19 AND SourceEntry BETWEEN 91000 AND 91099)
 AND (SELECT COUNT(*) FROM quest_template WHERE ID=91003 AND RequiredNpcOrGo1=91002
  AND RequiredNpcOrGo2=91003 AND RequiredNpcOrGo3=91004
  AND RequiredNpcOrGoCount1=1 AND RequiredNpcOrGoCount2=1 AND RequiredNpcOrGoCount3=1)=1
 AND (SELECT COUNT(*) FROM quest_template_addon WHERE ID IN (91004,91005,91006,91007)
  AND PrevQuestID=0 AND ExclusiveGroup=0)=4
);
SELECT DATABASE() AS selected_schema,@plr_cairne AS cairne_entry,@plr_links_ok AS all_preconditions_passed;

-- Source 19: quest availability; core CanTakeQuest calls SatisfyQuestConditions.
-- ElseGroup 0: Q4 in progress (8) or complete (2) AND relevant objective == 1.
-- ElseGroup 1: Q4 already rewarded. Counters are zero-indexed.
INSERT INTO conditions
(SourceTypeOrReferenceId,SourceGroup,SourceEntry,SourceId,ElseGroup,ConditionTypeOrReference,
 ConditionTarget,ConditionValue1,ConditionValue2,ConditionValue3,NegativeCondition,Comment)
SELECT 19,0,v.quest,0,v.grp,v.typ,0,v.val1,v.val2,v.val3,0,v.comment
FROM (
 SELECT 91004 AS quest,0 AS grp,47 AS typ,91003 AS val1,10 AS val2,0 AS val3,'PLR Q5: Q4 active or complete' AS comment
 UNION ALL SELECT 91004,0,48,91003,0,1,'PLR Q5: Hadoken credit'
 UNION ALL SELECT 91004,1,8,91003,0,0,'PLR Q5: Q4 rewarded'
 UNION ALL SELECT 91005,0,47,91003,10,0,'PLR Q6: Q4 active or complete'
 UNION ALL SELECT 91005,0,48,91003,1,1,'PLR Q6: Vark credit'
 UNION ALL SELECT 91005,1,8,91003,0,0,'PLR Q6: Q4 rewarded'
 UNION ALL SELECT 91006,0,47,91003,10,0,'PLR Q7: Q4 active or complete'
 UNION ALL SELECT 91006,0,48,91003,2,1,'PLR Q7: Motega credit'
 UNION ALL SELECT 91006,1,8,91003,0,0,'PLR Q7: Q4 rewarded'
 UNION ALL SELECT 91007,0,8,91003,0,0,'PLR Q8: Q4 rewarded'
 UNION ALL SELECT 91007,0,8,91004,0,0,'PLR Q8: Q5 rewarded'
 UNION ALL SELECT 91007,0,8,91005,0,0,'PLR Q8: Q6 rewarded'
 UNION ALL SELECT 91007,0,8,91006,0,0,'PLR Q8: Q7 rewarded'
) v WHERE @plr_links_ok=1;
SELECT ROW_COUNT() AS conditions_expected_13;

INSERT INTO creature_queststarter (id,quest)
SELECT v.npc,v.quest FROM (
 SELECT @plr_cairne AS npc,91000 AS quest
 UNION ALL SELECT 91000,91001
 UNION ALL SELECT 91000,91002
 UNION ALL SELECT 91000,91003
 UNION ALL SELECT 7875,91004
 UNION ALL SELECT 11823,91005
 UNION ALL SELECT 10428,91006
 UNION ALL SELECT 7875,91007
 UNION ALL SELECT 11823,91007
 UNION ALL SELECT 10428,91007
 UNION ALL SELECT @plr_cairne,91008
) v WHERE @plr_links_ok=1;
SELECT ROW_COUNT() AS starters_expected_11;
INSERT INTO creature_questender (id,quest)
SELECT v.npc,v.quest FROM (
 SELECT 91000 AS npc,91000 AS quest
 UNION ALL SELECT 91000,91001
 UNION ALL SELECT 91000,91002
 UNION ALL SELECT 7875,91003
 UNION ALL SELECT 11823,91003
 UNION ALL SELECT 10428,91003
 UNION ALL SELECT 7875,91004
 UNION ALL SELECT 11823,91005
 UNION ALL SELECT 10428,91006
 UNION ALL SELECT @plr_cairne,91007
 UNION ALL SELECT 3690,91008
) v WHERE @plr_links_ok=1;
SELECT ROW_COUNT() AS enders_expected_11;
SELECT * FROM conditions WHERE SourceTypeOrReferenceId=19 AND SourceEntry BETWEEN 91000 AND 91008 ORDER BY SourceEntry,ElseGroup,ConditionTypeOrReference,ConditionValue1;
SELECT * FROM creature_queststarter WHERE quest BETWEEN 91000 AND 91008 ORDER BY quest,id;
SELECT * FROM creature_questender WHERE quest BETWEEN 91000 AND 91008 ORDER BY quest,id;
-- NPC flags must already support quest giving; do not change any existing NPC flags here.
-- UI visibility and actual accept/reward behavior require live gameplay testing on a copy.
ROLLBACK;
