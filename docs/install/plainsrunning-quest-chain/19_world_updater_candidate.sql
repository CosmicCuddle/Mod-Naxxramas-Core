-- The Rite of the Eternal Plains | CosmicCuddle
-- REVIEW CANDIDATE ONLY. DO NOT INSTALL OR COPY TO A LIVE UPDATER DIRECTORY.
-- Proposed final filename: data/sql/db-world/2026_12_15_00_plr_quest_chain.sql
-- Derived from synthetic-tested migration blob 7614a71ded0e4d215eb4516a9a51d25b5aa3bea3, run 49442427759.
-- Only intended schema name acore_world is accepted, including in isolated test containers.
-- Requires dedicated non-force batch client, strict reviewed schema/defaults, InnoDB,
-- no concurrent writers, no triggers on owned tables, verified pre-install backups.
-- Actual owner-world compatibility and native updater integration remain unproven.
-- No persistent DDL. Keep outside data/sql until approved promotion.
SET NAMES utf8mb4;
SET SESSION group_concat_max_len=1048576;
SET SESSION completion_type=0;
SET SESSION autocommit=1;
CREATE TEMPORARY TABLE plr_verify_guard (id INT NOT NULL PRIMARY KEY) ENGINE=InnoDB;
INSERT INTO plr_verify_guard VALUES (1);
SET @plr_schema_ok := (BINARY DATABASE() = BINARY 'acore_world'
 AND (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE()
  AND TABLE_NAME IN ('item_template','creature_loot_template','creature_template','creature_template_model','creature_equip_template','npc_text','gossip_menu','quest_template','quest_template_addon','quest_offer_reward','conditions','creature_queststarter','creature_questender','gossip_menu_option') AND ENGINE='InnoDB')=14
 AND (SELECT COUNT(DISTINCT TABLE_NAME) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE()
  AND TABLE_NAME IN ('item_template','creature_loot_template','creature_template','creature_template_model','creature_equip_template','npc_text','gossip_menu','quest_template','quest_template_addon','quest_offer_reward','conditions','creature_queststarter','creature_questender','gossip_menu_option') AND INDEX_NAME='PRIMARY')=14);
INSERT INTO plr_verify_guard SELECT 1 FROM DUAL WHERE COALESCE(@plr_schema_ok,0)<>1;
-- Check all referenced tables and reject visible triggers on owned tables before world DML.
-- Test operator must independently confirm trigger visibility/privileges and no hidden triggers.
SET @plr_environment_ok := ((SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME IN ('item_template','creature_loot_template','creature_template','creature_template_model','creature_equip_template','npc_text','gossip_menu','quest_template','quest_template_addon','quest_offer_reward','quest_request_items','creature_queststarter','creature_questender','conditions','gossip_menu_option','trainer_spell','creature_default_trainer','spell_ranks','playercreateinfo_spell_custom') AND ENGINE='InnoDB')=19 AND NOT EXISTS (SELECT 1 FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE() AND EVENT_OBJECT_TABLE IN ('item_template','creature_loot_template','creature_template','creature_template_model','creature_equip_template','npc_text','gossip_menu','quest_template','quest_template_addon','quest_offer_reward','creature_queststarter','creature_questender','conditions','gossip_menu_option','trainer_spell')));
INSERT INTO plr_verify_guard SELECT 1 FROM DUAL WHERE COALESCE(@plr_environment_ok,0)<>1;
SET @plr_cairne := (SELECT IF(COUNT(*)=1,MAX(entry),NULL) FROM creature_template WHERE name='Cairne Bloodhoof');
INSERT INTO plr_verify_guard SELECT 1 FROM DUAL WHERE COALESCE(@plr_cairne,0)<>3057
 OR (SELECT COUNT(*) FROM creature_template WHERE entry=2984 AND name='Seer Wiserunner' AND faction>0)<>1;
CREATE TEMPORARY TABLE plr_exp_item_template LIKE item_template;
CREATE TEMPORARY TABLE plr_exp_creature_loot_template LIKE creature_loot_template;
CREATE TEMPORARY TABLE plr_exp_creature_template LIKE creature_template;
CREATE TEMPORARY TABLE plr_exp_creature_template_model LIKE creature_template_model;
CREATE TEMPORARY TABLE plr_exp_creature_equip_template LIKE creature_equip_template;
CREATE TEMPORARY TABLE plr_exp_npc_text LIKE npc_text;
CREATE TEMPORARY TABLE plr_exp_gossip_menu LIKE gossip_menu;
CREATE TEMPORARY TABLE plr_exp_quest_template LIKE quest_template;
CREATE TEMPORARY TABLE plr_exp_quest_template_addon LIKE quest_template_addon;
CREATE TEMPORARY TABLE plr_exp_quest_offer_reward LIKE quest_offer_reward;
CREATE TEMPORARY TABLE plr_exp_conditions LIKE conditions;
CREATE TEMPORARY TABLE plr_exp_creature_queststarter LIKE creature_queststarter;
CREATE TEMPORARY TABLE plr_exp_creature_questender LIKE creature_questender;
CREATE TEMPORARY TABLE plr_exp_gossip_menu_option LIKE gossip_menu_option;
INSERT INTO plr_exp_item_template
(entry,`class`,subclass,name,displayid,Quality,BuyPrice,SellPrice,InventoryType,AllowableClass,AllowableRace,
 ItemLevel,RequiredLevel,stackable,bonding)
SELECT v.entry,v.itemclass,0,v.name,v.displayid,v.quality,0,v.sellprice,0,-1,-1,1,0,20,v.bonding
FROM (
    SELECT 91000 AS entry,12 AS itemclass,'Spiritroot' AS name,24690 AS displayid,1 AS quality,0 AS sellprice,4 AS bonding
    UNION ALL SELECT 91001,12,'Seer''s Bark',58200,1,0,4
    UNION ALL SELECT 91002,12,'Glasshide Scales',4433,1,0,4
    UNION ALL SELECT 91003,15,'Cracked Glasshide Scales',6629,0,250,0
) v ;

INSERT INTO plr_exp_creature_loot_template (Entry,Item,Reference,Chance,QuestRequired,LootMode,GroupId,MinCount,MaxCount,Comment)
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
) v ;

INSERT INTO plr_exp_creature_template
(entry,name,subname,gossip_menu_id,minlevel,maxlevel,faction,npcflag,`rank`,unit_class,unit_flags,type,
 MovementType,BaseAttackTime,RangeAttackTime,ExperienceModifier)
SELECT 91000,'Elder Stonehoof','Keeper of the Plains',31000,60,60,faction,3,0,1,770,7,0,2000,2000,0
FROM creature_template WHERE entry=2984;

INSERT INTO plr_exp_creature_template
(entry,name,minlevel,maxlevel,faction,npcflag,unit_class,unit_flags,type,MovementType,ExperienceModifier)
SELECT v.entry,v.name,1,1,c.faction,0,1,33555202,7,0,0
FROM creature_template c CROSS JOIN (
 SELECT 91001 AS entry,'Witness ancestral ceremony' AS name
 UNION ALL SELECT 91002,'Hear Hadoken''s wisdom'
 UNION ALL SELECT 91003,'Hear Vark''s wisdom'
 UNION ALL SELECT 91004,'Hear Motega''s wisdom'
 UNION ALL SELECT 91005,'Hear Hamuul''s wisdom'
 UNION ALL SELECT 91006,'Hear Cairne''s wisdom'
) v WHERE c.entry=2984;

INSERT INTO plr_exp_creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability)
SELECT entry,0,3815,1,1 FROM plr_exp_creature_template WHERE entry BETWEEN 91000 AND 91006;

INSERT INTO plr_exp_creature_equip_template (CreatureID,ID,ItemID1,ItemID2,ItemID3)
SELECT 91000,1,2495,0,0 FROM DUAL ;

INSERT INTO plr_exp_npc_text (ID,text0_0,text0_1,Probability0)
SELECT 91000,'May the Earth Mother guide your journeys, young one. Remember that wherever your travels take you, the wisdom of our ancestors is never far from you.',
'May the Earth Mother guide your journeys, young one. Remember that wherever your travels take you, the wisdom of our ancestors is never far from you.',1
FROM DUAL ;

INSERT INTO plr_exp_gossip_menu (MenuID,TextID) SELECT 31000,91000 FROM DUAL ;

INSERT INTO plr_exp_quest_template (ID,QuestType,QuestLevel,MinLevel,AllowableRaces,RewardXPDifficulty,RewardMoney,RewardMoneyDifficulty,Flags,RewardFactionID1,RewardFactionOverride1,LogTitle,LogDescription,QuestDescription,RequiredNpcOrGo1,RequiredNpcOrGo2,RequiredNpcOrGo3,RequiredNpcOrGoCount1,RequiredNpcOrGoCount2,RequiredNpcOrGoCount3,ObjectiveText1,ObjectiveText2,ObjectiveText3,RequiredItemId1,RequiredItemId2,RequiredItemId3,RequiredItemId4,RequiredItemCount1,RequiredItemCount2,RequiredItemCount3,RequiredItemCount4)
SELECT v.ID,v.QuestType,v.QuestLevel,v.MinLevel,v.AllowableRaces,v.RewardXPDifficulty,v.RewardMoney,v.RewardMoneyDifficulty,v.Flags,v.RewardFactionID1,v.RewardFactionOverride1,v.LogTitle,v.LogDescription,v.QuestDescription,v.RequiredNpcOrGo1,v.RequiredNpcOrGo2,v.RequiredNpcOrGo3,v.RequiredNpcOrGoCount1,v.RequiredNpcOrGoCount2,v.RequiredNpcOrGoCount3,v.ObjectiveText1,v.ObjectiveText2,v.ObjectiveText3,v.RequiredItemId1,v.RequiredItemId2,v.RequiredItemId3,v.RequiredItemId4,v.RequiredItemCount1,v.RequiredItemCount2,v.RequiredItemCount3,v.RequiredItemCount4 FROM (
 SELECT 91000 AS ID, 2 AS QuestType, 39 AS QuestLevel, 39 AS MinLevel, 32 AS AllowableRaces, 1 AS RewardXPDifficulty, 0 AS RewardMoney, 0 AS RewardMoneyDifficulty, 256 AS Flags, 81 AS RewardFactionID1, 1000 AS RewardFactionOverride1, 'A Rite of Passage' AS LogTitle, 'Speak with Elder Stonehoof near the sacred fire in Bloodhoof Village, south of Thunder Bluff.' AS LogDescription, 'Before our people settled here in Mulgore and raised the great city of Thunder Bluff, the Shu’halo wandered the plains. We followed the herds, lived by the seasons and entrusted our journeys to the Earth Mother.$B$BThough we now have a home of our own, we must never forget the ways of those who came before us. It is time that you undertake one of our oldest rites, $N.$B$BTravel south from Thunder Bluff to Bloodhoof Village. There you will find Elder Stonehoof, a keeper of our people’s traditions, near the village’s sacred fire. Speak with him, and listen well to what he has to tell you.' AS QuestDescription, 0 AS RequiredNpcOrGo1, 0 AS RequiredNpcOrGo2, 0 AS RequiredNpcOrGo3, 0 AS RequiredNpcOrGoCount1, 0 AS RequiredNpcOrGoCount2, 0 AS RequiredNpcOrGoCount3, '' AS ObjectiveText1, '' AS ObjectiveText2, '' AS ObjectiveText3, 0 AS RequiredItemId1, 0 AS RequiredItemId2, 0 AS RequiredItemId3, 0 AS RequiredItemId4, 0 AS RequiredItemCount1, 0 AS RequiredItemCount2, 0 AS RequiredItemCount3, 0 AS RequiredItemCount4
 UNION ALL SELECT 91001, 2, 41, 39, 32, 1, 0, 0, 256, 81, 2500, 'Preparations for the Rite', 'Bring 3 Purple Lotus, 7 Long Elegant Feathers, 4 Spiritroot and 12 Seer’s Bark to Elder Stonehoof in Bloodhoof Village. Purple Lotus and feathers may be obtained from other travellers. Spiritroot: Grimtotem Naturalists or Woodpaw Mystics, Feralas. Seer’s Bark: Skullsplitter Mystics or Witch Doctors, Stranglethorn Vale.', 'To honour our ancestors, we must prepare offerings for the sacred fire, $N. I require four things.$B$BPurple Lotus grows amongst the old ruins. You may find it at the Ruins of Isildien in the High Wilderness of Feralas, or amongst the troll ruins of Stranglethorn Vale. If you do not gather herbs, seek the aid of a herbalist or purchase the blossoms from another traveller.$B$BIn the High Wilderness, south of the main road through Feralas, hunt the Frayfeather Hippogryphs for their Long Elegant Feathers. The Grimtotem Naturalists in the Grimtotem camps and Woodpaw Mystics in the gnoll camps south of Camp Mojache carry Spiritroot.$B$BIn Stranglethorn Vale, seek the Skullsplitter trolls at their ruins east of the main road, near Zul’Mamwe. Their Mystics and Witch Doctors carry Seer’s Bark.$B$BBring these offerings to me by the sacred fire in Bloodhoof Village. We shall use them to remember those who walked this world before us.', 0, 0, 0, 0, 0, 0, '', '', '', 8831, 4589, 91000, 91001, 3, 7, 4, 12
 UNION ALL SELECT 91002, 2, 41, 39, 32, 1, 0, 0, 256, 81, 1000, 'Voices Within the Smoke', 'Witness Elder Stonehoof’s ceremony beside the sacred fire in Bloodhoof Village, then speak with him again.', 'The offerings are ready, $N. Sit with me beside the sacred fire, and together we shall remember the journeys of our ancestors. Speak with me when you are ready to begin.', 91001, 0, 0, 1, 0, 0, 'Witness ancestral ceremony', '', '', 0, 0, 0, 0, 0, 0, 0, 0
 UNION ALL SELECT 91003, 2, 41, 40, 32, 1, 0, 0, 256, 81, 2500, 'Beyond the Sacred Plains', 'Speak with Hadoken Swiftstrider in Camp Mojache, Vark Battlescar in Shadowprey Village and Motega Firemane at Whitereach Post. Hear each elder’s wisdom. Return to any one of them after speaking to all three.', 'Our people have made homes far beyond the plains of Mulgore, $N. Those who dwell in these lands carry with them the wisdom of our ancestors. I would have you seek three of them and hear what they have to share.$B$BFind Hadoken Swiftstrider at Camp Mojache, on the road through eastern Feralas; Vark Battlescar in Shadowprey Village, upon the southwestern coast of Desolace; and Motega Firemane at Whitereach Post, along the road through the western reaches of Thousand Needles.$B$BSpeak with each of them of your pilgrimage. When you have heard their words, offer them whatever aid they may ask of you. Return to any of the three when you have spoken with them all.', 91002, 91003, 91004, 1, 1, 1, 'Hear Hadoken’s wisdom', 'Hear Vark’s wisdom', 'Hear Motega’s wisdom', 0, 0, 0, 0, 0, 0, 0, 0
 UNION ALL SELECT 91004, 2, 42, 40, 32, 5, 0, 0, 256, 81, 2500, 'A Necessary Cull', 'Slay 12 Longtooth Runners in Feralas, in the forests and along the roads around Camp Mojache. Return to Hadoken Swiftstrider at Camp Mojache.', 'So, you have come seeking my blessing, $N. Before I offer it, there is a matter with which you could assist our people.$B$BThe Longtooth Runners have become a threat to our hunters and to those who travel the roads surrounding Camp Mojache. Seek them in the forests and along the roads west of our camp.$B$BThin their numbers and return to me. Remember that we hunt out of necessity, not cruelty.', 5286, 0, 0, 12, 0, 0, '', '', '', 0, 0, 0, 0, 0, 0, 0, 0
 UNION ALL SELECT 91005, 2, 41, 40, 32, 5, 0, 0, 256, 81, 2500, 'The Burden of Our Ancestors', 'Slay 12 Maraudine Stormers and 8 Maraudine Marauders in the Valley of Spears, north of Shadowprey Village in Desolace. Return to Vark Battlescar in Shadowprey Village.', 'You seek my blessing for your pilgrimage? Then there is something you must understand about these lands, $N. For generations, our people suffered at the hands of the centaur. Our tribes were scattered, our hunting grounds taken and countless lives lost.$B$BEven now, the Maraudine gather within the Valley of Spears, north of Shadowprey Village.$B$BTravel there and strike them down.$B$BDo this not out of vengeance, but in remembrance of those who endured such hardships so that we might live in peace.', 4658, 4659, 0, 12, 8, 0, '', '', '', 0, 0, 0, 0, 0, 0, 0, 0
 UNION ALL SELECT 91006, 2, 43, 40, 32, 5, 0, 0, 256, 81, 2500, 'Blessings of Tradition', 'Collect 10 Glasshide Scales from Glasshide Basilisks, Gazers or Petrifiers in Tanaris and return to Motega Firemane at Whitereach Post in Thousand Needles.', 'I would gladly offer my blessing to one who seeks to preserve the ways of our ancestors, $N. However, I am in need of materials for the preparation of our ceremonial ornaments.$B$BFollow the road through the Shimmering Flats and into the desert of Tanaris. There, upon the sands surrounding Gadgetzan, roam various kinds of basilisk collectively known as Glasshides. They are so named because of their almost reflective hide.$B$BTheir scales possess a brilliance that would serve our ceremonial ornaments well.$B$BBring me ten of these scales, and through your deeds you shall help preserve a small part of our people’s traditions.', 0, 0, 0, 0, 0, 0, '', '', '', 91002, 0, 0, 0, 10, 0, 0, 0
 UNION ALL SELECT 91007, 2, 43, 40, 32, 1, 0, 0, 256, 81, 2500, 'The Path of the Earth Mother', 'Speak with Hamuul Runetotem on the Elder Rise in Thunder Bluff, then speak with Cairne Bloodhoof on the High Rise. Hear the wisdom of both and return to Cairne.', 'You have received the blessings of those whom Elder Stonehoof sent you to seek, $N. You have heard their wisdom and honoured their words through your deeds.$B$BReturn now to Thunder Bluff. Seek Arch Druid Hamuul Runetotem upon the Elder Rise and speak with him of what you have learned. When he has shared his wisdom, seek Cairne Bloodhoof upon the High Rise. He will hear of your pilgrimage.$B$BMay the Earth Mother guide you home.', 91005, 91006, 0, 1, 1, 0, 'Hear Hamuul’s wisdom', 'Hear Cairne’s wisdom', '', 0, 0, 0, 0, 0, 0, 0, 0
 UNION ALL SELECT 91008, 2, 43, 40, 32, 1, 0, 0, 256, 81, 2500, 'A Rite Fulfilled', 'Speak with Kar Stormsinger in Bloodhoof Village.', 'You have received the blessings of our people, listened to the wisdom of our elders and walked the paths of those who came before us.$B$BIn doing so, you have honoured one of our people’s oldest traditions.$B$BYour journeys have strengthened both your body and spirit, preparing you for the many paths that lie ahead.$B$BSeek out Kar Stormsinger in Bloodhoof Village, to the south of Thunder Bluff. Tell him of your pilgrimage and the blessings you have received.$B$BMay the Earth Mother watch over you, $N, wherever your hooves may carry you.', 0, 0, 0, 0, 0, 0, '', '', '', 0, 0, 0, 0, 0, 0, 0, 0
) v ;

