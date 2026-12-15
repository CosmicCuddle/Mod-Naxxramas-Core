-- CosmicCuddle | The Path of Shu'halo | ancestral spirits
-- SUPERSEDED by 27_ancestral_ritual_forward_candidate.sql for release planning.
-- Historical rollback-only preview; not a release candidate.
-- No persistent spawn, gossip, loot, quest, player or DBC changes.
-- Requires existing Elder Stonehoof and migrations 00-05.
-- Refuse any existing template, spawn or known dependent row; replay policy
-- and full schema/DBC compatibility must be validated before promotion.
START TRANSACTION;
SET @spirit_ok := (
 (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE()
 AND TABLE_NAME IN ('creature_template','creature_template_model') AND ENGINE='InnoDB')=2
 AND NOT EXISTS (SELECT 1 FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA=DATABASE()
 AND EVENT_OBJECT_TABLE IN ('creature_template','creature_template_model'))
 AND (SELECT COUNT(*) FROM creature_template WHERE entry=91000 AND BINARY name=BINARY 'Elder Stonehoof' AND faction>0)=1
 AND NOT EXISTS (SELECT 1 FROM creature_template WHERE entry IN (91007,91008,91009))
 AND NOT EXISTS (SELECT 1 FROM creature_template_model WHERE CreatureID IN (91007,91008,91009))
 AND NOT EXISTS (SELECT 1 FROM creature_equip_template WHERE CreatureID IN (91007,91008,91009))
 AND NOT EXISTS (SELECT 1 FROM creature WHERE id1 IN (91007,91008,91009) OR id2 IN (91007,91008,91009) OR id3 IN (91007,91008,91009))
 AND NOT EXISTS (SELECT 1 FROM creature_queststarter WHERE id IN (91007,91008,91009))
 AND NOT EXISTS (SELECT 1 FROM creature_questender WHERE id IN (91007,91008,91009))
 AND (SELECT COUNT(DISTINCT CreatureDisplayID) FROM creature_template_model WHERE CreatureDisplayID IN (2083,14496,4513))=3
);
SELECT @spirit_ok AS preconditions_passed;
INSERT INTO creature_template
(entry,name,subname,minlevel,maxlevel,faction,npcflag,rank,unit_class,unit_flags,type,
 MovementType,BaseAttackTime,RangeAttackTime,ExperienceModifier)
SELECT v.entry,v.name,'Ancestral Spirit',60,60,e.faction,0,0,1,770,7,0,2000,2000,0
FROM creature_template e CROSS JOIN (
 SELECT 91007 AS entry,'Tahok Thunderhorn' AS name
 UNION ALL SELECT 91008,'Kahan Plainswalker'
 UNION ALL SELECT 91009,'Mahala Earthsong'
) v WHERE e.entry=91000 AND @spirit_ok=1;
SET @spirit_templates := ROW_COUNT();
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability)
SELECT v.entry,0,v.display_id,1,1 FROM (
 SELECT 91007 AS entry,2083 AS display_id
 UNION ALL SELECT 91008,14496
 UNION ALL SELECT 91009,4513
) v WHERE @spirit_ok=1 AND @spirit_templates=3;
SET @spirit_models := ROW_COUNT();
SELECT @spirit_ok AS preconditions_passed,@spirit_templates AS expected_three_templates,
 @spirit_models AS expected_three_models;
SELECT entry,name,subname,faction,npcflag,unit_flags FROM creature_template WHERE entry IN (91007,91008,91009);
SELECT CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability FROM creature_template_model WHERE CreatureID IN (91007,91008,91009);
ROLLBACK;
