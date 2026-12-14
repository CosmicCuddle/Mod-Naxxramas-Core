-- The Rite of the Eternal Plains | CosmicCuddle
-- Development integrity checker, canonical preview blob 203776ca31be3942b5717f715a166fbc8c6d654e.
-- NO persistent writes. Fresh connection; use selected world schema.
-- Temporary expected tables are created and dropped in this session only.
-- Compare explicit managed fields; omitted schema defaults are not comprehensively audited.
-- Unexpected rows, missing dependencies and changes require review; no automatic repair.
SET NAMES utf8mb4;
SET @plr_cairne := 3057;
CREATE TEMPORARY TABLE plr_expected_item_template LIKE item_template;
CREATE TEMPORARY TABLE plr_expected_creature_loot_template LIKE creature_loot_template;
CREATE TEMPORARY TABLE plr_expected_creature_template LIKE creature_template;
CREATE TEMPORARY TABLE plr_expected_creature_template_model LIKE creature_template_model;
CREATE TEMPORARY TABLE plr_expected_creature_equip_template LIKE creature_equip_template;
CREATE TEMPORARY TABLE plr_expected_npc_text LIKE npc_text;
CREATE TEMPORARY TABLE plr_expected_gossip_menu LIKE gossip_menu;
CREATE TEMPORARY TABLE plr_expected_quest_template LIKE quest_template;
CREATE TEMPORARY TABLE plr_expected_quest_template_addon LIKE quest_template_addon;
CREATE TEMPORARY TABLE plr_expected_quest_offer_reward LIKE quest_offer_reward;
CREATE TEMPORARY TABLE plr_expected_conditions LIKE conditions;
CREATE TEMPORARY TABLE plr_expected_creature_queststarter LIKE creature_queststarter;
CREATE TEMPORARY TABLE plr_expected_creature_questender LIKE creature_questender;
CREATE TEMPORARY TABLE plr_expected_gossip_menu_option LIKE gossip_menu_option;
INSERT INTO plr_expected_item_template
(entry,`class`,subclass,name,displayid,Quality,BuyPrice,SellPrice,InventoryType,AllowableClass,AllowableRace,
 ItemLevel,RequiredLevel,stackable,bonding)
SELECT v.entry,v.itemclass,0,v.name,v.displayid,v.quality,0,v.sellprice,0,-1,-1,1,0,20,v.bonding
FROM (
    SELECT 91000 AS entry,12 AS itemclass,'Spiritroot' AS name,24690 AS displayid,1 AS quality,0 AS sellprice,4 AS bonding
    UNION ALL SELECT 91001,12,'Seer''s Bark',58200,1,0,4
    UNION ALL SELECT 91002,12,'Glasshide Scales',4433,1,0,4
    UNION ALL SELECT 91003,15,'Cracked Glasshide Scales',6629,0,250,0
) v;

INSERT INTO plr_expected_creature_loot_template (Entry,Item,Reference,Chance,QuestRequired,LootMode,GroupId,MinCount,MaxCount,Comment)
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
) v;

INSERT INTO plr_expected_creature_template
(entry,name,subname,gossip_menu_id,minlevel,maxlevel,faction,npcflag,rank,unit_class,unit_flags,type,
 MovementType,BaseAttackTime,RangeAttackTime,ExperienceModifier)
SELECT 91000,'Elder Stonehoof','Keeper of the Plains',31000,60,60,faction,3,0,1,770,7,0,2000,2000,0
FROM creature_template WHERE entry=2984;

INSERT INTO plr_expected_creature_template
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

INSERT INTO plr_expected_creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability)
SELECT entry,0,3815,1,1 FROM plr_expected_creature_template WHERE entry BETWEEN 91000 AND 91006;

INSERT INTO plr_expected_creature_equip_template (CreatureID,ID,ItemID1,ItemID2,ItemID3)
SELECT 91000,1,2495,0,0 FROM DUAL;

INSERT INTO plr_expected_npc_text (ID,text0_0,text0_1,Probability0)
SELECT 91000,'May the Earth Mother guide your journeys, young one. Remember that wherever your travels take you, the wisdom of our ancestors is never far from you.',
'May the Earth Mother guide your journeys, young one. Remember that wherever your travels take you, the wisdom of our ancestors is never far from you.',1
FROM DUAL;

INSERT INTO plr_expected_gossip_menu (MenuID,TextID) SELECT 31000,91000 FROM DUAL;