INSERT INTO plr_exp_quest_template_addon (ID,PrevQuestID,AllowableClasses,SpecialFlags)
SELECT v.ID,v.PrevQuestID,v.AllowableClasses,v.SpecialFlags FROM (
 SELECT 91000 AS ID, 0 AS PrevQuestID, 0 AS AllowableClasses, 320 AS SpecialFlags
 UNION ALL SELECT 91001, 91000, 0, 320
 UNION ALL SELECT 91002, 91001, 0, 320
 UNION ALL SELECT 91003, 91002, 0, 320
 UNION ALL SELECT 91004, 0, 0, 320
 UNION ALL SELECT 91005, 0, 0, 320
 UNION ALL SELECT 91006, 0, 0, 320
 UNION ALL SELECT 91007, 0, 0, 320
 UNION ALL SELECT 91008, 91007, 0, 320
) v ;

INSERT INTO plr_exp_quest_offer_reward (ID,RewardText)
SELECT v.ID,v.RewardText FROM (
 SELECT 91000 AS ID, 'Cairne has sent you to me, then, $N? Good. There are things of our people’s past that cannot be taught through words alone.$B$BYou have run upon these plains since your earliest days, as all our people do. Yet there is much to learn of the paths our ancestors walked, and of the traditions they have entrusted to us. We shall begin by honouring their memory.' AS RewardText
 UNION ALL SELECT 91001, 'These are fine offerings, $N. The earth provides much for those who know where to look.$B$BCome. We shall prepare the fire and offer our prayers to the ancestors.'
 UNION ALL SELECT 91002, 'What you have witnessed is but a part of our people’s story, $N. There are others who can share what they have learned from the lands beyond Mulgore.'
 UNION ALL SELECT 91003, 'You have heard the wisdom of those whom Elder Stonehoof sent you to seek. Remember their words, $N, and carry them with you wherever you travel.'
 UNION ALL SELECT 91004, 'You have shown that you understand the responsibilities we bear towards both our kin and the creatures of the wild. Go with my blessing, $N. May you always find balance between the needs of our people and the will of the Earth Mother.'
 UNION ALL SELECT 91005, 'Our ancestors endured much, yet their spirit remained unbroken. May you carry that same courage throughout your journeys. You have my blessing, $N. Honour those who came before us, and never forget the sacrifices upon which our homeland was founded.'
 UNION ALL SELECT 91006, 'These scales shall serve us well, $N. Our traditions endure because there are those willing to preserve them. You have my blessing. May the sacred flame of our ancestors continue to illuminate the path before you.'
 UNION ALL SELECT 91007, 'You have heard the wisdom of our elders and honoured it through your deeds, $N. You have done well. There is one final journey I would ask of you.'
 UNION ALL SELECT 91008, 'Word of your pilgrimage has reached me, $N.$B$BYou have walked the lands of our ancestors, earned the blessings of our people and honoured the traditions of the Shu’halo.$B$BYour journeys have strengthened both your body and spirit, and I see that you are ready to travel greater distances than before.$B$BSpeak with me when you are ready, and I shall share with you what I know of Plainsrunning.$B$BMay the Earth Mother guide your steps.'
) v ;

INSERT INTO plr_exp_conditions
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
) v ;

INSERT INTO plr_exp_creature_queststarter (id,quest)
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
) v ;

INSERT INTO plr_exp_creature_questender (id,quest)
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
) v ;

INSERT INTO plr_exp_npc_text (ID,text0_0,text0_1,Probability0)
SELECT v.ID,v.text0_0,v.text0_1,v.Probability0 FROM (
 SELECT 91010 AS ID, 'What brings you to Camp Mojache, $N?' AS text0_0, 'What brings you to Camp Mojache, $N?' AS text0_1, 1 AS Probability0
 UNION ALL SELECT 91011, 'The wilds sustain us, $N, yet our kin depend upon us for their safety.', 'The wilds sustain us, $N, yet our kin depend upon us for their safety.', 1
 UNION ALL SELECT 91012, 'Take only what is needed, and protect those who cannot protect themselves. There is a matter in which you could aid us.', 'Take only what is needed, and protect those who cannot protect themselves. There is a matter in which you could aid us.', 1
 UNION ALL SELECT 91020, 'What brings you to Shadowprey Village, $N?', 'What brings you to Shadowprey Village, $N?', 1
 UNION ALL SELECT 91021, 'Our people endured much before we found a home of our own.', 'Our people endured much before we found a home of our own.', 1
 UNION ALL SELECT 91022, 'Remember their courage, and stand firm when your kin are threatened. I have a task for you.', 'Remember their courage, and stand firm when your kin are threatened. I have a task for you.', 1
 UNION ALL SELECT 91030, 'What brings you to Whitereach Post, $N?', 'What brings you to Whitereach Post, $N?', 1
 UNION ALL SELECT 91031, 'The ways of our ancestors endure in the customs we preserve.', 'The ways of our ancestors endure in the customs we preserve.', 1
 UNION ALL SELECT 91032, 'Through deeds, $N. There is something I would ask of you.', 'Through deeds, $N. There is something I would ask of you.', 1
 UNION ALL SELECT 91040, 'What wisdom do you seek, $N?', 'What wisdom do you seek, $N?', 1
 UNION ALL SELECT 91041, 'I am glad to hear it, $N. Our elders keep alive the memory of our people. Tell me, what have you discovered upon your journey?', 'I am glad to hear it, $N. Our elders keep alive the memory of our people. Tell me, what have you discovered upon your journey?', 1
 UNION ALL SELECT 91042, 'A wise lesson. The hunter who takes more than is needed forgets the balance of the world. We are part of the Earth Mother’s creation, not its masters.', 'A wise lesson. The hunter who takes more than is needed forgets the balance of the world. We are part of the Earth Mother’s creation, not its masters.', 1
 UNION ALL SELECT 91043, 'Indeed. Her presence is not confined to these plains. In the forests of Feralas, the wastes of Desolace and the sands of Tanaris, her children find life and wisdom.', 'Indeed. Her presence is not confined to these plains. In the forests of Feralas, the wastes of Desolace and the sands of Tanaris, her children find life and wisdom.', 1
 UNION ALL SELECT 91044, 'We remember them not only through prayer and ceremony, but through the deeds we undertake each day. In doing so, we keep their wisdom alive.', 'We remember them not only through prayer and ceremony, but through the deeds we undertake each day. In doing so, we keep their wisdom alive.', 1
 UNION ALL SELECT 91045, 'Wisdom has no end, $N. Carry what you have learned with you always. Now speak with Cairne Bloodhoof upon the High Rise. He awaits word of your pilgrimage.', 'Wisdom has no end, $N. Carry what you have learned with you always. Now speak with Cairne Bloodhoof upon the High Rise. He awaits word of your pilgrimage.', 1
 UNION ALL SELECT 91050, 'Welcome home, $N. What news do you bring?', 'Welcome home, $N. What news do you bring?', 1
 UNION ALL SELECT 91051, 'Welcome home, $N. I have heard that you undertook the pilgrimage that Elder Stonehoof set before you. Tell me of the paths you have walked.', 'Welcome home, $N. I have heard that you undertook the pilgrimage that Elder Stonehoof set before you. Tell me of the paths you have walked.', 1
 UNION ALL SELECT 91052, 'For generations we wandered, following the herds and the turning of the seasons. Our home was wherever our kin gathered. Those days shaped the ways we hold dear.', 'For generations we wandered, following the herds and the turning of the seasons. Our home was wherever our kin gathered. Those days shaped the ways we hold dear.', 1
 UNION ALL SELECT 91053, 'Much was lost in those years, $N. We endured through the strength of our people and the help of our allies. The peace we have found here must never be taken for granted.', 'Much was lost in those years, $N. We endured through the strength of our people and the help of our allies. The peace we have found here must never be taken for granted.', 1
 UNION ALL SELECT 91054, 'Peace brings with it a responsibility. We must preserve the traditions of our ancestors, so that those who come after us may know who they are and where they came from.', 'Peace brings with it a responsibility. We must preserve the traditions of our ancestors, so that those who come after us may know who they are and where they came from.', 1
 UNION ALL SELECT 91055, 'Then you have understood the meaning of this rite. You are Shu’halo, a child of the Earth Mother and a keeper of our people’s heritage. May your journeys be long, your spirit unwavering and your heart forever guided by the wisdom of those who came before you.', 'Then you have understood the meaning of this rite. You are Shu’halo, a child of the Earth Mother and a keeper of our people’s heritage. May your journeys be long, your spirit unwavering and your heart forever guided by the wisdom of those who came before you.', 1
) v ;

INSERT INTO plr_exp_gossip_menu (MenuID,TextID)
SELECT v.MenuID,v.TextID FROM (
 SELECT 31010 AS MenuID, 91010 AS TextID
 UNION ALL SELECT 31011, 91011
 UNION ALL SELECT 31012, 91012
 UNION ALL SELECT 31020, 91020
 UNION ALL SELECT 31021, 91021
 UNION ALL SELECT 31022, 91022
 UNION ALL SELECT 31030, 91030
 UNION ALL SELECT 31031, 91031
 UNION ALL SELECT 31032, 91032
 UNION ALL SELECT 31040, 91040
 UNION ALL SELECT 31041, 91041
 UNION ALL SELECT 31042, 91042
 UNION ALL SELECT 31043, 91043
 UNION ALL SELECT 31044, 91044
 UNION ALL SELECT 31045, 91045
 UNION ALL SELECT 31050, 91050
 UNION ALL SELECT 31051, 91051
 UNION ALL SELECT 31052, 91052
 UNION ALL SELECT 31053, 91053
 UNION ALL SELECT 31054, 91054
 UNION ALL SELECT 31055, 91055
) v ;

INSERT INTO plr_exp_gossip_menu_option (MenuID,OptionID,OptionIcon,OptionText,OptionType,OptionNpcFlag,ActionMenuID)
SELECT v.MenuID,v.OptionID,v.OptionIcon,v.OptionText,v.OptionType,v.OptionNpcFlag,v.ActionMenuID FROM (
 SELECT 31010 AS MenuID, 90 AS OptionID, 0 AS OptionIcon, 'Elder Stonehoof sent me to hear your wisdom.' AS OptionText, 1 AS OptionType, 1 AS OptionNpcFlag, 31011 AS ActionMenuID
 UNION ALL SELECT 31011, 90, 0, 'How do we honour both?', 1, 1, 31012
 UNION ALL SELECT 31020, 90, 0, 'I seek the wisdom of our ancestors.', 1, 1, 31021
 UNION ALL SELECT 31021, 90, 0, 'What can I learn from their hardships?', 1, 1, 31022
 UNION ALL SELECT 31030, 90, 0, 'Elder Stonehoof has asked me to seek your guidance.', 1, 1, 31031
 UNION ALL SELECT 31031, 90, 0, 'How may I help preserve them?', 1, 1, 31032
 UNION ALL SELECT 31040, 90, 0, 'Elder Stonehoof has guided me on a pilgrimage.', 1, 1, 31041
 UNION ALL SELECT 31041, 90, 0, 'I have learned that we must protect our kin and take only what we need from the land.', 1, 1, 31042
 UNION ALL SELECT 31042, 90, 0, 'I have found the teachings of the Earth Mother in lands far beyond Mulgore.', 1, 1, 31043
 UNION ALL SELECT 31043, 90, 0, 'Elder Stonehoof helped me remember the journeys of our ancestors.', 1, 1, 31044
 UNION ALL SELECT 31044, 90, 0, 'What remains for me to learn?', 1, 1, 31045
 UNION ALL SELECT 31050, 90, 0, 'Hamuul Runetotem has sent me to speak with you.', 1, 1, 31051
 UNION ALL SELECT 31051, 90, 0, 'I have learned of our people’s lives before we settled in Mulgore.', 1, 1, 31052
 UNION ALL SELECT 31052, 90, 0, 'Vark Battlescar spoke of the hardships our people endured at the hands of the centaur.', 1, 1, 31053
 UNION ALL SELECT 31053, 90, 0, 'Why is it important that we undertake this pilgrimage?', 1, 1, 31054
 UNION ALL SELECT 31054, 90, 0, 'I will honour our traditions and carry their wisdom with me.', 1, 1, 31055
) v ;

