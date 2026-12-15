-- CosmicCuddle: approved quest dialogue revision, no gameplay changes.
SET NAMES utf8mb4;
SET SESSION completion_type=0;
CREATE TEMPORARY TABLE plr_text_guard (id INT PRIMARY KEY) ENGINE=InnoDB;
INSERT INTO plr_text_guard VALUES (1);
START TRANSACTION;
SET @old_obj := 'Bring 3 Purple Lotus, 7 Long Elegant Feathers, 4 Spiritroot and 12 Seer’s Bark to Elder Stonehoof in Bloodhoof Village. Purple Lotus and feathers may be obtained from other travellers. Spiritroot: Grimtotem Naturalists or Woodpaw Mystics, Feralas. Seer’s Bark: Skullsplitter Mystics or Witch Doctors, Stranglethorn Vale.';
SET @old_desc := 'To honour our ancestors, we must prepare offerings for the sacred fire, $N. I require four things.$B$BPurple Lotus grows amongst the old ruins. You may find it at the Ruins of Isildien in the High Wilderness of Feralas, or amongst the troll ruins of Stranglethorn Vale. If you do not gather herbs, seek the aid of a herbalist or purchase the blossoms from another traveller.$B$BIn the High Wilderness, south of the main road through Feralas, hunt the Frayfeather Hippogryphs for their Long Elegant Feathers. The Grimtotem Naturalists in the Grimtotem camps and Woodpaw Mystics in the gnoll camps south of Camp Mojache carry Spiritroot.$B$BIn Stranglethorn Vale, seek the Skullsplitter trolls at their ruins east of the main road, near Zul’Mamwe. Their Mystics and Witch Doctors carry Seer’s Bark.$B$BBring these offerings to me by the sacred fire in Bloodhoof Village. We shall use them to remember those who walked this world before us.';
SET @new_obj := 'Bring 3 Purple Lotus, 7 Long Elegant Feathers, 4 Spiritroot and 12 Seer''s Bark to Elder Stonehoof in Bloodhoof Village.';
SET @new_desc := 'Before you may walk the path of our ancestors, $N, you must first seek their wisdom. Here, before our tribal fire, we shall honour their memory and seek their guidance for the journey ahead.$B$BTo prepare for the rite, we shall need Purple Lotus, Long Elegant Feathers, Spiritroot and Seer''s Bark. With these offerings, I shall prepare the ritual.$B$BSpiritroot can be found amongst the Grimtotem Naturalists and Woodpaw gnolls of Feralas, whilst the mystics and witch doctors of the Skullsplitter tribe in Stranglethorn Vale possess Seer''s Bark.$B$BReturn to me when you have gathered these offerings, so we may begin. May the Earth Mother guide your footsteps.';
SET @text_ok := (BINARY DATABASE()=BINARY 'acore_world'
 AND EXISTS (SELECT 1 FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='quest_template' AND ENGINE='InnoDB')
 AND NOT EXISTS (SELECT 1 FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE() AND EVENT_OBJECT_TABLE='quest_template')
 AND EXISTS (SELECT 1 FROM quest_template WHERE ID=91001 AND BINARY LogTitle=BINARY 'Preparations for the Rite' AND ((BINARY LogDescription=BINARY @old_obj AND BINARY QuestDescription=BINARY @old_desc) OR (BINARY LogDescription=BINARY @new_obj AND BINARY QuestDescription=BINARY @new_desc))));
INSERT INTO plr_text_guard SELECT 1 FROM DUAL WHERE COALESCE(@text_ok,0)<>1;
UPDATE quest_template SET LogDescription=@new_obj, QuestDescription=@new_desc WHERE ID=91001 AND @text_ok=1 AND BINARY LogDescription=BINARY @old_obj AND BINARY QuestDescription=BINARY @old_desc;
SET @text_rows := ROW_COUNT();
SET @text_success := IF(@text_ok=1 AND @text_rows IN (0,1) AND EXISTS (SELECT 1 FROM quest_template WHERE ID=91001 AND BINARY LogDescription=BINARY @new_obj AND BINARY QuestDescription=BINARY @new_desc),1,0);
SET @text_finish := IF(@text_success=1,'COMMIT','ROLLBACK');
PREPARE text_finish FROM @text_finish;
EXECUTE text_finish;
DEALLOCATE PREPARE text_finish;
INSERT INTO plr_text_guard SELECT 1 FROM DUAL WHERE @text_success<>1;
DROP TEMPORARY TABLE plr_text_guard;