INSERT INTO plr_expected_quest_template (ID,QuestType,QuestLevel,MinLevel,AllowableRaces,RewardXPDifficulty,RewardMoney,RewardMoneyDifficulty,Flags,RewardFactionID1,RewardFactionOverride1,LogTitle,LogDescription,QuestDescription,RequiredNpcOrGo1,RequiredNpcOrGo2,RequiredNpcOrGo3,RequiredNpcOrGoCount1,RequiredNpcOrGoCount2,RequiredNpcOrGoCount3,ObjectiveText1,ObjectiveText2,ObjectiveText3,RequiredItemId1,RequiredItemId2,RequiredItemId3,RequiredItemId4,RequiredItemCount1,RequiredItemCount2,RequiredItemCount3,RequiredItemCount4)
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
) v;

INSERT INTO plr_expected_quest_template_addon (ID,PrevQuestID,AllowableClasses,SpecialFlags)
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
) v;

INSERT INTO plr_expected_quest_offer_reward (ID,RewardText)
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
) v;

INSERT INTO plr_expected_conditions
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
) v;

INSERT INTO plr_expected_creature_queststarter (id,quest)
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
) v;

INSERT INTO plr_expected_creature_questender (id,quest)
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
) v;

INSERT INTO plr_expected_npc_text (ID,text0_0,text0_1,Probability0)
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
) v;

INSERT INTO plr_expected_gossip_menu (MenuID,TextID)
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
) v;

INSERT INTO plr_expected_gossip_menu_option (MenuID,OptionID,OptionIcon,OptionText,OptionType,OptionNpcFlag,ActionMenuID)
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
) v;

INSERT INTO plr_expected_conditions (SourceTypeOrReferenceId,SourceGroup,SourceEntry,SourceId,ElseGroup,ConditionTypeOrReference,ConditionTarget,ConditionValue1,ConditionValue2,ConditionValue3,NegativeCondition,Comment)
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
) v;

INSERT INTO plr_expected_gossip_menu_option (MenuID,OptionID,OptionIcon,OptionText,OptionType,OptionNpcFlag,ActionMenuID)
SELECT 31000,1,0,'I am ready to begin the ceremony.',1,1,0 FROM DUAL;

INSERT INTO plr_expected_conditions
(SourceTypeOrReferenceId,SourceGroup,SourceEntry,SourceId,ElseGroup,ConditionTypeOrReference,ConditionTarget,ConditionValue1,ConditionValue2,ConditionValue3,NegativeCondition,Comment)
SELECT 15,31000,1,0,0,9,0,91002,0,0,0,'PLR Q3 active and incomplete' FROM DUAL
UNION ALL SELECT 15,31000,1,0,0,48,0,91002,0,1,1,'PLR Q3 not yet credited' FROM DUAL;

CREATE TEMPORARY TABLE plr_source_gossip_menu_option LIKE plr_expected_gossip_menu_option;
INSERT INTO plr_source_gossip_menu_option SELECT * FROM plr_expected_gossip_menu_option;
INSERT INTO plr_expected_gossip_menu_option
(MenuID,OptionID,OptionIcon,OptionText,OptionBroadcastTextID,OptionType,OptionNpcFlag,ActionMenuID,ActionPoiID,BoxCoded,BoxMoney,BoxText,BoxBroadcastTextID,VerifiedBuild)
SELECT m.base,o.OptionID,o.OptionIcon,o.OptionText,o.OptionBroadcastTextID,o.OptionType,o.OptionNpcFlag,o.ActionMenuID,o.ActionPoiID,o.BoxCoded,o.BoxMoney,o.BoxText,o.BoxBroadcastTextID,o.VerifiedBuild
FROM plr_source_gossip_menu_option o JOIN (
 SELECT 31010 AS custom_menu,6228 AS base UNION ALL SELECT 31040,1629 UNION ALL SELECT 31050,5851
) m ON o.MenuID=m.custom_menu WHERE o.OptionID=90;
DROP TEMPORARY TABLE plr_source_gossip_menu_option;

CREATE TEMPORARY TABLE plr_source_conditions LIKE plr_expected_conditions;

INSERT INTO plr_source_conditions SELECT * FROM plr_expected_conditions;

INSERT INTO plr_expected_conditions (SourceTypeOrReferenceId,SourceGroup,SourceEntry,SourceId,ElseGroup,ConditionTypeOrReference,ConditionTarget,ConditionValue1,ConditionValue2,ConditionValue3,NegativeCondition,ErrorType,ErrorTextId,ScriptName,Comment)
SELECT c.SourceTypeOrReferenceId,m.base,c.SourceEntry,c.SourceId,c.ElseGroup,c.ConditionTypeOrReference,c.ConditionTarget,c.ConditionValue1,c.ConditionValue2,c.ConditionValue3,c.NegativeCondition,c.ErrorType,c.ErrorTextId,c.ScriptName,c.Comment
FROM plr_source_conditions c JOIN (
 SELECT 31010 AS custom_menu,6228 AS base UNION ALL SELECT 31040,1629 UNION ALL SELECT 31050,5851
) m ON c.SourceGroup=m.custom_menu WHERE c.SourceTypeOrReferenceId=15 AND c.SourceEntry=90;