INSERT INTO plr_exp_conditions (SourceTypeOrReferenceId,SourceGroup,SourceEntry,SourceId,ElseGroup,ConditionTypeOrReference,ConditionTarget,ConditionValue1,ConditionValue2,ConditionValue3,NegativeCondition,Comment)
SELECT v.SourceTypeOrReferenceId,v.SourceGroup,v.SourceEntry,v.SourceId,v.ElseGroup,v.ConditionTypeOrReference,v.ConditionTarget,v.ConditionValue1,v.ConditionValue2,v.ConditionValue3,v.NegativeCondition,v.Comment FROM (
 SELECT 15 AS SourceTypeOrReferenceId, 31010 AS SourceGroup, 90 AS SourceEntry, 0 AS SourceId, 0 AS ElseGroup, 9 AS ConditionTypeOrReference, 0 AS ConditionTarget, 91003 AS ConditionValue1, 0 AS ConditionValue2, 0 AS ConditionValue3, 0 AS NegativeCondition, 'PLR Hadoken: quest incomplete' AS Comment
 UNION ALL SELECT 15, 31010, 90, 0, 0, 48, 0, 91003, 0, 1, 1, 'PLR Hadoken: objective not credited'
 UNION ALL SELECT 15, 31011, 90, 0, 0, 9, 0, 91003, 0, 0, 0, 'PLR Hadoken: quest incomplete'
 UNION ALL SELECT 15, 31011, 90, 0, 0, 48, 0, 91003, 0, 1, 1, 'PLR Hadoken: objective not credited'
 UNION ALL SELECT 15, 31020, 90, 0, 0, 9, 0, 91003, 0, 0, 0, 'PLR Vark: quest incomplete'
 UNION ALL SELECT 15, 31020, 90, 0, 0, 48, 0, 91003, 1, 1, 1, 'PLR Vark: objective not credited'
 UNION ALL SELECT 15, 31021, 90, 0, 0, 9, 0, 91003, 0, 0, 0, 'PLR Vark: quest incomplete'
 UNION ALL SELECT 15, 31021, 90, 0, 0, 48, 0, 91003, 1, 1, 1, 'PLR Vark: objective not credited'
 UNION ALL SELECT 15, 31030, 90, 0, 0, 9, 0, 91003, 0, 0, 0, 'PLR Motega: quest incomplete'
 UNION ALL SELECT 15, 31030, 90, 0, 0, 48, 0, 91003, 2, 1, 1, 'PLR Motega: objective not credited'
 UNION ALL SELECT 15, 31031, 90, 0, 0, 9, 0, 91003, 0, 0, 0, 'PLR Motega: quest incomplete'
 UNION ALL SELECT 15, 31031, 90, 0, 0, 48, 0, 91003, 2, 1, 1, 'PLR Motega: objective not credited'
 UNION ALL SELECT 15, 31040, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Hamuul: quest incomplete'
 UNION ALL SELECT 15, 31040, 90, 0, 0, 48, 0, 91007, 0, 1, 1, 'PLR Hamuul: objective not credited'
 UNION ALL SELECT 15, 31041, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Hamuul: quest incomplete'
 UNION ALL SELECT 15, 31041, 90, 0, 0, 48, 0, 91007, 0, 1, 1, 'PLR Hamuul: objective not credited'
 UNION ALL SELECT 15, 31042, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Hamuul: quest incomplete'
 UNION ALL SELECT 15, 31042, 90, 0, 0, 48, 0, 91007, 0, 1, 1, 'PLR Hamuul: objective not credited'
 UNION ALL SELECT 15, 31043, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Hamuul: quest incomplete'
 UNION ALL SELECT 15, 31043, 90, 0, 0, 48, 0, 91007, 0, 1, 1, 'PLR Hamuul: objective not credited'
 UNION ALL SELECT 15, 31044, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Hamuul: quest incomplete'
 UNION ALL SELECT 15, 31044, 90, 0, 0, 48, 0, 91007, 0, 1, 1, 'PLR Hamuul: objective not credited'
 UNION ALL SELECT 15, 31050, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Cairne: quest incomplete'
 UNION ALL SELECT 15, 31050, 90, 0, 0, 48, 0, 91007, 1, 1, 1, 'PLR Cairne: objective not credited'
 UNION ALL SELECT 15, 31050, 90, 0, 0, 48, 0, 91007, 0, 1, 0, 'PLR Cairne: Hamuul credit first'
 UNION ALL SELECT 15, 31051, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Cairne: quest incomplete'
 UNION ALL SELECT 15, 31051, 90, 0, 0, 48, 0, 91007, 1, 1, 1, 'PLR Cairne: objective not credited'
 UNION ALL SELECT 15, 31051, 90, 0, 0, 48, 0, 91007, 0, 1, 0, 'PLR Cairne: Hamuul credit first'
 UNION ALL SELECT 15, 31052, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Cairne: quest incomplete'
 UNION ALL SELECT 15, 31052, 90, 0, 0, 48, 0, 91007, 1, 1, 1, 'PLR Cairne: objective not credited'
 UNION ALL SELECT 15, 31052, 90, 0, 0, 48, 0, 91007, 0, 1, 0, 'PLR Cairne: Hamuul credit first'
 UNION ALL SELECT 15, 31053, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Cairne: quest incomplete'
 UNION ALL SELECT 15, 31053, 90, 0, 0, 48, 0, 91007, 1, 1, 1, 'PLR Cairne: objective not credited'
 UNION ALL SELECT 15, 31053, 90, 0, 0, 48, 0, 91007, 0, 1, 0, 'PLR Cairne: Hamuul credit first'
 UNION ALL SELECT 15, 31054, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Cairne: quest incomplete'
 UNION ALL SELECT 15, 31054, 90, 0, 0, 48, 0, 91007, 1, 1, 1, 'PLR Cairne: objective not credited'
 UNION ALL SELECT 15, 31054, 90, 0, 0, 48, 0, 91007, 0, 1, 0, 'PLR Cairne: Hamuul credit first'
) v ;

INSERT INTO plr_exp_gossip_menu_option (MenuID,OptionID,OptionIcon,OptionText,OptionType,OptionNpcFlag,ActionMenuID)
SELECT 31000,1,0,'I am ready to begin the ceremony.',1,1,0 FROM DUAL ;

INSERT INTO plr_exp_conditions
(SourceTypeOrReferenceId,SourceGroup,SourceEntry,SourceId,ElseGroup,ConditionTypeOrReference,ConditionTarget,ConditionValue1,ConditionValue2,ConditionValue3,NegativeCondition,Comment)
SELECT 15,31000,1,0,0,9,0,91002,0,0,0,'PLR Q3 active and incomplete' FROM DUAL 
UNION ALL SELECT 15,31000,1,0,0,48,0,91002,0,1,1,'PLR Q3 not yet credited' FROM DUAL ;

CREATE TEMPORARY TABLE plr_exp_gossip_menu_option_src LIKE gossip_menu_option;
INSERT INTO plr_exp_gossip_menu_option_src SELECT * FROM plr_exp_gossip_menu_option;

INSERT INTO plr_exp_gossip_menu_option
(MenuID,OptionID,OptionIcon,OptionText,OptionBroadcastTextID,OptionType,OptionNpcFlag,ActionMenuID,ActionPoiID,BoxCoded,BoxMoney,BoxText,BoxBroadcastTextID,VerifiedBuild)
SELECT m.base,o.OptionID,o.OptionIcon,o.OptionText,o.OptionBroadcastTextID,o.OptionType,o.OptionNpcFlag,o.ActionMenuID,o.ActionPoiID,o.BoxCoded,o.BoxMoney,o.BoxText,o.BoxBroadcastTextID,o.VerifiedBuild
FROM plr_exp_gossip_menu_option_src o JOIN (
 SELECT 31010 AS custom_menu,6228 AS base UNION ALL SELECT 31040,1629 UNION ALL SELECT 31050,5851
) m ON o.MenuID=m.custom_menu WHERE o.OptionID=90;

CREATE TEMPORARY TABLE plr_exp_conditions_src LIKE conditions;
INSERT INTO plr_exp_conditions_src SELECT * FROM plr_exp_conditions;

INSERT INTO plr_exp_conditions (SourceTypeOrReferenceId,SourceGroup,SourceEntry,SourceId,ElseGroup,ConditionTypeOrReference,ConditionTarget,ConditionValue1,ConditionValue2,ConditionValue3,NegativeCondition,ErrorType,ErrorTextId,ScriptName,Comment)
SELECT c.SourceTypeOrReferenceId,m.base,c.SourceEntry,c.SourceId,c.ElseGroup,c.ConditionTypeOrReference,c.ConditionTarget,c.ConditionValue1,c.ConditionValue2,c.ConditionValue3,c.NegativeCondition,c.ErrorType,c.ErrorTextId,c.ScriptName,c.Comment
FROM plr_exp_conditions_src c JOIN (
 SELECT 31010 AS custom_menu,6228 AS base UNION ALL SELECT 31040,1629 UNION ALL SELECT 31050,5851
) m ON c.SourceGroup=m.custom_menu WHERE c.SourceTypeOrReferenceId=15 AND c.SourceEntry=90;
CREATE TEMPORARY TABLE plr_verify_results (scope VARCHAR(64) NOT NULL PRIMARY KEY, expected_rows INT, generated_rows INT, installed_rows INT, exact_matches INT) ENGINE=InnoDB;


