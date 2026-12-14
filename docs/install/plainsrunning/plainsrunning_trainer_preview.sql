-- Naxxramas Plainsrunning | Development preview only | CosmicCuddle
-- Disposable world database only. Single session; stop on SQL errors.
-- Requires candidate Spell.dbc and native NPC/race/feature gating before activation.
-- Trainer 37 is shared. NEVER commit this file or install it without those guards.
START TRANSACTION;
SET @pr_trainer_ok := (
    (SELECT COUNT(*) FROM creature_default_trainer WHERE TrainerId=37)=5
    AND (SELECT COUNT(*) FROM creature_default_trainer
         WHERE TrainerId=37 AND CreatureId IN (3690,4732,4752,4773,7953))=5
    AND (SELECT COUNT(*) FROM trainer_spell WHERE TrainerId=37 AND SpellId=33388
         AND MoneyCost=800000 AND ReqSkillLine=762 AND ReqSkillRank=0
         AND ReqAbility1=0 AND ReqAbility2=0 AND ReqAbility3=0 AND ReqLevel=40)=1
    AND (SELECT COUNT(*) FROM trainer_spell WHERE TrainerId=37 AND SpellId=33391
         AND MoneyCost=10000000 AND ReqSkillLine=762 AND ReqSkillRank=75
         AND ReqAbility1=0 AND ReqAbility2=0 AND ReqAbility3=0 AND ReqLevel=60)=1
    AND NOT EXISTS (SELECT 1 FROM trainer_spell WHERE SpellId IN (90067,90068,90069)
        AND NOT (TrainerId=37 AND SpellId=90068 AND MoneyCost=1000000
         AND ReqSkillLine=0 AND ReqSkillRank=0 AND ReqAbility1=90067
         AND ReqAbility2=0 AND ReqAbility3=0 AND ReqLevel=40 AND VerifiedBuild=0))
);
SELECT DATABASE() AS selected_schema, @pr_trainer_ok AS snapshot_checks_passed;
INSERT INTO trainer_spell
(TrainerId,SpellId,MoneyCost,ReqSkillLine,ReqSkillRank,ReqAbility1,ReqAbility2,ReqAbility3,ReqLevel,VerifiedBuild)
SELECT 37,90068,1000000,0,0,90067,0,0,40,0 FROM DUAL
WHERE @pr_trainer_ok=1
AND NOT EXISTS (SELECT 1 FROM trainer_spell WHERE TrainerId=37 AND SpellId=90068);
SELECT * FROM trainer_spell WHERE TrainerId=37 OR SpellId IN (90067,90068,90069);
-- The preview does not change trainer assignments or existing riding rows.
ROLLBACK;