DROP TEMPORARY TABLE plr_source_conditions;

SELECT 'item_template' AS expected_table, COUNT(*) AS expected_rows FROM plr_expected_item_template;
SELECT 'creature_loot_template' AS expected_table, COUNT(*) AS expected_rows FROM plr_expected_creature_loot_template;
SELECT 'creature_template' AS expected_table, COUNT(*) AS expected_rows FROM plr_expected_creature_template;
SELECT 'creature_template_model' AS expected_table, COUNT(*) AS expected_rows FROM plr_expected_creature_template_model;
SELECT 'creature_equip_template' AS expected_table, COUNT(*) AS expected_rows FROM plr_expected_creature_equip_template;
SELECT 'npc_text' AS expected_table, COUNT(*) AS expected_rows FROM plr_expected_npc_text;
SELECT 'gossip_menu' AS expected_table, COUNT(*) AS expected_rows FROM plr_expected_gossip_menu;
SELECT 'quest_template' AS expected_table, COUNT(*) AS expected_rows FROM plr_expected_quest_template;
SELECT 'quest_template_addon' AS expected_table, COUNT(*) AS expected_rows FROM plr_expected_quest_template_addon;
SELECT 'quest_offer_reward' AS expected_table, COUNT(*) AS expected_rows FROM plr_expected_quest_offer_reward;
SELECT 'conditions' AS expected_table, COUNT(*) AS expected_rows FROM plr_expected_conditions;
SELECT 'creature_queststarter' AS expected_table, COUNT(*) AS expected_rows FROM plr_expected_creature_queststarter;
SELECT 'creature_questender' AS expected_table, COUNT(*) AS expected_rows FROM plr_expected_creature_questender;
SELECT 'gossip_menu_option' AS expected_table, COUNT(*) AS expected_rows FROM plr_expected_gossip_menu_option;

SELECT 'item_template' AS table_name, CONCAT_WS(':',e.`entry`) AS record_key,
 CASE WHEN a.`entry` IS NULL THEN 'MISSING' WHEN NOT ((BINARY a.`class` <=> BINARY e.`class`) AND (BINARY a.`subclass` <=> BINARY e.`subclass`) AND (BINARY a.`name` <=> BINARY e.`name`) AND (BINARY a.`displayid` <=> BINARY e.`displayid`) AND (BINARY a.`Quality` <=> BINARY e.`Quality`) AND (BINARY a.`BuyPrice` <=> BINARY e.`BuyPrice`) AND (BINARY a.`SellPrice` <=> BINARY e.`SellPrice`) AND (BINARY a.`InventoryType` <=> BINARY e.`InventoryType`) AND (BINARY a.`AllowableClass` <=> BINARY e.`AllowableClass`) AND (BINARY a.`AllowableRace` <=> BINARY e.`AllowableRace`) AND (BINARY a.`ItemLevel` <=> BINARY e.`ItemLevel`) AND (BINARY a.`RequiredLevel` <=> BINARY e.`RequiredLevel`) AND (BINARY a.`stackable` <=> BINARY e.`stackable`) AND (BINARY a.`bonding` <=> BINARY e.`bonding`)) THEN 'CHANGED' ELSE 'OK' END AS state
FROM plr_expected_item_template e LEFT JOIN item_template a ON a.`entry`=e.`entry`;
SELECT 'item_template' AS table_name, CONCAT_WS(':',a.`entry`) AS record_key, 'UNEXPECTED' AS state
FROM item_template a LEFT JOIN plr_expected_item_template e ON a.`entry`=e.`entry`
WHERE (a.entry BETWEEN 91000 AND 91099) AND e.`entry` IS NULL;

SELECT 'creature_loot_template' AS table_name, CONCAT_WS(':',e.`Entry`,e.`Item`,e.`Reference`,e.`GroupId`) AS record_key,
 CASE WHEN a.`Entry` IS NULL THEN 'MISSING' WHEN NOT ((BINARY a.`Chance` <=> BINARY e.`Chance`) AND (BINARY a.`QuestRequired` <=> BINARY e.`QuestRequired`) AND (BINARY a.`LootMode` <=> BINARY e.`LootMode`) AND (BINARY a.`MinCount` <=> BINARY e.`MinCount`) AND (BINARY a.`MaxCount` <=> BINARY e.`MaxCount`) AND (BINARY a.`Comment` <=> BINARY e.`Comment`)) THEN 'CHANGED' ELSE 'OK' END AS state