START TRANSACTION;
-- item_template: scope count plus exact expected rows, including defaults.
SET @plr_table := 'item_template';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_item_template);
SET @plr_installed := (SELECT COUNT(*) FROM item_template WHERE entry BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_item_template e WHERE EXISTS (SELECT 1 FROM item_template a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('item_template',4,@plr_generated,@plr_installed,@plr_matches);

-- creature_loot_template: scope count plus exact expected rows, including defaults.
SET @plr_table := 'creature_loot_template';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_creature_loot_template);
SET @plr_installed := (SELECT COUNT(*) FROM creature_loot_template WHERE Item BETWEEN 91000 AND 91003);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_creature_loot_template e WHERE EXISTS (SELECT 1 FROM creature_loot_template a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('creature_loot_template',10,@plr_generated,@plr_installed,@plr_matches);

-- creature_template: scope count plus exact expected rows, including defaults.
SET @plr_table := 'creature_template';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_creature_template);
SET @plr_installed := (SELECT COUNT(*) FROM creature_template WHERE entry BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_creature_template e WHERE EXISTS (SELECT 1 FROM creature_template a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('creature_template',7,@plr_generated,@plr_installed,@plr_matches);

-- creature_template_model: scope count plus exact expected rows, including defaults.
SET @plr_table := 'creature_template_model';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_creature_template_model);
SET @plr_installed := (SELECT COUNT(*) FROM creature_template_model WHERE CreatureID BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_creature_template_model e WHERE EXISTS (SELECT 1 FROM creature_template_model a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('creature_template_model',7,@plr_generated,@plr_installed,@plr_matches);

-- creature_equip_template: scope count plus exact expected rows, including defaults.
SET @plr_table := 'creature_equip_template';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_creature_equip_template);
SET @plr_installed := (SELECT COUNT(*) FROM creature_equip_template WHERE CreatureID BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_creature_equip_template e WHERE EXISTS (SELECT 1 FROM creature_equip_template a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('creature_equip_template',1,@plr_generated,@plr_installed,@plr_matches);

-- npc_text: scope count plus exact expected rows, including defaults.
SET @plr_table := 'npc_text';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_npc_text);
SET @plr_installed := (SELECT COUNT(*) FROM npc_text WHERE ID BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_npc_text e WHERE EXISTS (SELECT 1 FROM npc_text a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('npc_text',22,@plr_generated,@plr_installed,@plr_matches);

-- gossip_menu: scope count plus exact expected rows, including defaults.
SET @plr_table := 'gossip_menu';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_gossip_menu);
SET @plr_installed := (SELECT COUNT(*) FROM gossip_menu WHERE (MenuID BETWEEN 31000 AND 31099 OR TextID BETWEEN 91000 AND 91099));
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_gossip_menu e WHERE EXISTS (SELECT 1 FROM gossip_menu a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('gossip_menu',22,@plr_generated,@plr_installed,@plr_matches);

-- quest_template: scope count plus exact expected rows, including defaults.
SET @plr_table := 'quest_template';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_quest_template);
SET @plr_installed := (SELECT COUNT(*) FROM quest_template WHERE ID BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_quest_template e WHERE EXISTS (SELECT 1 FROM quest_template a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('quest_template',9,@plr_generated,@plr_installed,@plr_matches);

-- quest_template_addon: scope count plus exact expected rows, including defaults.
SET @plr_table := 'quest_template_addon';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_quest_template_addon);
SET @plr_installed := (SELECT COUNT(*) FROM quest_template_addon WHERE ID BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_quest_template_addon e WHERE EXISTS (SELECT 1 FROM quest_template_addon a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('quest_template_addon',9,@plr_generated,@plr_installed,@plr_matches);

-- quest_offer_reward: scope count plus exact expected rows, including defaults.
SET @plr_table := 'quest_offer_reward';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_quest_offer_reward);
SET @plr_installed := (SELECT COUNT(*) FROM quest_offer_reward WHERE ID BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_quest_offer_reward e WHERE EXISTS (SELECT 1 FROM quest_offer_reward a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('quest_offer_reward',9,@plr_generated,@plr_installed,@plr_matches);

-- conditions: scope count plus exact expected rows, including defaults.
SET @plr_table := 'conditions';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_conditions);
SET @plr_installed := (SELECT COUNT(*) FROM conditions WHERE ((SourceTypeOrReferenceId=19 AND SourceEntry BETWEEN 91000 AND 91099) OR (SourceTypeOrReferenceId=15 AND (SourceGroup BETWEEN 31000 AND 31099 OR (SourceGroup IN (5851,1629,6228) AND SourceEntry=90)))));
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_conditions e WHERE EXISTS (SELECT 1 FROM conditions a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('conditions',59,@plr_generated,@plr_installed,@plr_matches);

-- creature_queststarter: scope count plus exact expected rows, including defaults.
SET @plr_table := 'creature_queststarter';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_creature_queststarter);
SET @plr_installed := (SELECT COUNT(*) FROM creature_queststarter WHERE quest BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_creature_queststarter e WHERE EXISTS (SELECT 1 FROM creature_queststarter a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('creature_queststarter',11,@plr_generated,@plr_installed,@plr_matches);

-- creature_questender: scope count plus exact expected rows, including defaults.
SET @plr_table := 'creature_questender';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_creature_questender);
SET @plr_installed := (SELECT COUNT(*) FROM creature_questender WHERE quest BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_creature_questender e WHERE EXISTS (SELECT 1 FROM creature_questender a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('creature_questender',11,@plr_generated,@plr_installed,@plr_matches);

-- gossip_menu_option: scope count plus exact expected rows, including defaults.
SET @plr_table := 'gossip_menu_option';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_gossip_menu_option);
SET @plr_installed := (SELECT COUNT(*) FROM gossip_menu_option WHERE (MenuID BETWEEN 31000 AND 31099 OR (MenuID IN (5851,1629,6228) AND OptionID=90)));
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_gossip_menu_option e WHERE EXISTS (SELECT 1 FROM gossip_menu_option a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('gossip_menu_option',20,@plr_generated,@plr_installed,@plr_matches);


-- Preserve dependencies not owned by the migration; no mutation.
SET @plr_external_ok := (
 (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE()
  AND TABLE_NAME IN ('item_template','creature_loot_template','creature_template','creature_template_model','creature_equip_template','npc_text','gossip_menu','quest_template','quest_template_addon','quest_offer_reward','quest_request_items','creature_queststarter','creature_questender','conditions','gossip_menu_option','trainer_spell','creature_default_trainer','spell_ranks','playercreateinfo_spell_custom') AND ENGINE='InnoDB')=19
 AND (SELECT COUNT(*) FROM item_template WHERE (entry=13464 AND displayid=24690) OR (entry=45197 AND displayid=58200) OR (entry=4092 AND displayid=4433) OR (entry=3168 AND displayid=6629))=4
 AND (SELECT COUNT(*) FROM item_template WHERE entry IN (8831,4589))=2
 AND (SELECT COUNT(*) FROM item_template WHERE entry=2495 AND displayid=7310)=1
 AND (SELECT COUNT(*) FROM creature_template_model WHERE CreatureID=2984 AND CreatureDisplayID=3815)=1
 AND (SELECT COUNT(*) FROM creature_template WHERE
 (entry=7726 AND name='Grimtotem Naturalist' AND lootid=7726) OR (entry=5254 AND name='Woodpaw Mystic' AND lootid=5254)
 OR (entry=780 AND name='Skullsplitter Mystic' AND lootid=780) OR (entry=670 AND name='Skullsplitter Witch Doctor' AND lootid=670)
 OR (entry=5419 AND name='Glasshide Basilisk' AND lootid=5419) OR (entry=5420 AND name='Glasshide Gazer' AND lootid=5420)
 OR (entry=5421 AND name='Glasshide Petrifier' AND lootid=5421))=7
 AND (SELECT COUNT(*) FROM creature_template WHERE lootid IN (7726,5254,780,670,5419,5420,5421))=7
 AND (SELECT COUNT(DISTINCT Entry) FROM creature_loot_template WHERE Entry IN (7726,5254,780,670,5419,5420,5421))=7
 AND NOT EXISTS (SELECT 1 FROM creature_loot_template WHERE Entry IN (5419,5420,5421) AND GroupId=1 AND Item NOT IN (91002,91003))
 AND (SELECT COUNT(*) FROM creature_template WHERE (entry=5286 AND name='Longtooth Runner') OR (entry=4658 AND name='Maraudine Stormer') OR (entry=4659 AND name='Maraudine Marauder'))=3
 AND (SELECT COUNT(*) FROM creature_template WHERE
 (entry=3057 AND name='Cairne Bloodhoof' AND gossip_menu_id=5851 AND npcflag=3 AND ScriptName='npc_cairne_bloodhoof')
 OR (entry=5769 AND name='Arch Druid Hamuul Runetotem' AND gossip_menu_id=1629 AND npcflag=3 AND ScriptName='' AND AIName='')
 OR (entry=7875 AND name='Hadoken Swiftstrider' AND gossip_menu_id=6228 AND npcflag=3 AND ScriptName='' AND AIName='')
 OR (entry=3690 AND name='Kar Stormsinger' AND (npcflag&2)=2))=4
 AND (SELECT COUNT(*) FROM creature_template WHERE gossip_menu_id IN (5851,1629,6228))=3
 AND NOT EXISTS (SELECT 1 FROM creature_template WHERE gossip_menu_id BETWEEN 31000 AND 31099 AND NOT ((entry=91000 AND gossip_menu_id=31000) OR (entry=11823 AND gossip_menu_id=31020) OR (entry=10428 AND gossip_menu_id=31030)))
 AND (SELECT COUNT(*) FROM gossip_menu WHERE MenuID IN (5851,1629,6228))=3
 AND NOT EXISTS (SELECT 1 FROM gossip_menu_option WHERE MenuID IN (1629,6228) AND OptionID<>90)
 AND (SELECT COUNT(*) FROM gossip_menu_option WHERE MenuID=5851 AND OptionID=0 AND ActionMenuID=5852)=1
 AND NOT EXISTS (SELECT 1 FROM conditions WHERE SourceTypeOrReferenceId=14 AND SourceGroup BETWEEN 31000 AND 31099)
 AND NOT EXISTS (SELECT 1 FROM quest_request_items WHERE ID BETWEEN 91000 AND 91099)
 AND (SELECT COUNT(*) FROM trainer_spell WHERE SpellId IN (90067,90068,90069))=1
 AND (SELECT COUNT(*) FROM creature_default_trainer WHERE TrainerId=37)=5
 AND (SELECT COUNT(*) FROM creature_default_trainer WHERE TrainerId=37 AND CreatureId IN (3690,4732,4752,4773,7953))=5
 AND (SELECT COUNT(*) FROM creature_default_trainer WHERE CreatureId=3690)=1
 AND (SELECT COUNT(*) FROM spell_ranks WHERE first_spell_id IN (90067,90068,90069) OR spell_id IN (90067,90068,90069))=2
 AND (SELECT COUNT(*) FROM spell_ranks WHERE first_spell_id=90067 AND ((spell_id=90067 AND `rank`=1) OR (spell_id=90068 AND `rank`=2)))=2
 AND (SELECT COUNT(*) FROM playercreateinfo_spell_custom WHERE Spell IN (90067,90068,90069))=1
 AND (SELECT COUNT(*) FROM playercreateinfo_spell_custom WHERE Spell=90067 AND racemask=32 AND classmask=0)=1);

SET @plr_generated_ok := (SELECT COUNT(*) FROM plr_verify_results WHERE expected_rows=generated_rows)=14;
SET @plr_owned_exact := (SELECT COUNT(*) FROM plr_verify_results WHERE expected_rows=generated_rows AND expected_rows=installed_rows AND expected_rows=exact_matches)=14;
SET @plr_owned_empty := (SELECT COUNT(*) FROM plr_verify_results WHERE installed_rows=0)=14;
SET @plr_npc_before := (SELECT COUNT(*) FROM creature_template WHERE entry IN (11823,10428) AND ((entry=11823 AND name='Vark Battlescar') OR (entry=10428 AND name='Motega Firemane')) AND npcflag=2 AND gossip_menu_id=0 AND ScriptName='' AND AIName='')=2;
SET @plr_npc_after := (SELECT COUNT(*) FROM creature_template WHERE ((entry=11823 AND name='Vark Battlescar' AND gossip_menu_id=31020) OR (entry=10428 AND name='Motega Firemane' AND gossip_menu_id=31030)) AND npcflag=3 AND ScriptName='' AND AIName='')=2;
SET @plr_price := (SELECT MoneyCost FROM trainer_spell WHERE TrainerId=37 AND SpellId=90068 AND ReqSkillLine=0 AND ReqSkillRank=0 AND ReqAbility1=90067 AND ReqAbility2=0 AND ReqAbility3=0 AND ReqLevel=40 AND VerifiedBuild=0);

SET @plr_mode := CASE WHEN @plr_external_ok=1 AND @plr_generated_ok=1 AND @plr_owned_exact=1 AND @plr_npc_after=1 AND @plr_price=150000 THEN 'REPLAY'
 WHEN @plr_external_ok=1 AND @plr_generated_ok=1 AND @plr_owned_empty=1 AND @plr_npc_before=1 AND @plr_price=1000000 THEN 'INSTALL'
 ELSE 'REFUSE' END;
SELECT @plr_mode AS plr_mode;
-- Refuse before world mutations; duplicate sentinel causes nonzero client exit.
INSERT INTO plr_verify_guard SELECT 1 FROM DUAL WHERE @plr_mode='REFUSE';
SET @plr_batch_ok := IF(@plr_mode='INSTALL',1,0);
SET @plr_world_affected := 0;
SET @plr_assets_ok := (@plr_batch_ok=1 AND (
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
));
SELECT DATABASE() AS selected_schema, @plr_assets_ok AS all_preconditions_passed;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_assets_ok=1,1,0);

INSERT INTO item_template
(entry,`class`,subclass,name,displayid,Quality,BuyPrice,SellPrice,InventoryType,AllowableClass,AllowableRace,
 ItemLevel,RequiredLevel,stackable,bonding)
SELECT v.entry,v.itemclass,0,v.name,v.displayid,v.quality,0,v.sellprice,0,-1,-1,1,0,20,v.bonding
FROM (
    SELECT 91000 AS entry,12 AS itemclass,'Spiritroot' AS name,24690 AS displayid,1 AS quality,0 AS sellprice,4 AS bonding
    UNION ALL SELECT 91001,12,'Seer''s Bark',58200,1,0,4
    UNION ALL SELECT 91002,12,'Glasshide Scales',4433,1,0,4
    UNION ALL SELECT 91003,15,'Cracked Glasshide Scales',6629,0,250,0
) v WHERE @plr_assets_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS inserted_item_rows_expected_4;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=4,1,0);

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
) v WHERE @plr_assets_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS inserted_loot_rows_expected_10;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=10,1,0);
SELECT entry,name,displayid,Quality,SellPrice,stackable,bonding FROM item_template WHERE entry BETWEEN 91000 AND 91003 ORDER BY entry;
SELECT Entry,Item,Chance,QuestRequired,GroupId,MinCount,MaxCount FROM creature_loot_template
WHERE Item BETWEEN 91000 AND 91003 ORDER BY Entry,Item;
-- No persistent writes: do not replace with COMMIT.


-- ===== 02_elder_and_credit_preview.sql | blob ee6220088ce97c0213c272feb202a00f33c48aff =====
-- The Rite of the Eternal Plains | CosmicCuddle | planner v1.5 pp. 19,22
-- DEVELOPMENT PREVIEW ONLY. Disposable world copy; all tables must be InnoDB.
-- Single session, no concurrent writers; stop on errors. No spawn or quest relations.
SET @plr_npc_ok := (@plr_batch_ok=1 AND (
  NOT EXISTS (SELECT 1 FROM creature_template WHERE entry BETWEEN 91000 AND 91099)
  AND NOT EXISTS (SELECT 1 FROM creature_template_model WHERE CreatureID BETWEEN 91000 AND 91099)
  AND NOT EXISTS (SELECT 1 FROM creature_equip_template WHERE CreatureID BETWEEN 91000 AND 91099)
  AND NOT EXISTS (SELECT 1 FROM npc_text WHERE ID BETWEEN 91000 AND 91099)
  AND NOT EXISTS (SELECT 1 FROM gossip_menu WHERE MenuID BETWEEN 31000 AND 31099 OR TextID BETWEEN 91000 AND 91099)
  AND NOT EXISTS (SELECT 1 FROM gossip_menu_option WHERE MenuID BETWEEN 31000 AND 31099)
  AND (SELECT COUNT(*) FROM creature_template WHERE entry=2984 AND name='Seer Wiserunner' AND faction>0)=1
  AND (SELECT COUNT(*) FROM creature_template_model WHERE CreatureID=2984 AND CreatureDisplayID=3815)=1
  AND (SELECT COUNT(*) FROM item_template WHERE entry=2495 AND displayid=7310)=1
));
SELECT DATABASE() AS selected_schema,@plr_npc_ok AS all_preconditions_passed;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_npc_ok=1,1,0);
-- Provisional faction from local Seer Wiserunner, verify Horde reaction before release.
-- 770 = non-attackable + immune to PC/NPC; selectable. No script until ceremony implementation.
INSERT INTO creature_template
(entry,name,subname,gossip_menu_id,minlevel,maxlevel,faction,npcflag,`rank`,unit_class,unit_flags,type,
 MovementType,BaseAttackTime,RangeAttackTime,ExperienceModifier)
SELECT 91000,'Elder Stonehoof','Keeper of the Plains',31000,60,60,faction,3,0,1,770,7,0,2000,2000,0
FROM creature_template WHERE entry=2984 AND @plr_npc_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS elder_expected_1;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=1,1,0);
-- Six credit-only templates, never spawned. Use a valid existing model for loader compatibility.
INSERT INTO creature_template
(entry,name,minlevel,maxlevel,faction,npcflag,unit_class,unit_flags,type,MovementType,ExperienceModifier)
SELECT v.entry,v.name,1,1,c.faction,0,1,33555202,7,0,0
FROM creature_template c CROSS JOIN (
 SELECT 91001 AS entry,'Witness ancestral ceremony' AS name
 UNION ALL SELECT 91002,'Hear Hadoken''s wisdom'
 UNION ALL SELECT 91003,'Hear Vark''s wisdom'
 UNION ALL SELECT 91004,'Hear Motega''s wisdom'
 UNION ALL SELECT 91005,'Hear Hamuul''s wisdom'
 UNION ALL SELECT 91006,'Hear Cairne''s wisdom'
) v WHERE c.entry=2984 AND @plr_npc_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS credit_templates_expected_6;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=6,1,0);
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability)
SELECT entry,0,3815,1,1 FROM creature_template WHERE entry BETWEEN 91000 AND 91006 AND @plr_npc_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS model_rows_expected_7;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=7,1,0);
INSERT INTO creature_equip_template (CreatureID,ID,ItemID1,ItemID2,ItemID3)
SELECT 91000,1,2495,0,0 FROM DUAL WHERE @plr_npc_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS equipment_expected_1;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=1,1,0);
INSERT INTO npc_text (ID,text0_0,text0_1,Probability0)
SELECT 91000,'May the Earth Mother guide your journeys, young one. Remember that wherever your travels take you, the wisdom of our ancestors is never far from you.',
'May the Earth Mother guide your journeys, young one. Remember that wherever your travels take you, the wisdom of our ancestors is never far from you.',1
FROM DUAL WHERE @plr_npc_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS elder_text_expected_1;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=1,1,0);
INSERT INTO gossip_menu (MenuID,TextID) SELECT 31000,91000 FROM DUAL WHERE @plr_npc_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS elder_menu_expected_1;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=1,1,0);
SELECT entry,name,subname,faction,npcflag,unit_flags FROM creature_template WHERE entry BETWEEN 91000 AND 91006 ORDER BY entry;
SELECT * FROM creature_template_model WHERE CreatureID BETWEEN 91000 AND 91006 ORDER BY CreatureID;
SELECT * FROM creature_equip_template WHERE CreatureID=91000;
-- No coordinates, GUID, phase or actual spawn chosen. No persistent changes.


