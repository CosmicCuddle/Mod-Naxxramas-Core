-- The Path of Our Ancestors | CosmicCuddle
-- Forward migration; optional introductory breadcrumb, not a training requirement.
-- First-install only; unchanged updater ledger skips this file. Forced replay refuses existing records.
-- Run in a dedicated non-force batch against acore_world, with backups and no concurrent writers.
SET NAMES utf8mb4;
SET SESSION completion_type=0;
CREATE TEMPORARY TABLE plr_intro_guard (id INT PRIMARY KEY) ENGINE=InnoDB;
INSERT INTO plr_intro_guard VALUES (1);
START TRANSACTION;
SET @intro_base := (
 BINARY DATABASE()=BINARY 'acore_world'
 AND (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME IN ('quest_template','quest_template_addon','quest_offer_reward','creature_queststarter','creature_questender') AND ENGINE='InnoDB')=5
 AND NOT EXISTS (SELECT 1 FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE() AND EVENT_OBJECT_TABLE IN ('quest_template','quest_template_addon','quest_offer_reward','creature_queststarter','creature_questender'))
 AND (SELECT COUNT(*) FROM creature_template WHERE ((entry=3690 AND name='Kar Stormsinger') OR (entry=3057 AND name='Cairne Bloodhoof')) AND (npcflag & 2)=2)=2
 AND EXISTS (SELECT 1 FROM quest_template WHERE ID=91000 AND LogTitle='A Rite of Passage' AND AllowableRaces=32)
 AND EXISTS (SELECT 1 FROM creature_queststarter WHERE id=3057 AND quest=91000)

);
SET @intro_empty := (1=1 AND NOT EXISTS (SELECT 1 FROM quest_template WHERE ID=91100)
 AND NOT EXISTS (SELECT 1 FROM quest_template_addon WHERE ID=91100)
 AND NOT EXISTS (SELECT 1 FROM quest_offer_reward WHERE ID=91100)
 AND NOT EXISTS (SELECT 1 FROM quest_request_items WHERE ID=91100)
 AND NOT EXISTS (SELECT 1 FROM creature_queststarter WHERE quest=91100)
 AND NOT EXISTS (SELECT 1 FROM creature_questender WHERE quest=91100)
 AND NOT EXISTS (SELECT 1 FROM gameobject_queststarter WHERE quest=91100)
 AND NOT EXISTS (SELECT 1 FROM gameobject_questender WHERE quest=91100)
 AND NOT EXISTS (SELECT 1 FROM conditions WHERE SourceTypeOrReferenceId=19 AND SourceEntry=91100)
);
SET @intro_ok := IF(@intro_base=1 AND @intro_empty=1,1,0);
INSERT INTO plr_intro_guard SELECT 1 FROM DUAL WHERE COALESCE(@intro_ok,0)<>1;
INSERT INTO quest_template (ID,QuestType,QuestLevel,MinLevel,AllowableRaces,RewardXPDifficulty,RewardMoney,RewardMoneyDifficulty,Flags,LogTitle,LogDescription,QuestDescription)
SELECT 91100,2,39,39,32,0,0,0,256,'The Path of Our Ancestors','Speak with Cairne Bloodhoof on the Elder Rise in Thunder Bluff.','You have grown strong, young one, but mastering the plains requires more than strength and speed.$B$BOur ancestors followed a sacred path before earning the right to run freely across the land.$B$BSeek out Cairne Bloodhoof on the Elder Rise in Thunder Bluff. He will guide you on the journey ahead.$B$BMay the Earth Mother watch over you.' FROM DUAL WHERE @intro_ok=1;
SET @intro_n1:=ROW_COUNT();
INSERT INTO quest_template_addon (ID,PrevQuestID,NextQuestID,BreadcrumbForQuestId,AllowableClasses,SpecialFlags)
SELECT 91100,0,0,91000,0,320 FROM DUAL WHERE @intro_ok=1;
SET @intro_n2:=ROW_COUNT();
INSERT INTO quest_offer_reward (ID,RewardText)
SELECT 91100,'Kar has sent you to me? Then perhaps the time has come for you to learn the ways of our ancestors, $N.' FROM DUAL WHERE @intro_ok=1;
SET @intro_n3:=ROW_COUNT();
INSERT INTO creature_queststarter (id,quest) SELECT 3690,91100 FROM DUAL WHERE @intro_ok=1;
SET @intro_n4:=ROW_COUNT();
INSERT INTO creature_questender (id,quest) SELECT 3057,91100 FROM DUAL WHERE @intro_ok=1;
SET @intro_n5:=ROW_COUNT();
SET @intro_success:=IF(@intro_ok=1 AND @intro_n1=1 AND @intro_n2=1 AND @intro_n3=1 AND @intro_n4=1 AND @intro_n5=1,1,0);
SELECT @intro_success AS breadcrumb_success, @intro_n1+@intro_n2+@intro_n3+@intro_n4+@intro_n5 AS affected_rows;
SET @intro_finish:=IF(@intro_success=1,'COMMIT','ROLLBACK');
PREPARE intro_finish FROM @intro_finish;
EXECUTE intro_finish;
DEALLOCATE PREPARE intro_finish;
INSERT INTO plr_intro_guard SELECT 1 FROM DUAL WHERE @intro_success<>1;
DROP TEMPORARY TABLE plr_intro_guard;
