-- The Rite of the Eternal Plains | CosmicCuddle | planner v1.5 pp.6,10,11,22
-- DEVELOPMENT PREVIEW ONLY; assembled disposable world copy; InnoDB.
-- Reserved conversation menus only; entry integration in 08 and native credit adapter required.
-- Opening greetings are provisional bridging text, not recovered planner dialogue.
-- Existing NPC menus, flags and AI are untouched. Verify $N substitutions in client gossip.
-- All PLR options use list ID 90, not Cairne's existing action 0. Native credit adapter handles final selections.
SET NAMES utf8mb4;
START TRANSACTION;
SET @plr_gossip_ok := (
 NOT EXISTS (SELECT 1 FROM gossip_menu WHERE (MenuID BETWEEN 31010 AND 31012 OR MenuID BETWEEN 31020 AND 31022 OR MenuID BETWEEN 31030 AND 31032 OR MenuID BETWEEN 31040 AND 31045 OR MenuID BETWEEN 31050 AND 31055) OR (TextID BETWEEN 91010 AND 91012 OR TextID BETWEEN 91020 AND 91022 OR TextID BETWEEN 91030 AND 91032 OR TextID BETWEEN 91040 AND 91045 OR TextID BETWEEN 91050 AND 91055))
 AND NOT EXISTS (SELECT 1 FROM gossip_menu_option WHERE (MenuID BETWEEN 31010 AND 31012 OR MenuID BETWEEN 31020 AND 31022 OR MenuID BETWEEN 31030 AND 31032 OR MenuID BETWEEN 31040 AND 31045 OR MenuID BETWEEN 31050 AND 31055))
 AND NOT EXISTS (SELECT 1 FROM npc_text WHERE (ID BETWEEN 91010 AND 91012 OR ID BETWEEN 91020 AND 91022 OR ID BETWEEN 91030 AND 91032 OR ID BETWEEN 91040 AND 91045 OR ID BETWEEN 91050 AND 91055))
 AND NOT EXISTS (SELECT 1 FROM conditions WHERE SourceTypeOrReferenceId IN (14,15) AND (SourceGroup BETWEEN 31010 AND 31012 OR SourceGroup BETWEEN 31020 AND 31022 OR SourceGroup BETWEEN 31030 AND 31032 OR SourceGroup BETWEEN 31040 AND 31045 OR SourceGroup BETWEEN 31050 AND 31055))
 AND (SELECT COUNT(*) FROM quest_template WHERE ID=91003 AND RequiredNpcOrGo1=91002 AND RequiredNpcOrGo2=91003 AND RequiredNpcOrGo3=91004 AND RequiredNpcOrGoCount1=1 AND RequiredNpcOrGoCount2=1 AND RequiredNpcOrGoCount3=1)=1
 AND (SELECT COUNT(*) FROM quest_template WHERE ID=91007 AND RequiredNpcOrGo1=91005 AND RequiredNpcOrGo2=91006 AND RequiredNpcOrGoCount1=1 AND RequiredNpcOrGoCount2=1)=1
);
SELECT DATABASE() AS selected_schema,@plr_gossip_ok AS all_preconditions_passed;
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
) v WHERE @plr_gossip_ok=1;
SELECT ROW_COUNT() AS npc_text_expected_21;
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
) v WHERE @plr_gossip_ok=1;
SELECT ROW_COUNT() AS gossip_menu_expected_21;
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
) v WHERE @plr_gossip_ok=1;
SELECT ROW_COUNT() AS gossip_menu_option_expected_16;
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
) v WHERE @plr_gossip_ok=1;
SELECT ROW_COUNT() AS conditions_expected_37;

-- Final selection (menu, option) -> credit entry:
-- 31011,90 -> 91002; 31021,90 -> 91003; 31031,90 -> 91004
-- 31044,90 -> 91005; 31054,90 -> 91006 (Hamuul must be credited first).
-- Credit actions and base NPC entry options intentionally omitted.
-- Validate expected NPC, stage and distance, quest state, prior credit, no duplicate credit.
ROLLBACK;