-- ===== 03_quest_templates_preview.sql | blob e51308c7d7a2928b548ba8b8d34e522870922c82 =====
-- The Rite of the Eternal Plains | CosmicCuddle | planner v1.5 pp.3–13
-- DEVELOPMENT PREVIEW ONLY. Disposable world copy; InnoDB tables; single session.
-- Stop on SQL errors. No starter/ender links: incomplete quest definitions must never be exposed.
-- Independent row-shape preview: custom item/credit templates may not yet exist;
-- do not start worldserver with these standalone rows. Full combined candidate must validate references.
-- Owner clarified XP figures are guidelines. Use existing QuestXP.dbc indexes, no DBC edits.
-- Difficulty 1 for minor quests, 5 for regional tasks; normal level/rate scaling applies.
-- QuestSortID remains default pending zone/category selection.
-- Quest rep overrides are hundredths of one point (Player::RewardReputation); no spillover (64).
-- Flags 256 requests no max-level XP-to-gold conversion, but current core marks it unused.
-- Explicitly zero money and money difficulty; verify actual max-level and IP rewards.
-- No loremaster counting requested (256 special flag); other generic quest achievements need review.
SET @plr_quests_ok := (@plr_batch_ok=1 AND (
 NOT EXISTS (SELECT 1 FROM quest_template WHERE ID BETWEEN 91000 AND 91099)
 AND NOT EXISTS (SELECT 1 FROM quest_template_addon WHERE ID BETWEEN 91000 AND 91099)
 AND NOT EXISTS (SELECT 1 FROM quest_offer_reward WHERE ID BETWEEN 91000 AND 91099)
 AND NOT EXISTS (SELECT 1 FROM quest_request_items WHERE ID BETWEEN 91000 AND 91099)
 AND NOT EXISTS (SELECT 1 FROM creature_queststarter WHERE quest BETWEEN 91000 AND 91099)
 AND NOT EXISTS (SELECT 1 FROM creature_questender WHERE quest BETWEEN 91000 AND 91099)
 AND (SELECT COUNT(*) FROM item_template WHERE entry IN (8831,4589))=2
 AND (SELECT COUNT(*) FROM creature_template WHERE
  (entry=5286 AND name='Longtooth Runner') OR (entry=4658 AND name='Maraudine Stormer')
  OR (entry=4659 AND name='Maraudine Marauder'))=3
));
SELECT DATABASE() AS selected_schema,@plr_quests_ok AS all_preconditions_passed;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_quests_ok=1,1,0);
-- 91000: standard DBC row XP 410 (index 1), TB reputation 10
-- 91001: standard DBC row XP 455 (index 1), TB reputation 25
-- 91002: standard DBC row XP 455 (index 1), TB reputation 10
-- 91003: standard DBC row XP 455 (index 1), TB reputation 25
-- 91004: standard DBC row XP 4820 (index 5), TB reputation 25
-- 91005: standard DBC row XP 4590 (index 5), TB reputation 25
-- 91006: standard DBC row XP 5050 (index 5), TB reputation 25
-- 91007: standard DBC row XP 505 (index 1), TB reputation 25
-- 91008: standard DBC row XP 505 (index 1), TB reputation 25
INSERT INTO quest_template (ID,QuestType,QuestLevel,MinLevel,AllowableRaces,RewardXPDifficulty,RewardMoney,RewardMoneyDifficulty,Flags,RewardFactionID1,RewardFactionOverride1,LogTitle,LogDescription,QuestDescription,RequiredNpcOrGo1,RequiredNpcOrGo2,RequiredNpcOrGo3,RequiredNpcOrGoCount1,RequiredNpcOrGoCount2,RequiredNpcOrGoCount3,ObjectiveText1,ObjectiveText2,ObjectiveText3,RequiredItemId1,RequiredItemId2,RequiredItemId3,RequiredItemId4,RequiredItemCount1,RequiredItemCount2,RequiredItemCount3,RequiredItemCount4)
SELECT v.ID,v.QuestType,v.QuestLevel,v.MinLevel,v.AllowableRaces,v.RewardXPDifficulty,v.RewardMoney,v.RewardMoneyDifficulty,v.Flags,v.RewardFactionID1,v.RewardFactionOverride1,v.LogTitle,v.LogDescription,v.QuestDescription,v.RequiredNpcOrGo1,v.RequiredNpcOrGo2,v.RequiredNpcOrGo3,v.RequiredNpcOrGoCount1,v.RequiredNpcOrGoCount2,v.RequiredNpcOrGoCount3,v.ObjectiveText1,v.ObjectiveText2,v.ObjectiveText3,v.RequiredItemId1,v.RequiredItemId2,v.RequiredItemId3,v.RequiredItemId4,v.RequiredItemCount1,v.RequiredItemCount2,v.RequiredItemCount3,v.RequiredItemCount4 FROM (
 SELECT 91000 AS ID, 2 AS QuestType, 39 AS QuestLevel, 39 AS MinLevel, 32 AS AllowableRaces, 1 AS RewardXPDifficulty, 0 AS RewardMoney, 0 AS RewardMoneyDifficulty, 256 AS Flags, 81 AS RewardFactionID1, 1000 AS RewardFactionOverride1, 'A Rite of Passage' AS LogTitle, 'Speak with Elder Stonehoof near the sacred fire in Bloodhoof Village, south of Thunder Bluff.' AS LogDescription, 'Before our people settled here in Mulgore and raised the great city of Thunder Bluff, the Shu’halo wandered the plains. We followed the herds, lived by the seasons and entrusted our journeys to the Earth Mother.$B$BThough we now have a home of our own, we must never forget the ways of those who came before us. It is time that you undertake one of our oldest rites, $N.$B$BTravel south from Thunder Bluff to Bloodhoof Village. There you will find Elder Stonehoof, a keeper of our people’s traditions, near the village’s sacred fire. Speak with him, and listen well to what he has to tell you.' AS QuestDescription, 0 AS RequiredNpcOrGo1, 0 AS RequiredNpcOrGo2, 0 AS RequiredNpcOrGo3, 0 AS RequiredNpcOrGoCount1, 0 AS RequiredNpcOrGoCount2, 0 AS RequiredNpcOrGoCount3, '' AS ObjectiveText1, '' AS ObjectiveText2, '' AS ObjectiveText3, 0 AS RequiredItemId1, 0 AS RequiredItemId2, 0 AS RequiredItemId3, 0 AS RequiredItemId4, 0 AS RequiredItemCount1, 0 AS RequiredItemCount2, 0 AS RequiredItemCount3, 0 AS RequiredItemCount4
 UNION ALL SELECT 91001, 2, 41, 39, 32, 1, 0, 0, 256, 81, 2500, 'Preparations for the Rite', 'Bring 3 Purple Lotus, 7 Long Elegant Feathers, 4 Spiritroot and 12 Seer’s Bark to Elder Stonehoof in Bloodhoof Village. Purple Lotus and feathers may be obtained from other travellers. Spiritroot: Grimtotem Naturalists or Woodpaw Mystics, Feralas. Seer’s Bark: Skullsplitter Mystics or Witch Doctors, Stranglethorn Vale.', 'To honour our ancestors, we must prepare offerings for the sacred fire, $N. I require four things.$B$BPurple Lotus grows amongst the old ruins. You may find it at the Ruins of Isildien in the High Wilderness of Feralas, or amongst the troll ruins of Stranglethorn Vale. If you do not gather herbs, seek the aid of a herbalist or purchase the blossoms from another traveller.$B$BIn the High Wilderness, south of the main road through Feralas, hunt the Frayfeather Hippogryphs for their Long Elegant Feathers. The Grimtotem Naturalists in the Grimtotem camps and Woodpaw Mystics in the gnoll camps south of Camp Mojache carry Spiritroot.$B$BIn Stranglethorn Vale, seek the Skullsplitter trolls at their ruins east of the main road, near Zul’Mamwe. Their Mystics and Witch Doctors carry Seer’s Bark.$B$BBring these offerings to me by the sacred fire in Bloodhoof Village. We shall use them to remember those who walked this world before us.', 0, 0, 0, 0, 0, 0, '', '', '', 8831, 4589, 91000, 91001, 3, 7, 4, 12
 UNION ALL SELECT 91002, 2, 41, 39, 32, 1, 0, 0, 256, 81, 1000, 'Voices Within the Smoke', 'Witness Elder Stonehoof’s ceremony beside the sacred fire in Bloodhoof Village, then speak with him again.', 'The offerings are ready, $N. Sit with me beside the sacred fire, and together we shall remember the journeys of our ancestors. Speak with me when you are ready to begin.', 91001, 0, 0, 1, 0, 0, 'Witness ancestral ceremony', '', '', 0, 0, 0, 0, 0, 0, 0, 0
 UNION ALL SELECT 91003, 2, 41, 40, 32, 1, 0, 0, 256, 81, 2500, 'Beyond the Sacred Plains', 'Speak with Hadoken Swiftstrider in Camp Mojache, Vark Battlescar in Shadowprey Village and Motega Firemane at Whitereach Post. Hear each elder’s wisdom. Return to any one of them after speaking to all three.', 'Our people have made homes far beyond the plains of Mulgore, $N. Those who dwell in these lands carry with them the wisdom of our ancestors. I would have you seek three of them and hear what they have to share.$B$BFind Hadoken Swiftstrider at Camp Mojache, on the road through eastern Feralas; Vark Battlescar in Shadowprey Village, upon the southwestern coast of Desolace; and Motega Firemane at Whitereach Post, along the road through the western reaches of Thousand Needles.$B$BSpeak with each of them of your pilgrimage. When you have heard their words, offer them whatever aid they may ask of you. Return to any of the three when you have spoken with them all.', 91002, 91003, 91004, 1, 1, 1, 'Hear Hadoken’s wisdom', 'Hear Vark’s wisdom', 'Hear Motega’s wisdom', 0, 0, 0, 0, 0, 0, 0, 0
 UNION ALL SELECT 91004, 2, 42, 40, 32, 5, 0, 0, 256, 81, 2500, 'A Necessary Cull', 'Slay 12 Longtooth Runners in Feralas, in the forests and along the roads around Camp Mojache. Return to Hadoken Swiftstrider at Camp Mojache.', 'So, you have come seeking my blessing, $N. Before I offer it, there is a matter with which you could assist our people.$B$BThe Longtooth Runners have become a threat to our hunters and to those who travel the roads surrounding Camp Mojache. Seek them in the forests and along the roads west of our camp.$B$BThin their numbers and return to me. Remember that we hunt out of necessity, not cruelty.', 5286, 0, 0, 12, 0, 0, '', '', '', 0, 0, 0, 0, 0, 0, 0, 0
 UNION ALL SELECT 91005, 2, 41, 40, 32, 5, 0, 0, 256, 81, 2500, 'The Burden of Our Ancestors', 'Slay 12 Maraudine Stormers and 8 Maraudine Marauders in the Valley of Spears, north of Shadowprey Village in Desolace. Return to Vark Battlescar in Shadowprey Village.', 'You seek my blessing for your pilgrimage? Then there is something you must understand about these lands, $N. For generations, our people suffered at the hands of the centaur. Our tribes were scattered, our hunting grounds taken and countless lives lost.$B$BEven now, the Maraudine gather within the Valley of Spears, north of Shadowprey Village.$B$BTravel there and strike them down.$B$BDo this not out of vengeance, but in remembrance of those who endured such hardships so that we might live in peace.', 4658, 4659, 0, 12, 8, 0, '', '', '', 0, 0, 0, 0, 0, 0, 0, 0
 UNION ALL SELECT 91006, 2, 43, 40, 32, 5, 0, 0, 256, 81, 2500, 'Blessings of Tradition', 'Collect 10 Glasshide Scales from Glasshide Basilisks, Gazers or Petrifiers in Tanaris and return to Motega Firemane at Whitereach Post in Thousand Needles.', 'I would gladly offer my blessing to one who seeks to preserve the ways of our ancestors, $N. However, I am in need of materials for the preparation of our ceremonial ornaments.$B$BFollow the road through the Shimmering Flats and into the desert of Tanaris. There, upon the sands surrounding Gadgetzan, roam various kinds of basilisk collectively known as Glasshides. They are so named because of their almost reflective hide.$B$BTheir scales possess a brilliance that would serve our ceremonial ornaments well.$B$BBring me ten of these scales, and through your deeds you shall help preserve a small part of our people’s traditions.', 0, 0, 0, 0, 0, 0, '', '', '', 91002, 0, 0, 0, 10, 0, 0, 0
 UNION ALL SELECT 91007, 2, 43, 40, 32, 1, 0, 0, 256, 81, 2500, 'The Path of the Earth Mother', 'Speak with Hamuul Runetotem on the Elder Rise in Thunder Bluff, then speak with Cairne Bloodhoof on the High Rise. Hear the wisdom of both and return to Cairne.', 'You have received the blessings of those whom Elder Stonehoof sent you to seek, $N. You have heard their wisdom and honoured their words through your deeds.$B$BReturn now to Thunder Bluff. Seek Arch Druid Hamuul Runetotem upon the Elder Rise and speak with him of what you have learned. When he has shared his wisdom, seek Cairne Bloodhoof upon the High Rise. He will hear of your pilgrimage.$B$BMay the Earth Mother guide you home.', 91005, 91006, 0, 1, 1, 0, 'Hear Hamuul’s wisdom', 'Hear Cairne’s wisdom', '', 0, 0, 0, 0, 0, 0, 0, 0
 UNION ALL SELECT 91008, 2, 43, 40, 32, 1, 0, 0, 256, 81, 2500, 'A Rite Fulfilled', 'Speak with Kar Stormsinger in Bloodhoof Village.', 'You have received the blessings of our people, listened to the wisdom of our elders and walked the paths of those who came before us.$B$BIn doing so, you have honoured one of our people’s oldest traditions.$B$BYour journeys have strengthened both your body and spirit, preparing you for the many paths that lie ahead.$B$BSeek out Kar Stormsinger in Bloodhoof Village, to the south of Thunder Bluff. Tell him of your pilgrimage and the blessings you have received.$B$BMay the Earth Mother watch over you, $N, wherever your hooves may carry you.', 0, 0, 0, 0, 0, 0, '', '', '', 0, 0, 0, 0, 0, 0, 0, 0
) v WHERE @plr_quests_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS quest_rows_expected_9;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=9,1,0);
INSERT INTO quest_template_addon (ID,PrevQuestID,AllowableClasses,SpecialFlags)
SELECT v.ID,v.PrevQuestID,v.AllowableClasses,v.SpecialFlags FROM (
 SELECT 91000 AS ID, 0 AS PrevQuestID, 0 AS AllowableClasses, 320 AS SpecialFlags
 UNION ALL SELECT 91001, 91000, 0, 320
 UNION ALL SELECT 91002, 91001, 0, 320
 UNION ALL SELECT 91003, 91002, 0, 320
 UNION ALL SELECT 91004, 0, 0, 320
 UNION ALL SELECT 91005, 0, 0, 320
 UNION ALL SELECT 91006, 0, 0, 320
 UNION ALL SELECT 91007, 0, 0, 320
 UNION ALL SELECT 91008, 91007, 0, 320
) v WHERE @plr_quests_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS addon_rows_expected_9;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=9,1,0);
INSERT INTO quest_offer_reward (ID,RewardText)
SELECT v.ID,v.RewardText FROM (
 SELECT 91000 AS ID, 'Cairne has sent you to me, then, $N? Good. There are things of our people’s past that cannot be taught through words alone.$B$BYou have run upon these plains since your earliest days, as all our people do. Yet there is much to learn of the paths our ancestors walked, and of the traditions they have entrusted to us. We shall begin by honouring their memory.' AS RewardText
 UNION ALL SELECT 91001, 'These are fine offerings, $N. The earth provides much for those who know where to look.$B$BCome. We shall prepare the fire and offer our prayers to the ancestors.'
 UNION ALL SELECT 91002, 'What you have witnessed is but a part of our people’s story, $N. There are others who can share what they have learned from the lands beyond Mulgore.'
 UNION ALL SELECT 91003, 'You have heard the wisdom of those whom Elder Stonehoof sent you to seek. Remember their words, $N, and carry them with you wherever you travel.'
 UNION ALL SELECT 91004, 'You have shown that you understand the responsibilities we bear towards both our kin and the creatures of the wild. Go with my blessing, $N. May you always find balance between the needs of our people and the will of the Earth Mother.'
 UNION ALL SELECT 91005, 'Our ancestors endured much, yet their spirit remained unbroken. May you carry that same courage throughout your journeys. You have my blessing, $N. Honour those who came before us, and never forget the sacrifices upon which our homeland was founded.'
 UNION ALL SELECT 91006, 'These scales shall serve us well, $N. Our traditions endure because there are those willing to preserve them. You have my blessing. May the sacred flame of our ancestors continue to illuminate the path before you.'
 UNION ALL SELECT 91007, 'You have heard the wisdom of our elders and honoured it through your deeds, $N. You have done well. There is one final journey I would ask of you.'
 UNION ALL SELECT 91008, 'Word of your pilgrimage has reached me, $N.$B$BYou have walked the lands of our ancestors, earned the blessings of our people and honoured the traditions of the Shu’halo.$B$BYour journeys have strengthened both your body and spirit, and I see that you are ready to travel greater distances than before.$B$BSpeak with me when you are ready, and I shall share with you what I know of Plainsrunning.$B$BMay the Earth Mother guide your steps.'
) v WHERE @plr_quests_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS reward_text_rows_expected_9;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=9,1,0);
-- Branch Q5–Q7 and shared Q8 require additional conditions; PrevQuestID=0 is deliberate here.
SELECT ID,LogTitle,QuestLevel,MinLevel,AllowableRaces,RewardXPDifficulty,RewardFactionOverride1 FROM quest_template WHERE ID BETWEEN 91000 AND 91008 ORDER BY ID;
SELECT SUM(RewardFactionOverride1)/100 AS base_reputation_target_195 FROM quest_template WHERE ID BETWEEN 91000 AND 91008;


