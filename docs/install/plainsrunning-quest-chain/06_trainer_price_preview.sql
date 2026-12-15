-- The Rite of the Eternal Plains | CosmicCuddle
-- DEVELOPMENT PREVIEW ONLY, not an automatic migration.
-- Disposable assembled world copy, InnoDB, single session, no concurrent writers.
-- Stop on any error or failed precondition. Do not deploy this price independently.
-- Final release requires the native Q9-reward gate on both listing and purchase,
-- all quest dependencies, and regression tests for the shared trainer.
START TRANSACTION;
SET @plr_trainer_ok := (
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
);
SELECT DATABASE() AS selected_schema,@plr_trainer_ok AS all_preconditions_passed;
UPDATE trainer_spell SET MoneyCost=150000
WHERE TrainerId=37 AND SpellId=90068 AND MoneyCost=1000000 AND @plr_trainer_ok=1;
SELECT ROW_COUNT() AS changed_rows_expected_1;
SELECT * FROM trainer_spell WHERE SpellId=90068;
-- Intentionally no persistent changes. Never replace ROLLBACK with COMMIT to deploy.
ROLLBACK;