FROM plr_expected_creature_loot_template e LEFT JOIN creature_loot_template a ON a.`Entry`=e.`Entry` AND a.`Item`=e.`Item` AND a.`Reference`=e.`Reference` AND a.`GroupId`=e.`GroupId`;
SELECT 'creature_loot_template' AS table_name, CONCAT_WS(':',a.`Entry`,a.`Item`,a.`Reference`,a.`GroupId`) AS record_key, 'UNEXPECTED' AS state
FROM creature_loot_template a LEFT JOIN plr_expected_creature_loot_template e ON a.`Entry`=e.`Entry` AND a.`Item`=e.`Item` AND a.`Reference`=e.`Reference` AND a.`GroupId`=e.`GroupId`
WHERE (a.Item BETWEEN 91000 AND 91003) AND e.`Entry` IS NULL;

SELECT 'creature_template' AS table_name, CONCAT_WS(':',e.`entry`) AS record_key,
 CASE WHEN a.`entry` IS NULL THEN 'MISSING' WHEN NOT ((BINARY a.`name` <=> BINARY e.`name`) AND (BINARY a.`subname` <=> BINARY e.`subname`) AND (BINARY a.`gossip_menu_id` <=> BINARY e.`gossip_menu_id`) AND (BINARY a.`minlevel` <=> BINARY e.`minlevel`) AND (BINARY a.`maxlevel` <=> BINARY e.`maxlevel`) AND (BINARY a.`faction` <=> BINARY e.`faction`) AND (BINARY a.`npcflag` <=> BINARY e.`npcflag`) AND (BINARY a.`rank` <=> BINARY e.`rank`) AND (BINARY a.`unit_class` <=> BINARY e.`unit_class`) AND (BINARY a.`unit_flags` <=> BINARY e.`unit_flags`) AND (BINARY a.`type` <=> BINARY e.`type`) AND (BINARY a.`MovementType` <=> BINARY e.`MovementType`) AND (BINARY a.`BaseAttackTime` <=> BINARY e.`BaseAttackTime`) AND (BINARY a.`RangeAttackTime` <=> BINARY e.`RangeAttackTime`) AND (BINARY a.`ExperienceModifier` <=> BINARY e.`ExperienceModifier`)) THEN 'CHANGED' ELSE 'OK' END AS state
FROM plr_expected_creature_template e LEFT JOIN creature_template a ON a.`entry`=e.`entry`;
SELECT 'creature_template' AS table_name, CONCAT_WS(':',a.`entry`) AS record_key, 'UNEXPECTED' AS state
FROM creature_template a LEFT JOIN plr_expected_creature_template e ON a.`entry`=e.`entry`
WHERE (a.entry BETWEEN 91000 AND 91099) AND e.`entry` IS NULL;

SELECT 'creature_template_model' AS table_name, CONCAT_WS(':',e.`CreatureID`,e.`Idx`) AS record_key,
 CASE WHEN a.`CreatureID` IS NULL THEN 'MISSING' WHEN NOT ((BINARY a.`CreatureDisplayID` <=> BINARY e.`CreatureDisplayID`) AND (BINARY a.`DisplayScale` <=> BINARY e.`DisplayScale`) AND (BINARY a.`Probability` <=> BINARY e.`Probability`)) THEN 'CHANGED' ELSE 'OK' END AS state
FROM plr_expected_creature_template_model e LEFT JOIN creature_template_model a ON a.`CreatureID`=e.`CreatureID` AND a.`Idx`=e.`Idx`;
SELECT 'creature_template_model' AS table_name, CONCAT_WS(':',a.`CreatureID`,a.`Idx`) AS record_key, 'UNEXPECTED' AS state
FROM creature_template_model a LEFT JOIN plr_expected_creature_template_model e ON a.`CreatureID`=e.`CreatureID` AND a.`Idx`=e.`Idx`
WHERE (a.CreatureID BETWEEN 91000 AND 91099) AND e.`CreatureID` IS NULL;

SELECT 'creature_equip_template' AS table_name, CONCAT_WS(':',e.`CreatureID`,e.`ID`) AS record_key,
 CASE WHEN a.`CreatureID` IS NULL THEN 'MISSING' WHEN NOT ((BINARY a.`ItemID1` <=> BINARY e.`ItemID1`) AND (BINARY a.`ItemID2` <=> BINARY e.`ItemID2`) AND (BINARY a.`ItemID3` <=> BINARY e.`ItemID3`)) THEN 'CHANGED' ELSE 'OK' END AS state