-- ===== 04_quest_links_and_conditions_preview.sql | blob 5c59a59399eec825745c1176b46f5a433f454ea8 =====
-- The Rite of the Eternal Plains | CosmicCuddle | planner v1.5
-- DEVELOPMENT PREVIEW ONLY. Disposable assembled world copy; InnoDB; no concurrent writers.
-- Requires staged quest and NPC templates from the earlier packages.
-- The individual earlier previews roll back; they do NOT prepare a persistent fixture.
-- Do not start worldserver with this incomplete package. Stop on errors.
SET @plr_cairne := (SELECT IF(COUNT(*)=1,MAX(entry),NULL) FROM creature_template WHERE name='Cairne Bloodhoof');
SET @plr_links_ok := (@plr_batch_ok=1 AND (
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
));
SELECT DATABASE() AS selected_schema,@plr_cairne AS cairne_entry,@plr_links_ok AS all_preconditions_passed;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_links_ok=1,1,0);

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
) v WHERE @plr_links_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS conditions_expected_13;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=13,1,0);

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
) v WHERE @plr_links_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS starters_expected_11;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=11,1,0);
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
) v WHERE @plr_links_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS enders_expected_11;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=11,1,0);
SELECT * FROM conditions WHERE SourceTypeOrReferenceId=19 AND SourceEntry BETWEEN 91000 AND 91008 ORDER BY SourceEntry,ElseGroup,ConditionTypeOrReference,ConditionValue1;
SELECT * FROM creature_queststarter WHERE quest BETWEEN 91000 AND 91008 ORDER BY quest,id;
SELECT * FROM creature_questender WHERE quest BETWEEN 91000 AND 91008 ORDER BY quest,id;
-- NPC flags must already support quest giving; do not change any existing NPC flags here.
-- UI visibility and actual accept/reward behavior require live gameplay testing on a copy.


-- ===== 05_elder_gossip_preview.sql | blob f51e6fefbe86d12664122b936c00d7c9d7e4fb24 =====
-- The Rite of the Eternal Plains | CosmicCuddle | planner v1.5 pp.6,10,11,22
-- DEVELOPMENT PREVIEW ONLY; assembled disposable world copy; InnoDB.
-- Reserved conversation menus only; entry integration in 08 and native credit adapter required.
-- Opening greetings are provisional bridging text, not recovered planner dialogue.
-- Existing NPC menus, flags and AI are untouched. Verify $N substitutions in client gossip.
-- All PLR options use list ID 90, not Cairne's existing action 0. Native credit adapter handles final selections.
SET @plr_gossip_ok := (@plr_batch_ok=1 AND (
 NOT EXISTS (SELECT 1 FROM gossip_menu WHERE (MenuID BETWEEN 31010 AND 31012 OR MenuID BETWEEN 31020 AND 31022 OR MenuID BETWEEN 31030 AND 31032 OR MenuID BETWEEN 31040 AND 31045 OR MenuID BETWEEN 31050 AND 31055) OR (TextID BETWEEN 91010 AND 91012 OR TextID BETWEEN 91020 AND 91022 OR TextID BETWEEN 91030 AND 91032 OR TextID BETWEEN 91040 AND 91045 OR TextID BETWEEN 91050 AND 91055))
 AND NOT EXISTS (SELECT 1 FROM gossip_menu_option WHERE (MenuID BETWEEN 31010 AND 31012 OR MenuID BETWEEN 31020 AND 31022 OR MenuID BETWEEN 31030 AND 31032 OR MenuID BETWEEN 31040 AND 31045 OR MenuID BETWEEN 31050 AND 31055))
 AND NOT EXISTS (SELECT 1 FROM npc_text WHERE (ID BETWEEN 91010 AND 91012 OR ID BETWEEN 91020 AND 91022 OR ID BETWEEN 91030 AND 91032 OR ID BETWEEN 91040 AND 91045 OR ID BETWEEN 91050 AND 91055))
 AND NOT EXISTS (SELECT 1 FROM conditions WHERE SourceTypeOrReferenceId IN (14,15) AND (SourceGroup BETWEEN 31010 AND 31012 OR SourceGroup BETWEEN 31020 AND 31022 OR SourceGroup BETWEEN 31030 AND 31032 OR SourceGroup BETWEEN 31040 AND 31045 OR SourceGroup BETWEEN 31050 AND 31055))
 AND (SELECT COUNT(*) FROM quest_template WHERE ID=91003 AND RequiredNpcOrGo1=91002 AND RequiredNpcOrGo2=91003 AND RequiredNpcOrGo3=91004 AND RequiredNpcOrGoCount1=1 AND RequiredNpcOrGoCount2=1 AND RequiredNpcOrGoCount3=1)=1
 AND (SELECT COUNT(*) FROM quest_template WHERE ID=91007 AND RequiredNpcOrGo1=91005 AND RequiredNpcOrGo2=91006 AND RequiredNpcOrGoCount1=1 AND RequiredNpcOrGoCount2=1)=1
));
SELECT DATABASE() AS selected_schema,@plr_gossip_ok AS all_preconditions_passed;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_gossip_ok=1,1,0);
INSERT INTO npc_text (ID,text0_0,text0_1,Probability0)
SELECT v.ID,v.text0_0,v.text0_1,v.Probability0 FROM (
 SELECT 91010 AS ID, 'What brings you to Camp Mojache, $N?' AS text0_0, 'What brings you to Camp Mojache, $N?' AS text0_1, 1 AS Probability0
 UNION ALL SELECT 91011, 'The wilds sustain us, $N, yet our kin depend upon us for their safety.', 'The wilds sustain us, $N, yet our kin depend upon us for their safety.', 1
 UNION ALL SELECT 91012, 'Take only what is needed, and protect those who cannot protect themselves. There is a matter in which you could aid us.', 'Take only what is needed, and protect those who cannot protect themselves. There is a matter in which you could aid us.', 1
 UNION ALL SELECT 91020, 'What brings you to Shadowprey Village, $N?', 'What brings you to Shadowprey Village, $N?', 1
 UNION ALL SELECT 91021, 'Our people endured much before we found a home of our own.', 'Our people endured much before we found a home of our own.', 1
 UNION ALL SELECT 91022, 'Remember their courage, and stand firm when your kin are threatened. I have a task for you.', 'Remember their courage, and stand firm when your kin are threatened. I have a task for you.', 1
 UNION ALL SELECT 91030, 'What brings you to Whitereach Post, $N?', 'What brings you to Whitereach Post, $N?', 1
 UNION ALL SELECT 91031, 'The ways of our ancestors endure in the customs we preserve.', 'The ways of our ancestors endure in the customs we preserve.', 1
 UNION ALL SELECT 91032, 'Through deeds, $N. There is something I would ask of you.', 'Through deeds, $N. There is something I would ask of you.', 1
 UNION ALL SELECT 91040, 'What wisdom do you seek, $N?', 'What wisdom do you seek, $N?', 1
 UNION ALL SELECT 91041, 'I am glad to hear it, $N. Our elders keep alive the memory of our people. Tell me, what have you discovered upon your journey?', 'I am glad to hear it, $N. Our elders keep alive the memory of our people. Tell me, what have you discovered upon your journey?', 1
 UNION ALL SELECT 91042, 'A wise lesson. The hunter who takes more than is needed forgets the balance of the world. We are part of the Earth Mother’s creation, not its masters.', 'A wise lesson. The hunter who takes more than is needed forgets the balance of the world. We are part of the Earth Mother’s creation, not its masters.', 1
 UNION ALL SELECT 91043, 'Indeed. Her presence is not confined to these plains. In the forests of Feralas, the wastes of Desolace and the sands of Tanaris, her children find life and wisdom.', 'Indeed. Her presence is not confined to these plains. In the forests of Feralas, the wastes of Desolace and the sands of Tanaris, her children find life and wisdom.', 1
 UNION ALL SELECT 91044, 'We remember them not only through prayer and ceremony, but through the deeds we undertake each day. In doing so, we keep their wisdom alive.', 'We remember them not only through prayer and ceremony, but through the deeds we undertake each day. In doing so, we keep their wisdom alive.', 1
 UNION ALL SELECT 91045, 'Wisdom has no end, $N. Carry what you have learned with you always. Now speak with Cairne Bloodhoof upon the High Rise. He awaits word of your pilgrimage.', 'Wisdom has no end, $N. Carry what you have learned with you always. Now speak with Cairne Bloodhoof upon the High Rise. He awaits word of your pilgrimage.', 1
 UNION ALL SELECT 91050, 'Welcome home, $N. What news do you bring?', 'Welcome home, $N. What news do you bring?', 1
 UNION ALL SELECT 91051, 'Welcome home, $N. I have heard that you undertook the pilgrimage that Elder Stonehoof set before you. Tell me of the paths you have walked.', 'Welcome home, $N. I have heard that you undertook the pilgrimage that Elder Stonehoof set before you. Tell me of the paths you have walked.', 1
 UNION ALL SELECT 91052, 'For generations we wandered, following the herds and the turning of the seasons. Our home was wherever our kin gathered. Those days shaped the ways we hold dear.', 'For generations we wandered, following the herds and the turning of the seasons. Our home was wherever our kin gathered. Those days shaped the ways we hold dear.', 1
 UNION ALL SELECT 91053, 'Much was lost in those years, $N. We endured through the strength of our people and the help of our allies. The peace we have found here must never be taken for granted.', 'Much was lost in those years, $N. We endured through the strength of our people and the help of our allies. The peace we have found here must never be taken for granted.', 1
 UNION ALL SELECT 91054, 'Peace brings with it a responsibility. We must preserve the traditions of our ancestors, so that those who come after us may know who they are and where they came from.', 'Peace brings with it a responsibility. We must preserve the traditions of our ancestors, so that those who come after us may know who they are and where they came from.', 1
 UNION ALL SELECT 91055, 'Then you have understood the meaning of this rite. You are Shu’halo, a child of the Earth Mother and a keeper of our people’s heritage. May your journeys be long, your spirit unwavering and your heart forever guided by the wisdom of those who came before you.', 'Then you have understood the meaning of this rite. You are Shu’halo, a child of the Earth Mother and a keeper of our people’s heritage. May your journeys be long, your spirit unwavering and your heart forever guided by the wisdom of those who came before you.', 1
) v WHERE @plr_gossip_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS npc_text_expected_21;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=21,1,0);
INSERT INTO gossip_menu (MenuID,TextID)
SELECT v.MenuID,v.TextID FROM (
 SELECT 31010 AS MenuID, 91010 AS TextID
 UNION ALL SELECT 31011, 91011
 UNION ALL SELECT 31012, 91012
 UNION ALL SELECT 31020, 91020
 UNION ALL SELECT 31021, 91021
 UNION ALL SELECT 31022, 91022
 UNION ALL SELECT 31030, 91030
 UNION ALL SELECT 31031, 91031
 UNION ALL SELECT 31032, 91032
 UNION ALL SELECT 31040, 91040
 UNION ALL SELECT 31041, 91041
 UNION ALL SELECT 31042, 91042
 UNION ALL SELECT 31043, 91043
 UNION ALL SELECT 31044, 91044
 UNION ALL SELECT 31045, 91045
 UNION ALL SELECT 31050, 91050
 UNION ALL SELECT 31051, 91051
 UNION ALL SELECT 31052, 91052
 UNION ALL SELECT 31053, 91053
 UNION ALL SELECT 31054, 91054
 UNION ALL SELECT 31055, 91055
) v WHERE @plr_gossip_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS gossip_menu_expected_21;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=21,1,0);
INSERT INTO gossip_menu_option (MenuID,OptionID,OptionIcon,OptionText,OptionType,OptionNpcFlag,ActionMenuID)
SELECT v.MenuID,v.OptionID,v.OptionIcon,v.OptionText,v.OptionType,v.OptionNpcFlag,v.ActionMenuID FROM (
 SELECT 31010 AS MenuID, 90 AS OptionID, 0 AS OptionIcon, 'Elder Stonehoof sent me to hear your wisdom.' AS OptionText, 1 AS OptionType, 1 AS OptionNpcFlag, 31011 AS ActionMenuID
 UNION ALL SELECT 31011, 90, 0, 'How do we honour both?', 1, 1, 31012
 UNION ALL SELECT 31020, 90, 0, 'I seek the wisdom of our ancestors.', 1, 1, 31021
 UNION ALL SELECT 31021, 90, 0, 'What can I learn from their hardships?', 1, 1, 31022
 UNION ALL SELECT 31030, 90, 0, 'Elder Stonehoof has asked me to seek your guidance.', 1, 1, 31031
 UNION ALL SELECT 31031, 90, 0, 'How may I help preserve them?', 1, 1, 31032
 UNION ALL SELECT 31040, 90, 0, 'Elder Stonehoof has guided me on a pilgrimage.', 1, 1, 31041
 UNION ALL SELECT 31041, 90, 0, 'I have learned that we must protect our kin and take only what we need from the land.', 1, 1, 31042
 UNION ALL SELECT 31042, 90, 0, 'I have found the teachings of the Earth Mother in lands far beyond Mulgore.', 1, 1, 31043
 UNION ALL SELECT 31043, 90, 0, 'Elder Stonehoof helped me remember the journeys of our ancestors.', 1, 1, 31044
 UNION ALL SELECT 31044, 90, 0, 'What remains for me to learn?', 1, 1, 31045
 UNION ALL SELECT 31050, 90, 0, 'Hamuul Runetotem has sent me to speak with you.', 1, 1, 31051
 UNION ALL SELECT 31051, 90, 0, 'I have learned of our people’s lives before we settled in Mulgore.', 1, 1, 31052
 UNION ALL SELECT 31052, 90, 0, 'Vark Battlescar spoke of the hardships our people endured at the hands of the centaur.', 1, 1, 31053
 UNION ALL SELECT 31053, 90, 0, 'Why is it important that we undertake this pilgrimage?', 1, 1, 31054
 UNION ALL SELECT 31054, 90, 0, 'I will honour our traditions and carry their wisdom with me.', 1, 1, 31055
) v WHERE @plr_gossip_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS gossip_menu_option_expected_16;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=16,1,0);
INSERT INTO conditions (SourceTypeOrReferenceId,SourceGroup,SourceEntry,SourceId,ElseGroup,ConditionTypeOrReference,ConditionTarget,ConditionValue1,ConditionValue2,ConditionValue3,NegativeCondition,Comment)
SELECT v.SourceTypeOrReferenceId,v.SourceGroup,v.SourceEntry,v.SourceId,v.ElseGroup,v.ConditionTypeOrReference,v.ConditionTarget,v.ConditionValue1,v.ConditionValue2,v.ConditionValue3,v.NegativeCondition,v.Comment FROM (
 SELECT 15 AS SourceTypeOrReferenceId, 31010 AS SourceGroup, 90 AS SourceEntry, 0 AS SourceId, 0 AS ElseGroup, 9 AS ConditionTypeOrReference, 0 AS ConditionTarget, 91003 AS ConditionValue1, 0 AS ConditionValue2, 0 AS ConditionValue3, 0 AS NegativeCondition, 'PLR Hadoken: quest incomplete' AS Comment
 UNION ALL SELECT 15, 31010, 90, 0, 0, 48, 0, 91003, 0, 1, 1, 'PLR Hadoken: objective not credited'
 UNION ALL SELECT 15, 31011, 90, 0, 0, 9, 0, 91003, 0, 0, 0, 'PLR Hadoken: quest incomplete'
 UNION ALL SELECT 15, 31011, 90, 0, 0, 48, 0, 91003, 0, 1, 1, 'PLR Hadoken: objective not credited'
 UNION ALL SELECT 15, 31020, 90, 0, 0, 9, 0, 91003, 0, 0, 0, 'PLR Vark: quest incomplete'
 UNION ALL SELECT 15, 31020, 90, 0, 0, 48, 0, 91003, 1, 1, 1, 'PLR Vark: objective not credited'
 UNION ALL SELECT 15, 31021, 90, 0, 0, 9, 0, 91003, 0, 0, 0, 'PLR Vark: quest incomplete'
 UNION ALL SELECT 15, 31021, 90, 0, 0, 48, 0, 91003, 1, 1, 1, 'PLR Vark: objective not credited'
 UNION ALL SELECT 15, 31030, 90, 0, 0, 9, 0, 91003, 0, 0, 0, 'PLR Motega: quest incomplete'
 UNION ALL SELECT 15, 31030, 90, 0, 0, 48, 0, 91003, 2, 1, 1, 'PLR Motega: objective not credited'
 UNION ALL SELECT 15, 31031, 90, 0, 0, 9, 0, 91003, 0, 0, 0, 'PLR Motega: quest incomplete'
 UNION ALL SELECT 15, 31031, 90, 0, 0, 48, 0, 91003, 2, 1, 1, 'PLR Motega: objective not credited'
 UNION ALL SELECT 15, 31040, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Hamuul: quest incomplete'
 UNION ALL SELECT 15, 31040, 90, 0, 0, 48, 0, 91007, 0, 1, 1, 'PLR Hamuul: objective not credited'
 UNION ALL SELECT 15, 31041, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Hamuul: quest incomplete'
 UNION ALL SELECT 15, 31041, 90, 0, 0, 48, 0, 91007, 0, 1, 1, 'PLR Hamuul: objective not credited'
 UNION ALL SELECT 15, 31042, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Hamuul: quest incomplete'
 UNION ALL SELECT 15, 31042, 90, 0, 0, 48, 0, 91007, 0, 1, 1, 'PLR Hamuul: objective not credited'
 UNION ALL SELECT 15, 31043, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Hamuul: quest incomplete'
 UNION ALL SELECT 15, 31043, 90, 0, 0, 48, 0, 91007, 0, 1, 1, 'PLR Hamuul: objective not credited'
 UNION ALL SELECT 15, 31044, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Hamuul: quest incomplete'
 UNION ALL SELECT 15, 31044, 90, 0, 0, 48, 0, 91007, 0, 1, 1, 'PLR Hamuul: objective not credited'
 UNION ALL SELECT 15, 31050, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Cairne: quest incomplete'
 UNION ALL SELECT 15, 31050, 90, 0, 0, 48, 0, 91007, 1, 1, 1, 'PLR Cairne: objective not credited'
 UNION ALL SELECT 15, 31050, 90, 0, 0, 48, 0, 91007, 0, 1, 0, 'PLR Cairne: Hamuul credit first'
 UNION ALL SELECT 15, 31051, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Cairne: quest incomplete'
 UNION ALL SELECT 15, 31051, 90, 0, 0, 48, 0, 91007, 1, 1, 1, 'PLR Cairne: objective not credited'
 UNION ALL SELECT 15, 31051, 90, 0, 0, 48, 0, 91007, 0, 1, 0, 'PLR Cairne: Hamuul credit first'
 UNION ALL SELECT 15, 31052, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Cairne: quest incomplete'
 UNION ALL SELECT 15, 31052, 90, 0, 0, 48, 0, 91007, 1, 1, 1, 'PLR Cairne: objective not credited'
 UNION ALL SELECT 15, 31052, 90, 0, 0, 48, 0, 91007, 0, 1, 0, 'PLR Cairne: Hamuul credit first'
 UNION ALL SELECT 15, 31053, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Cairne: quest incomplete'
 UNION ALL SELECT 15, 31053, 90, 0, 0, 48, 0, 91007, 1, 1, 1, 'PLR Cairne: objective not credited'
 UNION ALL SELECT 15, 31053, 90, 0, 0, 48, 0, 91007, 0, 1, 0, 'PLR Cairne: Hamuul credit first'
 UNION ALL SELECT 15, 31054, 90, 0, 0, 9, 0, 91007, 0, 0, 0, 'PLR Cairne: quest incomplete'
 UNION ALL SELECT 15, 31054, 90, 0, 0, 48, 0, 91007, 1, 1, 1, 'PLR Cairne: objective not credited'
 UNION ALL SELECT 15, 31054, 90, 0, 0, 48, 0, 91007, 0, 1, 0, 'PLR Cairne: Hamuul credit first'
) v WHERE @plr_gossip_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS conditions_expected_37;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=37,1,0);

