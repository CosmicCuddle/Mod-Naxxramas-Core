-- Naxxramas Plainsrunning | Development preview only | CosmicCuddle
-- Disposable character database only. Single session; stop on SQL errors.
-- Baseline: pinned Core character schema, NOT verified installed schema.
-- Test while worldserver is stopped; no concurrent character writers.
-- Requires collision clearance, candidate DBC and native feature completion.
-- Race 6 = Tauren. SPEC_MASK_ALL = 255 in pinned Core Player.h.
-- Preserve existing Rank 1 and Rank 2 records, including their spec masks.
START TRANSACTION;
SELECT DATABASE() AS selected_schema;
SELECT COUNT(*) AS eligible_missing_both_ranks
FROM characters AS c
WHERE c.race=6 AND c.account>0 AND (c.deleteDate IS NULL OR c.deleteDate=0)
AND NOT EXISTS (SELECT 1 FROM character_spell AS s
                WHERE s.guid=c.guid AND s.spell IN (90067,90068));
INSERT INTO character_spell (guid,spell,specMask)
SELECT c.guid,90067,255 FROM characters AS c
WHERE c.race=6 AND c.account>0 AND (c.deleteDate IS NULL OR c.deleteDate=0)
AND NOT EXISTS (SELECT 1 FROM character_spell AS s
                WHERE s.guid=c.guid AND s.spell IN (90067,90068));
SELECT ROW_COUNT() AS preview_inserted;
SELECT COUNT(*) AS remaining_eligible_missing_both_ranks
FROM characters AS c
WHERE c.race=6 AND c.account>0 AND (c.deleteDate IS NULL OR c.deleteDate=0)
AND NOT EXISTS (SELECT 1 FROM character_spell AS s
                WHERE s.guid=c.guid AND s.spell IN (90067,90068));
ROLLBACK;