FROM plr_expected_creature_equip_template e LEFT JOIN creature_equip_template a ON a.`CreatureID`=e.`CreatureID` AND a.`ID`=e.`ID`;
SELECT 'creature_equip_template' AS table_name, CONCAT_WS(':',a.`CreatureID`,a.`ID`) AS record_key, 'UNEXPECTED' AS state
FROM creature_equip_template a LEFT JOIN plr_expected_creature_equip_template e ON a.`CreatureID`=e.`CreatureID` AND a.`ID`=e.`ID`
WHERE (a.CreatureID BETWEEN 91000 AND 91099) AND e.`CreatureID` IS NULL;

SELECT 'npc_text' AS table_name, CONCAT_WS(':',e.`ID`) AS record_key,
 CASE WHEN a.`ID` IS NULL THEN 'MISSING' WHEN NOT ((BINARY a.`text0_0` <=> BINARY e.`text0_0`) AND (BINARY a.`text0_1` <=> BINARY e.`text0_1`) AND (BINARY a.`Probability0` <=> BINARY e.`Probability0`)) THEN 'CHANGED' ELSE 'OK' END AS state
FROM plr_expected_npc_text e LEFT JOIN npc_text a ON a.`ID`=e.`ID`;
SELECT 'npc_text' AS table_name, CONCAT_WS(':',a.`ID`) AS record_key, 'UNEXPECTED' AS state
FROM npc_text a LEFT JOIN plr_expected_npc_text e ON a.`ID`=e.`ID`
WHERE (a.ID BETWEEN 91000 AND 91099) AND e.`ID` IS NULL;

SELECT 'gossip_menu' AS table_name, CONCAT_WS(':',e.`MenuID`,e.`TextID`) AS record_key,
 CASE WHEN a.`MenuID` IS NULL THEN 'MISSING' WHEN NOT (TRUE) THEN 'CHANGED' ELSE 'OK' END AS state
FROM plr_expected_gossip_menu e LEFT JOIN gossip_menu a ON a.`MenuID`=e.`MenuID` AND a.`TextID`=e.`TextID`;
SELECT 'gossip_menu' AS table_name, CONCAT_WS(':',a.`MenuID`,a.`TextID`) AS record_key, 'UNEXPECTED' AS state
FROM gossip_menu a LEFT JOIN plr_expected_gossip_menu e ON a.`MenuID`=e.`MenuID` AND a.`TextID`=e.`TextID`
WHERE (a.MenuID BETWEEN 31000 AND 31099 OR a.TextID BETWEEN 91000 AND 91099) AND e.`MenuID` IS NULL;

SELECT 'quest_template' AS table_name, CONCAT_WS(':',e.`ID`) AS record_key,
 CASE WHEN a.`ID` IS NULL THEN 'MISSING' WHEN NOT ((BINARY a.`QuestType` <=> BINARY e.`QuestType`) AND (BINARY a.`QuestLevel` <=> BINARY e.`QuestLevel`) AND (BINARY a.`MinLevel` <=> BINARY e.`MinLevel`) AND (BINARY a.`AllowableRaces` <=> BINARY e.`AllowableRaces`) AND (BINARY a.`RewardXPDifficulty` <=> BINARY e.`RewardXPDifficulty`) AND (BINARY a.`RewardMoney` <=> BINARY e.`RewardMoney`) AND (BINARY a.`RewardMoneyDifficulty` <=> BINARY e.`RewardMoneyDifficulty`) AND (BINARY a.`Flags` <=> BINARY e.`Flags`) AND (BINARY a.`RewardFactionID1` <=> BINARY e.`RewardFactionID1`) AND (BINARY a.`RewardFactionOverride1` <=> BINARY e.`RewardFactionOverride1`) AND (BINARY a.`LogTitle` <=> BINARY e.`LogTitle`) AND (BINARY a.`LogDescription` <=> BINARY e.`LogDescription`) AND (BINARY a.`QuestDescription` <=> BINARY e.`QuestDescription`) AND (BINARY a.`RequiredNpcOrGo1` <=> BINARY e.`RequiredNpcOrGo1`) AND (BINARY a.`RequiredNpcOrGo2` <=> BINARY e.`RequiredNpcOrGo2`) AND (BINARY a.`RequiredNpcOrGo3` <=> BINARY e.`RequiredNpcOrGo3`) AND (BINARY a.`RequiredNpcOrGoCount1` <=> BINARY e.`RequiredNpcOrGoCount1`) AND (BINARY a.`RequiredNpcOrGoCount2` <=> BINARY e.`RequiredNpcOrGoCount2`) AND (BINARY a.`RequiredNpcOrGoCount3` <=> BINARY e.`RequiredNpcOrGoCount3`) AND (BINARY a.`ObjectiveText1` <=> BINARY e.`ObjectiveText1`) AND (BINARY a.`ObjectiveText2` <=> BINARY e.`ObjectiveText2`) AND (BINARY a.`ObjectiveText3` <=> BINARY e.`ObjectiveText3`) AND (BINARY a.`RequiredItemId1` <=> BINARY e.`RequiredItemId1`) AND (BINARY a.`RequiredItemId2` <=> BINARY e.`RequiredItemId2`) AND (BINARY a.`RequiredItemId3` <=> BINARY e.`RequiredItemId3`) AND (BINARY a.`RequiredItemId4` <=> BINARY e.`RequiredItemId4`) AND (BINARY a.`RequiredItemCount1` <=> BINARY e.`RequiredItemCount1`) AND (BINARY a.`RequiredItemCount2` <=> BINARY e.`RequiredItemCount2`) AND (BINARY a.`RequiredItemCount3` <=> BINARY e.`RequiredItemCount3`) AND (BINARY a.`RequiredItemCount4` <=> BINARY e.`RequiredItemCount4`)) THEN 'CHANGED' ELSE 'OK' END AS state