-- Final selection (menu, option) -> credit entry:
-- 31011,90 -> 91002; 31021,90 -> 91003; 31031,90 -> 91004
-- 31044,90 -> 91005; 31054,90 -> 91006 (Hamuul must be credited first).
-- Credit actions and base NPC entry options intentionally omitted.
-- Validate expected NPC, stage and distance, quest state, prior credit, no duplicate credit.


-- ===== 07_ceremony_gossip_preview.sql | blob a9267ac3744712216578f726eb821ea5384eb891 =====
-- The Rite of the Eternal Plains | CosmicCuddle | planner v1.5 Q3
-- DEVELOPMENT PREVIEW ONLY. Assembled disposable world copy; InnoDB; no concurrent writers.
-- Requires 02,03 fixture records; native adapter must be compiled/tested before activation.
SET @plr_ceremony_ok := (@plr_batch_ok=1 AND (
 (SELECT COUNT(*) FROM creature_template WHERE entry=91000 AND gossip_menu_id=31000 AND (npcflag & 3)=3)=1
 AND (SELECT COUNT(*) FROM gossip_menu WHERE MenuID=31000 AND TextID=91000)=1
 AND (SELECT COUNT(*) FROM gossip_menu WHERE MenuID=31000)=1
 AND NOT EXISTS (SELECT 1 FROM gossip_menu_option WHERE MenuID=31000)
 AND NOT EXISTS (SELECT 1 FROM conditions WHERE SourceTypeOrReferenceId=15 AND SourceGroup=31000)
 AND (SELECT COUNT(*) FROM quest_template WHERE ID=91002 AND RequiredNpcOrGo1=91001 AND RequiredNpcOrGoCount1=1 AND AllowableRaces=32)=1
));
SELECT DATABASE() AS selected_schema,@plr_ceremony_ok AS all_preconditions_passed;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_ceremony_ok=1,1,0);
INSERT INTO gossip_menu_option (MenuID,OptionID,OptionIcon,OptionText,OptionType,OptionNpcFlag,ActionMenuID)
SELECT 31000,1,0,'I am ready to begin the ceremony.',1,1,0 FROM DUAL WHERE @plr_ceremony_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS options_expected_1;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=1,1,0);
INSERT INTO conditions
(SourceTypeOrReferenceId,SourceGroup,SourceEntry,SourceId,ElseGroup,ConditionTypeOrReference,ConditionTarget,ConditionValue1,ConditionValue2,ConditionValue3,NegativeCondition,Comment)
SELECT 15,31000,1,0,0,9,0,91002,0,0,0,'PLR Q3 active and incomplete' FROM DUAL WHERE @plr_ceremony_ok=1 AND @plr_batch_ok=1
UNION ALL SELECT 15,31000,1,0,0,48,0,91002,0,1,1,'PLR Q3 not yet credited' FROM DUAL WHERE @plr_ceremony_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS conditions_expected_2;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=2,1,0);
SELECT * FROM gossip_menu_option WHERE MenuID=31000;
SELECT * FROM conditions WHERE SourceTypeOrReferenceId=15 AND SourceGroup=31000;


-- ===== 08_elder_entry_gossip_preview.sql | blob 015962c48c91ce5bc9b64411f6922259f40516fe =====
-- The Rite of the Eternal Plains | CosmicCuddle | planner v1.5 Q4/Q8
-- DEVELOPMENT PREVIEW ONLY. Assembled disposable world, InnoDB, stop on errors.
-- Requires 05 reserved menus, conditions and options. Native adapter required.
SET @plr_entry_ok := (@plr_batch_ok=1 AND (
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
));
SELECT DATABASE() AS selected_schema,@plr_entry_ok AS all_preconditions_passed;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_entry_ok=1,1,0);
-- Existing menu text IDs and ordinary options are not overwritten.
-- Copy the first actual dialogue choice, not an extra introductory click.
INSERT INTO gossip_menu_option
(MenuID,OptionID,OptionIcon,OptionText,OptionBroadcastTextID,OptionType,OptionNpcFlag,ActionMenuID,ActionPoiID,BoxCoded,BoxMoney,BoxText,BoxBroadcastTextID,VerifiedBuild)
SELECT m.base,o.OptionID,o.OptionIcon,o.OptionText,o.OptionBroadcastTextID,o.OptionType,o.OptionNpcFlag,o.ActionMenuID,o.ActionPoiID,o.BoxCoded,o.BoxMoney,o.BoxText,o.BoxBroadcastTextID,o.VerifiedBuild
FROM gossip_menu_option o JOIN (
 SELECT 31010 AS custom_menu,6228 AS base UNION ALL SELECT 31040,1629 UNION ALL SELECT 31050,5851
) m ON o.MenuID=m.custom_menu WHERE o.OptionID=90 AND @plr_entry_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS additive_options_expected_3;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=3,1,0);
INSERT INTO conditions (SourceTypeOrReferenceId,SourceGroup,SourceEntry,SourceId,ElseGroup,ConditionTypeOrReference,ConditionTarget,ConditionValue1,ConditionValue2,ConditionValue3,NegativeCondition,ErrorType,ErrorTextId,ScriptName,Comment)
SELECT c.SourceTypeOrReferenceId,m.base,c.SourceEntry,c.SourceId,c.ElseGroup,c.ConditionTypeOrReference,c.ConditionTarget,c.ConditionValue1,c.ConditionValue2,c.ConditionValue3,c.NegativeCondition,c.ErrorType,c.ErrorTextId,c.ScriptName,c.Comment
FROM conditions c JOIN (
 SELECT 31010 AS custom_menu,6228 AS base UNION ALL SELECT 31040,1629 UNION ALL SELECT 31050,5851
) m ON c.SourceGroup=m.custom_menu WHERE c.SourceTypeOrReferenceId=15 AND c.SourceEntry=90 AND @plr_entry_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS additive_conditions_expected_7;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=7,1,0);
-- These two NPCs had only questgiver flag 2. Add gossip bit, preserving questgiver.
-- Ordinary quest list remains prepared by the core. Test non-participants and spawn-level flag overrides.
UPDATE creature_template SET npcflag=npcflag|1, gossip_menu_id=CASE entry WHEN 11823 THEN 31020 WHEN 10428 THEN 31030 END
WHERE entry IN (11823,10428) AND @plr_entry_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS new_gossip_npcs_expected_2;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=2,1,0);
SELECT entry,name,gossip_menu_id,npcflag,ScriptName FROM creature_template WHERE entry IN (3057,5769,7875,11823,10428);
SELECT * FROM gossip_menu_option WHERE MenuID IN (5851,1629,6228,31020,31030) ORDER BY MenuID,OptionID;


-- ===== 06_trainer_price_preview.sql | blob 8640a578f123529ac2f268d593ad7fa3bf516696 =====
-- The Rite of the Eternal Plains | CosmicCuddle
-- DEVELOPMENT PREVIEW ONLY, not an automatic migration.
-- Disposable assembled world copy, InnoDB, single session, no concurrent writers.
-- Stop on any error or failed precondition. Do not deploy this price independently.
-- Final release requires the native Q9-reward gate on both listing and purchase,
-- all quest dependencies, and regression tests for the shared trainer.
SET @plr_trainer_ok := (@plr_batch_ok=1 AND (
 (SELECT COUNT(*) FROM trainer_spell WHERE SpellId IN (90067,90068,90069))=1
 AND (SELECT COUNT(*) FROM trainer_spell WHERE TrainerId=37 AND SpellId=90068
  AND MoneyCost=1000000 AND ReqSkillLine=0 AND ReqSkillRank=0
  AND ReqAbility1=90067 AND ReqAbility2=0 AND ReqAbility3=0
  AND ReqLevel=40 AND VerifiedBuild=0)=1
 AND (SELECT COUNT(*) FROM creature_default_trainer WHERE TrainerId=37)=5
 AND (SELECT COUNT(*) FROM creature_default_trainer WHERE TrainerId=37
  AND CreatureId IN (3690,4732,4752,4773,7953))=5
 AND (SELECT COUNT(*) FROM creature_default_trainer WHERE CreatureId=3690)=1
 AND (SELECT COUNT(*) FROM spell_ranks WHERE first_spell_id IN (90067,90068,90069)
  OR spell_id IN (90067,90068,90069))=2
 AND (SELECT COUNT(*) FROM spell_ranks WHERE first_spell_id=90067 AND
  ((spell_id=90067 AND `rank`=1) OR (spell_id=90068 AND `rank`=2)))=2
 AND (SELECT COUNT(*) FROM playercreateinfo_spell_custom WHERE Spell IN (90067,90068,90069))=1
 AND (SELECT COUNT(*) FROM playercreateinfo_spell_custom WHERE Spell=90067 AND racemask=32 AND classmask=0)=1
 AND (SELECT COUNT(*) FROM quest_template WHERE ID=91008 AND AllowableRaces=32 AND MinLevel=40)=1
));
SELECT DATABASE() AS selected_schema,@plr_trainer_ok AS all_preconditions_passed;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_trainer_ok=1,1,0);
UPDATE trainer_spell SET MoneyCost=150000
WHERE TrainerId=37 AND SpellId=90068 AND MoneyCost=1000000 AND @plr_trainer_ok=1 AND @plr_batch_ok=1;
SET @plr_rows := ROW_COUNT();
SET @plr_world_affected := @plr_world_affected + @plr_rows;
SELECT @plr_rows AS changed_rows_expected_1;
SET @plr_batch_ok := IF(@plr_batch_ok=1 AND @plr_rows=1,1,0);
SELECT * FROM trainer_spell WHERE SpellId=90068;
-- Intentionally no persistent changes. Never replace ROLLBACK with COMMIT to deploy.


