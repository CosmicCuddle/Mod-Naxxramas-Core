-- REVIEW ONLY: requires exact matched module build and Spell.dbc.
-- Never run against production. Rollback-only SQL fixture.
START TRANSACTION;
INSERT INTO `spell_script_names` (`spell_id`, `ScriptName`)
SELECT candidate.spell_id, candidate.ScriptName
FROM (
    SELECT 90100 AS spell_id, 'spell_naxx_rfc_boss_area_proc' AS ScriptName
    UNION ALL SELECT 90101, 'spell_naxx_rfc_boss_area_proc'
    UNION ALL SELECT 90104, 'spell_naxx_rfc_boss_area_proc'
) AS candidate
CROSS JOIN (
    SELECT COUNT(*) AS conflicts FROM `spell_script_names`
    WHERE `spell_id` IN (90100,90101,90104,-90100,-90101,-90104)
       OR `ScriptName` = 'spell_naxx_rfc_boss_area_proc'
) AS guard
WHERE guard.conflicts = 0;
SELECT ROW_COUNT() AS inserted_binding_fixture_rows;
ROLLBACK;
