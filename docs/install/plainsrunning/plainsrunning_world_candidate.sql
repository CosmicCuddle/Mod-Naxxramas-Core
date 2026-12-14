-- Naxxramas Plainsrunning | DEVELOPMENT ONLY | 13 December 2026
-- Author/owner: CosmicCuddle. Review on a disposable acore_world copy only.
-- Requires candidate Spell.dbc with 90067 and 90068. Select test world schema first.
-- No trainer changes, character migration, or movement mechanics in this file.
-- Run in one session, with no concurrent writers. Stop on SQL errors.
-- The checks below permit exact existing entries, but reject conflicting mappings.
START TRANSACTION;
SET @pr_conflicts := (
  SELECT COUNT(*) FROM spell_ranks
  WHERE (first_spell_id IN (90067,90068,90069) OR spell_id IN (90067,90068,90069))
    AND NOT ((first_spell_id=90067 AND spell_id=90067 AND `rank`=1)
          OR (first_spell_id=90067 AND spell_id=90068 AND `rank`=2))
) + (
  SELECT COUNT(*) FROM playercreateinfo_spell_custom
  WHERE Spell IN (90067,90068,90069)
    AND NOT (racemask=32 AND classmask=0 AND Spell=90067)
);
SELECT DATABASE() AS selected_schema, @pr_conflicts AS conflicting_rows;
INSERT INTO spell_ranks (first_spell_id, spell_id, `rank`)
SELECT 90067,90067,1 FROM DUAL WHERE @pr_conflicts=0
AND NOT EXISTS (SELECT 1 FROM spell_ranks WHERE spell_id=90067);
INSERT INTO spell_ranks (first_spell_id, spell_id, `rank`)
SELECT 90067,90068,2 FROM DUAL WHERE @pr_conflicts=0
AND NOT EXISTS (SELECT 1 FROM spell_ranks WHERE spell_id=90068);
INSERT INTO playercreateinfo_spell_custom (racemask,classmask,Spell,Note)
SELECT 32,0,90067,'Tauren - Plainsrunning' FROM DUAL WHERE @pr_conflicts=0
AND NOT EXISTS (SELECT 1 FROM playercreateinfo_spell_custom WHERE racemask=32 AND classmask=0 AND Spell=90067);
SELECT * FROM spell_ranks WHERE first_spell_id=90067 OR spell_id IN (90067,90068,90069);
SELECT * FROM playercreateinfo_spell_custom WHERE Spell IN (90067,90068,90069);
-- Intentional rollback: preview only, even on success.
ROLLBACK;