SET @plr_first_install_ok := COALESCE(@plr_batch_ok,0);
-- Recompute the actual world state before COMMIT using the same expected snapshot.
DELETE FROM plr_verify_results;
-- item_template: scope count plus exact expected rows, including defaults.
SET @plr_table := 'item_template';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_item_template);
SET @plr_installed := (SELECT COUNT(*) FROM item_template WHERE entry BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_item_template e WHERE EXISTS (SELECT 1 FROM item_template a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('item_template',4,@plr_generated,@plr_installed,@plr_matches);

-- creature_loot_template: scope count plus exact expected rows, including defaults.
SET @plr_table := 'creature_loot_template';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_creature_loot_template);
SET @plr_installed := (SELECT COUNT(*) FROM creature_loot_template WHERE Item BETWEEN 91000 AND 91003);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_creature_loot_template e WHERE EXISTS (SELECT 1 FROM creature_loot_template a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('creature_loot_template',10,@plr_generated,@plr_installed,@plr_matches);

-- creature_template: scope count plus exact expected rows, including defaults.
SET @plr_table := 'creature_template';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_creature_template);
SET @plr_installed := (SELECT COUNT(*) FROM creature_template WHERE entry BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_creature_template e WHERE EXISTS (SELECT 1 FROM creature_template a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('creature_template',7,@plr_generated,@plr_installed,@plr_matches);

-- creature_template_model: scope count plus exact expected rows, including defaults.
SET @plr_table := 'creature_template_model';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_creature_template_model);
SET @plr_installed := (SELECT COUNT(*) FROM creature_template_model WHERE CreatureID BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_creature_template_model e WHERE EXISTS (SELECT 1 FROM creature_template_model a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('creature_template_model',7,@plr_generated,@plr_installed,@plr_matches);

-- creature_equip_template: scope count plus exact expected rows, including defaults.
SET @plr_table := 'creature_equip_template';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_creature_equip_template);
SET @plr_installed := (SELECT COUNT(*) FROM creature_equip_template WHERE CreatureID BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_creature_equip_template e WHERE EXISTS (SELECT 1 FROM creature_equip_template a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('creature_equip_template',1,@plr_generated,@plr_installed,@plr_matches);

-- npc_text: scope count plus exact expected rows, including defaults.
SET @plr_table := 'npc_text';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_npc_text);
SET @plr_installed := (SELECT COUNT(*) FROM npc_text WHERE ID BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_npc_text e WHERE EXISTS (SELECT 1 FROM npc_text a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('npc_text',22,@plr_generated,@plr_installed,@plr_matches);

-- gossip_menu: scope count plus exact expected rows, including defaults.
SET @plr_table := 'gossip_menu';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_gossip_menu);
SET @plr_installed := (SELECT COUNT(*) FROM gossip_menu WHERE (MenuID BETWEEN 31000 AND 31099 OR TextID BETWEEN 91000 AND 91099));
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_gossip_menu e WHERE EXISTS (SELECT 1 FROM gossip_menu a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('gossip_menu',22,@plr_generated,@plr_installed,@plr_matches);

-- quest_template: scope count plus exact expected rows, including defaults.
SET @plr_table := 'quest_template';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_quest_template);
SET @plr_installed := (SELECT COUNT(*) FROM quest_template WHERE ID BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_quest_template e WHERE EXISTS (SELECT 1 FROM quest_template a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('quest_template',9,@plr_generated,@plr_installed,@plr_matches);

-- quest_template_addon: scope count plus exact expected rows, including defaults.
SET @plr_table := 'quest_template_addon';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_quest_template_addon);
SET @plr_installed := (SELECT COUNT(*) FROM quest_template_addon WHERE ID BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_quest_template_addon e WHERE EXISTS (SELECT 1 FROM quest_template_addon a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('quest_template_addon',9,@plr_generated,@plr_installed,@plr_matches);

-- quest_offer_reward: scope count plus exact expected rows, including defaults.
SET @plr_table := 'quest_offer_reward';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_quest_offer_reward);
SET @plr_installed := (SELECT COUNT(*) FROM quest_offer_reward WHERE ID BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_quest_offer_reward e WHERE EXISTS (SELECT 1 FROM quest_offer_reward a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('quest_offer_reward',9,@plr_generated,@plr_installed,@plr_matches);

-- conditions: scope count plus exact expected rows, including defaults.
SET @plr_table := 'conditions';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_conditions);
SET @plr_installed := (SELECT COUNT(*) FROM conditions WHERE ((SourceTypeOrReferenceId=19 AND SourceEntry BETWEEN 91000 AND 91099) OR (SourceTypeOrReferenceId=15 AND (SourceGroup BETWEEN 31000 AND 31099 OR (SourceGroup IN (5851,1629,6228) AND SourceEntry=90)))));
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_conditions e WHERE EXISTS (SELECT 1 FROM conditions a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('conditions',59,@plr_generated,@plr_installed,@plr_matches);

-- creature_queststarter: scope count plus exact expected rows, including defaults.
SET @plr_table := 'creature_queststarter';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_creature_queststarter);
SET @plr_installed := (SELECT COUNT(*) FROM creature_queststarter WHERE quest BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_creature_queststarter e WHERE EXISTS (SELECT 1 FROM creature_queststarter a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('creature_queststarter',11,@plr_generated,@plr_installed,@plr_matches);

-- creature_questender: scope count plus exact expected rows, including defaults.
SET @plr_table := 'creature_questender';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_creature_questender);
SET @plr_installed := (SELECT COUNT(*) FROM creature_questender WHERE quest BETWEEN 91000 AND 91099);
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_creature_questender e WHERE EXISTS (SELECT 1 FROM creature_questender a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('creature_questender',11,@plr_generated,@plr_installed,@plr_matches);

-- gossip_menu_option: scope count plus exact expected rows, including defaults.
SET @plr_table := 'gossip_menu_option';
SELECT GROUP_CONCAT(CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') ORDER BY SEQ_IN_INDEX SEPARATOR ' AND ') INTO @plr_pk
FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table AND INDEX_NAME='PRIMARY';
SELECT GROUP_CONCAT(
 CASE WHEN DATA_TYPE IN ('char','varchar','tinytext','text','mediumtext','longtext','enum','set','binary','varbinary','tinyblob','blob','mediumblob','longblob')
 THEN CONCAT('BINARY a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> BINARY e.`',REPLACE(COLUMN_NAME,'`','``'),'`')
 ELSE CONCAT('a.`',REPLACE(COLUMN_NAME,'`','``'),'` <=> e.`',REPLACE(COLUMN_NAME,'`','``'),'`') END
 ORDER BY ORDINAL_POSITION SEPARATOR ' AND ') INTO @plr_columns
FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=@plr_table;
SET @plr_generated := (SELECT COUNT(*) FROM plr_exp_gossip_menu_option);
SET @plr_installed := (SELECT COUNT(*) FROM gossip_menu_option WHERE (MenuID BETWEEN 31000 AND 31099 OR (MenuID IN (5851,1629,6228) AND OptionID=90)));
SET @plr_matches := NULL;
SET @plr_query := CONCAT('SELECT COUNT(*) INTO @plr_matches FROM plr_exp_gossip_menu_option e WHERE EXISTS (SELECT 1 FROM gossip_menu_option a WHERE ',@plr_pk,' AND ',@plr_columns,')');
PREPARE plr_verify_stmt FROM @plr_query;
EXECUTE plr_verify_stmt;
DEALLOCATE PREPARE plr_verify_stmt;
INSERT INTO plr_verify_results VALUES ('gossip_menu_option',20,@plr_generated,@plr_installed,@plr_matches);


-- Preserve dependencies not owned by the migration; no mutation.
SET @plr_external_ok := (
 (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE()
  AND TABLE_NAME IN ('item_template','creature_loot_template','creature_template','creature_template_model','creature_equip_template','npc_text','gossip_menu','quest_template','quest_template_addon','quest_offer_reward','quest_request_items','creature_queststarter','creature_questender','conditions','gossip_menu_option','trainer_spell','creature_default_trainer','spell_ranks','playercreateinfo_spell_custom') AND ENGINE='InnoDB')=19
 AND (SELECT COUNT(*) FROM item_template WHERE (entry=13464 AND displayid=24690) OR (entry=45197 AND displayid=58200) OR (entry=4092 AND displayid=4433) OR (entry=3168 AND displayid=6629))=4
 AND (SELECT COUNT(*) FROM item_template WHERE entry IN (8831,4589))=2
 AND (SELECT COUNT(*) FROM item_template WHERE entry=2495 AND displayid=7310)=1
 AND (SELECT COUNT(*) FROM creature_template_model WHERE CreatureID=2984 AND CreatureDisplayID=3815)=1
 AND (SELECT COUNT(*) FROM creature_template WHERE
 (entry=7726 AND name='Grimtotem Naturalist' AND lootid=7726) OR (entry=5254 AND name='Woodpaw Mystic' AND lootid=5254)
 OR (entry=780 AND name='Skullsplitter Mystic' AND lootid=780) OR (entry=670 AND name='Skullsplitter Witch Doctor' AND lootid=670)
 OR (entry=5419 AND name='Glasshide Basilisk' AND lootid=5419) OR (entry=5420 AND name='Glasshide Gazer' AND lootid=5420)
 OR (entry=5421 AND name='Glasshide Petrifier' AND lootid=5421))=7
 AND (SELECT COUNT(*) FROM creature_template WHERE lootid IN (7726,5254,780,670,5419,5420,5421))=7
 AND (SELECT COUNT(DISTINCT Entry) FROM creature_loot_template WHERE Entry IN (7726,5254,780,670,5419,5420,5421))=7
 AND NOT EXISTS (SELECT 1 FROM creature_loot_template WHERE Entry IN (5419,5420,5421) AND GroupId=1 AND Item NOT IN (91002,91003))
 AND (SELECT COUNT(*) FROM creature_template WHERE (entry=5286 AND name='Longtooth Runner') OR (entry=4658 AND name='Maraudine Stormer') OR (entry=4659 AND name='Maraudine Marauder'))=3
 AND (SELECT COUNT(*) FROM creature_template WHERE
 (entry=3057 AND name='Cairne Bloodhoof' AND gossip_menu_id=5851 AND npcflag=3 AND ScriptName='npc_cairne_bloodhoof')
 OR (entry=5769 AND name='Arch Druid Hamuul Runetotem' AND gossip_menu_id=1629 AND npcflag=3 AND ScriptName='' AND AIName='')
 OR (entry=7875 AND name='Hadoken Swiftstrider' AND gossip_menu_id=6228 AND npcflag=3 AND ScriptName='' AND AIName='')
 OR (entry=3690 AND name='Kar Stormsinger' AND (npcflag&2)=2))=4
 AND (SELECT COUNT(*) FROM creature_template WHERE gossip_menu_id IN (5851,1629,6228))=3
 AND NOT EXISTS (SELECT 1 FROM creature_template WHERE gossip_menu_id BETWEEN 31000 AND 31099 AND NOT ((entry=91000 AND gossip_menu_id=31000) OR (entry=11823 AND gossip_menu_id=31020) OR (entry=10428 AND gossip_menu_id=31030)))
 AND (SELECT COUNT(*) FROM gossip_menu WHERE MenuID IN (5851,1629,6228))=3
 AND NOT EXISTS (SELECT 1 FROM gossip_menu_option WHERE MenuID IN (1629,6228) AND OptionID<>90)
 AND (SELECT COUNT(*) FROM gossip_menu_option WHERE MenuID=5851 AND OptionID=0 AND ActionMenuID=5852)=1
 AND NOT EXISTS (SELECT 1 FROM conditions WHERE SourceTypeOrReferenceId=14 AND SourceGroup BETWEEN 31000 AND 31099)
 AND NOT EXISTS (SELECT 1 FROM quest_request_items WHERE ID BETWEEN 91000 AND 91099)
 AND (SELECT COUNT(*) FROM trainer_spell WHERE SpellId IN (90067,90068,90069))=1
 AND (SELECT COUNT(*) FROM creature_default_trainer WHERE TrainerId=37)=5
 AND (SELECT COUNT(*) FROM creature_default_trainer WHERE TrainerId=37 AND CreatureId IN (3690,4732,4752,4773,7953))=5
 AND (SELECT COUNT(*) FROM creature_default_trainer WHERE CreatureId=3690)=1
 AND (SELECT COUNT(*) FROM spell_ranks WHERE first_spell_id IN (90067,90068,90069) OR spell_id IN (90067,90068,90069))=2
 AND (SELECT COUNT(*) FROM spell_ranks WHERE first_spell_id=90067 AND ((spell_id=90067 AND `rank`=1) OR (spell_id=90068 AND `rank`=2)))=2
 AND (SELECT COUNT(*) FROM playercreateinfo_spell_custom WHERE Spell IN (90067,90068,90069))=1
 AND (SELECT COUNT(*) FROM playercreateinfo_spell_custom WHERE Spell=90067 AND racemask=32 AND classmask=0)=1);

SET @plr_generated_ok := (SELECT COUNT(*) FROM plr_verify_results WHERE expected_rows=generated_rows)=14;
SET @plr_owned_exact := (SELECT COUNT(*) FROM plr_verify_results WHERE expected_rows=generated_rows AND expected_rows=installed_rows AND expected_rows=exact_matches)=14;
SET @plr_owned_empty := (SELECT COUNT(*) FROM plr_verify_results WHERE installed_rows=0)=14;
SET @plr_npc_before := (SELECT COUNT(*) FROM creature_template WHERE entry IN (11823,10428) AND ((entry=11823 AND name='Vark Battlescar') OR (entry=10428 AND name='Motega Firemane')) AND npcflag=2 AND gossip_menu_id=0 AND ScriptName='' AND AIName='')=2;
SET @plr_npc_after := (SELECT COUNT(*) FROM creature_template WHERE ((entry=11823 AND name='Vark Battlescar' AND gossip_menu_id=31020) OR (entry=10428 AND name='Motega Firemane' AND gossip_menu_id=31030)) AND npcflag=3 AND ScriptName='' AND AIName='')=2;
SET @plr_price := (SELECT MoneyCost FROM trainer_spell WHERE TrainerId=37 AND SpellId=90068 AND ReqSkillLine=0 AND ReqSkillRank=0 AND ReqAbility1=90067 AND ReqAbility2=0 AND ReqAbility3=0 AND ReqLevel=40 AND VerifiedBuild=0);

SET @plr_success := IF(@plr_external_ok=1 AND @plr_generated_ok=1 AND @plr_owned_exact=1 AND @plr_npc_after=1 AND @plr_price=150000 AND ((@plr_mode='INSTALL' AND @plr_first_install_ok=1 AND @plr_world_affected=204) OR (@plr_mode='REPLAY' AND @plr_world_affected=0)),1,0);
SELECT @plr_mode AS plr_mode, @plr_world_affected AS affected_world_rows, @plr_success AS plr_success;
SET @plr_finish := IF(@plr_success=1,'COMMIT','DO 0');
PREPARE plr_finish_stmt FROM @plr_finish;
EXECUTE plr_finish_stmt;
DEALLOCATE PREPARE plr_finish_stmt;
ROLLBACK;
INSERT INTO plr_verify_guard SELECT 1 FROM DUAL WHERE @plr_success<>1;
DROP TEMPORARY TABLE plr_exp_gossip_menu_option_src;
DROP TEMPORARY TABLE plr_exp_conditions_src;
DROP TEMPORARY TABLE plr_exp_item_template;
DROP TEMPORARY TABLE plr_exp_creature_loot_template;
DROP TEMPORARY TABLE plr_exp_creature_template;
DROP TEMPORARY TABLE plr_exp_creature_template_model;
DROP TEMPORARY TABLE plr_exp_creature_equip_template;
DROP TEMPORARY TABLE plr_exp_npc_text;
DROP TEMPORARY TABLE plr_exp_gossip_menu;
DROP TEMPORARY TABLE plr_exp_quest_template;
DROP TEMPORARY TABLE plr_exp_quest_template_addon;
DROP TEMPORARY TABLE plr_exp_quest_offer_reward;
DROP TEMPORARY TABLE plr_exp_conditions;
DROP TEMPORARY TABLE plr_exp_creature_queststarter;
DROP TEMPORARY TABLE plr_exp_creature_questender;
DROP TEMPORARY TABLE plr_exp_gossip_menu_option;
DROP TEMPORARY TABLE plr_verify_results;
DROP TEMPORARY TABLE plr_verify_guard;