FROM plr_expected_quest_template e LEFT JOIN quest_template a ON a.`ID`=e.`ID`;
SELECT 'quest_template' AS table_name, CONCAT_WS(':',a.`ID`) AS record_key, 'UNEXPECTED' AS state
FROM quest_template a LEFT JOIN plr_expected_quest_template e ON a.`ID`=e.`ID`
WHERE (a.ID BETWEEN 91000 AND 91099) AND e.`ID` IS NULL;

SELECT 'quest_template_addon' AS table_name, CONCAT_WS(':',e.`ID`) AS record_key,
 CASE WHEN a.`ID` IS NULL THEN 'MISSING' WHEN NOT ((BINARY a.`PrevQuestID` <=> BINARY e.`PrevQuestID`) AND (BINARY a.`AllowableClasses` <=> BINARY e.`AllowableClasses`) AND (BINARY a.`SpecialFlags` <=> BINARY e.`SpecialFlags`)) THEN 'CHANGED' ELSE 'OK' END AS state
FROM plr_expected_quest_template_addon e LEFT JOIN quest_template_addon a ON a.`ID`=e.`ID`;
SELECT 'quest_template_addon' AS table_name, CONCAT_WS(':',a.`ID`) AS record_key, 'UNEXPECTED' AS state
FROM quest_template_addon a LEFT JOIN plr_expected_quest_template_addon e ON a.`ID`=e.`ID`
WHERE (a.ID BETWEEN 91000 AND 91099) AND e.`ID` IS NULL;

SELECT 'quest_offer_reward' AS table_name, CONCAT_WS(':',e.`ID`) AS record_key,
 CASE WHEN a.`ID` IS NULL THEN 'MISSING' WHEN NOT ((BINARY a.`RewardText` <=> BINARY e.`RewardText`)) THEN 'CHANGED' ELSE 'OK' END AS state
FROM plr_expected_quest_offer_reward e LEFT JOIN quest_offer_reward a ON a.`ID`=e.`ID`;
SELECT 'quest_offer_reward' AS table_name, CONCAT_WS(':',a.`ID`) AS record_key, 'UNEXPECTED' AS state
FROM quest_offer_reward a LEFT JOIN plr_expected_quest_offer_reward e ON a.`ID`=e.`ID`
WHERE (a.ID BETWEEN 91000 AND 91099) AND e.`ID` IS NULL;

SELECT 'conditions' AS table_name, CONCAT_WS(':',e.`SourceTypeOrReferenceId`,e.`SourceGroup`,e.`SourceEntry`,e.`SourceId`,e.`ElseGroup`,e.`ConditionTypeOrReference`,e.`ConditionTarget`,e.`ConditionValue1`,e.`ConditionValue2`,e.`ConditionValue3`) AS record_key,
 CASE WHEN a.`SourceTypeOrReferenceId` IS NULL THEN 'MISSING' WHEN NOT ((BINARY a.`NegativeCondition` <=> BINARY e.`NegativeCondition`) AND (BINARY a.`Comment` <=> BINARY e.`Comment`) AND (BINARY a.`ErrorType` <=> BINARY e.`ErrorType`) AND (BINARY a.`ErrorTextId` <=> BINARY e.`ErrorTextId`) AND (BINARY a.`ScriptName` <=> BINARY e.`ScriptName`)) THEN 'CHANGED' ELSE 'OK' END AS state
