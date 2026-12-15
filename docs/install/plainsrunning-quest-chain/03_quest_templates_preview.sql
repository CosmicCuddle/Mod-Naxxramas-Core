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
SET NAMES utf8mb4;
START TRANSACTION;
SET @plr_quests_ok := (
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
);
SELECT DATABASE() AS selected_schema,@plr_quests_ok AS all_preconditions_passed;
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
) v WHERE @plr_quests_ok=1;
SELECT ROW_COUNT() AS quest_rows_expected_9;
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
) v WHERE @plr_quests_ok=1;
SELECT ROW_COUNT() AS addon_rows_expected_9;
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
) v WHERE @plr_quests_ok=1;
SELECT ROW_COUNT() AS reward_text_rows_expected_9;
-- Branch Q5–Q7 and shared Q8 require additional conditions; PrevQuestID=0 is deliberate here.
SELECT ID,LogTitle,QuestLevel,MinLevel,AllowableRaces,RewardXPDifficulty,RewardFactionOverride1 FROM quest_template WHERE ID BETWEEN 91000 AND 91008 ORDER BY ID;
SELECT SUM(RewardFactionOverride1)/100 AS base_reputation_target_195 FROM quest_template WHERE ID BETWEEN 91000 AND 91008;
ROLLBACK;