FROM plr_expected_conditions e LEFT JOIN conditions a ON a.`SourceTypeOrReferenceId`=e.`SourceTypeOrReferenceId` AND a.`SourceGroup`=e.`SourceGroup` AND a.`SourceEntry`=e.`SourceEntry` AND a.`SourceId`=e.`SourceId` AND a.`ElseGroup`=e.`ElseGroup` AND a.`ConditionTypeOrReference`=e.`ConditionTypeOrReference` AND a.`ConditionTarget`=e.`ConditionTarget` AND a.`ConditionValue1`=e.`ConditionValue1` AND a.`ConditionValue2`=e.`ConditionValue2` AND a.`ConditionValue3`=e.`ConditionValue3`;
SELECT 'conditions' AS table_name, CONCAT_WS(':',a.`SourceTypeOrReferenceId`,a.`SourceGroup`,a.`SourceEntry`,a.`SourceId`,a.`ElseGroup`,a.`ConditionTypeOrReference`,a.`ConditionTarget`,a.`ConditionValue1`,a.`ConditionValue2`,a.`ConditionValue3`) AS record_key, 'UNEXPECTED' AS state
FROM conditions a LEFT JOIN plr_expected_conditions e ON a.`SourceTypeOrReferenceId`=e.`SourceTypeOrReferenceId` AND a.`SourceGroup`=e.`SourceGroup` AND a.`SourceEntry`=e.`SourceEntry` AND a.`SourceId`=e.`SourceId` AND a.`ElseGroup`=e.`ElseGroup` AND a.`ConditionTypeOrReference`=e.`ConditionTypeOrReference` AND a.`ConditionTarget`=e.`ConditionTarget` AND a.`ConditionValue1`=e.`ConditionValue1` AND a.`ConditionValue2`=e.`ConditionValue2` AND a.`ConditionValue3`=e.`ConditionValue3`
WHERE ((a.SourceTypeOrReferenceId=19 AND a.SourceEntry BETWEEN 91000 AND 91099) OR (a.SourceTypeOrReferenceId IN (14,15) AND a.SourceGroup BETWEEN 31000 AND 31099) OR (a.SourceTypeOrReferenceId=15 AND a.SourceGroup IN (5851,1629,6228) AND a.SourceEntry=90)) AND e.`SourceTypeOrReferenceId` IS NULL;

SELECT 'creature_queststarter' AS table_name, CONCAT_WS(':',e.`id`,e.`quest`) AS record_key,
 CASE WHEN a.`id` IS NULL THEN 'MISSING' WHEN NOT (TRUE) THEN 'CHANGED' ELSE 'OK' END AS state
FROM plr_expected_creature_queststarter e LEFT JOIN creature_queststarter a ON a.`id`=e.`id` AND a.`quest`=e.`quest`;
SELECT 'creature_queststarter' AS table_name, CONCAT_WS(':',a.`id`,a.`quest`) AS record_key, 'UNEXPECTED' AS state
FROM creature_queststarter a LEFT JOIN plr_expected_creature_queststarter e ON a.`id`=e.`id` AND a.`quest`=e.`quest`
WHERE (a.quest BETWEEN 91000 AND 91099) AND e.`id` IS NULL;

SELECT 'creature_questender' AS table_name, CONCAT_WS(':',e.`id`,e.`quest`) AS record_key,
 CASE WHEN a.`id` IS NULL THEN 'MISSING' WHEN NOT (TRUE) THEN 'CHANGED' ELSE 'OK' END AS state
FROM plr_expected_creature_questender e LEFT JOIN creature_questender a ON a.`id`=e.`id` AND a.`quest`=e.`quest`;
SELECT 'creature_questender' AS table_name, CONCAT_WS(':',a.`id`,a.`quest`) AS record_key, 'UNEXPECTED' AS state
FROM creature_questender a LEFT JOIN plr_expected_creature_questender e ON a.`id`=e.`id` AND a.`quest`=e.`quest`
WHERE (a.quest BETWEEN 91000 AND 91099) AND e.`id` IS NULL;

SELECT 'gossip_menu_option' AS table_name, CONCAT_WS(':',e.`MenuID`,e.`OptionID`) AS record_key,
 CASE WHEN a.`MenuID` IS NULL THEN 'MISSING' WHEN NOT ((BINARY a.`OptionIcon` <=> BINARY e.`OptionIcon`) AND (BINARY a.`OptionText` <=> BINARY e.`OptionText`) AND (BINARY a.`OptionType` <=> BINARY e.`OptionType`) AND (BINARY a.`OptionNpcFlag` <=> BINARY e.`OptionNpcFlag`) AND (BINARY a.`ActionMenuID` <=> BINARY e.`ActionMenuID`) AND (BINARY a.`OptionBroadcastTextID` <=> BINARY e.`OptionBroadcastTextID`) AND (BINARY a.`ActionPoiID` <=> BINARY e.`ActionPoiID`) AND (BINARY a.`BoxCoded` <=> BINARY e.`BoxCoded`) AND (BINARY a.`BoxMoney` <=> BINARY e.`BoxMoney`) AND (BINARY a.`BoxText` <=> BINARY e.`BoxText`) AND (BINARY a.`BoxBroadcastTextID` <=> BINARY e.`BoxBroadcastTextID`) AND (BINARY a.`VerifiedBuild` <=> BINARY e.`VerifiedBuild`)) THEN 'CHANGED' ELSE 'OK' END AS state
FROM plr_expected_gossip_menu_option e LEFT JOIN gossip_menu_option a ON a.`MenuID`=e.`MenuID` AND a.`OptionID`=e.`OptionID`;
SELECT 'gossip_menu_option' AS table_name, CONCAT_WS(':',a.`MenuID`,a.`OptionID`) AS record_key, 'UNEXPECTED' AS state
FROM gossip_menu_option a LEFT JOIN plr_expected_gossip_menu_option e ON a.`MenuID`=e.`MenuID` AND a.`OptionID`=e.`OptionID`
WHERE (a.MenuID BETWEEN 31000 AND 31099 OR (a.MenuID IN (5851,1629,6228) AND a.OptionID=90)) AND e.`MenuID` IS NULL;
SELECT entry,name,npcflag,gossip_menu_id,ScriptName,AIName,
 CASE WHEN (entry=11823 AND name='Vark Battlescar' AND npcflag=3 AND gossip_menu_id=31020 AND ScriptName='' AND AIName='')
 OR (entry=10428 AND name='Motega Firemane' AND npcflag=3 AND gossip_menu_id=31030 AND ScriptName='' AND AIName='')
 OR (entry=3057 AND name='Cairne Bloodhoof' AND gossip_menu_id=5851 AND npcflag=3 AND ScriptName='npc_cairne_bloodhoof')
 OR (entry=5769 AND name='Arch Druid Hamuul Runetotem' AND gossip_menu_id=1629 AND npcflag=3 AND ScriptName='' AND AIName='')
 OR (entry=7875 AND name='Hadoken Swiftstrider' AND gossip_menu_id=6228 AND npcflag=3 AND ScriptName='' AND AIName='') THEN 'OK' ELSE 'CHANGED' END AS state
FROM creature_template WHERE entry IN (11823,10428,3057,5769,7875);
SELECT 'trainer 37 / 90068' AS record_key, IF(COUNT(*)=1,'OK','MISSING_OR_CHANGED') AS state FROM trainer_spell WHERE TrainerId=37 AND SpellId=90068 AND MoneyCost=150000 AND ReqSkillLine=0 AND ReqSkillRank=0 AND ReqAbility1=90067 AND ReqAbility2=0 AND ReqAbility3=0 AND ReqLevel=40 AND VerifiedBuild=0;
SELECT 'reference Elder model/faction' AS record_key,IF((SELECT COUNT(*) FROM creature_template WHERE entry=2984 AND name='Seer Wiserunner' AND faction=104)=1 AND (SELECT COUNT(*) FROM creature_template_model WHERE CreatureID=2984 AND CreatureDisplayID=3815)=1,'OK','MISSING_OR_CHANGED') AS state;
SELECT 'existing Cairne option 0' AS record_key,IF(COUNT(*)=1,'OK','MISSING_OR_CHANGED') AS state FROM gossip_menu_option WHERE MenuID=5851 AND OptionID=0 AND ActionMenuID=5852;
SELECT 'Elder manual spawn' AS record_key,COUNT(*) AS spawn_count FROM creature WHERE id1=91000;
SELECT 'credit-only NPCs must not spawn' AS record_key,COUNT(*) AS unexpected_spawn_count FROM creature WHERE id1 BETWEEN 91001 AND 91006;
SELECT 'unplanned quest request texts' AS record_key,COUNT(*) AS unexpected_count FROM quest_request_items WHERE ID BETWEEN 91000 AND 91099;

DROP TEMPORARY TABLE plr_expected_item_template;
DROP TEMPORARY TABLE plr_expected_creature_loot_template;
DROP TEMPORARY TABLE plr_expected_creature_template;
DROP TEMPORARY TABLE plr_expected_creature_template_model;
DROP TEMPORARY TABLE plr_expected_creature_equip_template;
DROP TEMPORARY TABLE plr_expected_npc_text;
DROP TEMPORARY TABLE plr_expected_gossip_menu;
DROP TEMPORARY TABLE plr_expected_quest_template;
DROP TEMPORARY TABLE plr_expected_quest_template_addon;
DROP TEMPORARY TABLE plr_expected_quest_offer_reward;
DROP TEMPORARY TABLE plr_expected_conditions;
DROP TEMPORARY TABLE plr_expected_creature_queststarter;
DROP TEMPORARY TABLE plr_expected_creature_questender;
DROP TEMPORARY TABLE plr_expected_gossip_menu_option;
