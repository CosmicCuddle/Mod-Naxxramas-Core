-- Review fixture only. Native listener scripts are not registered.
-- 100% native dispatch, one script-owned 10% roll per eligible cast/attack.
-- 45s character cooldown lives in script, not a removable aura.
START TRANSACTION;
INSERT INTO spell_proc
(SpellId,SchoolMask,SpellFamilyName,SpellFamilyMask0,SpellFamilyMask1,SpellFamilyMask2,ProcFlags,SpellTypeMask,SpellPhaseMask,HitMask,AttributesMask,DisableEffectsMask,ProcsPerMinute,Chance,Cooldown,Charges)
SELECT candidate.* FROM (
 SELECT 90116 AS SpellId,0 AS SchoolMask,0 AS SpellFamilyName,0 AS SpellFamilyMask0,0 AS SpellFamilyMask1,0 AS SpellFamilyMask2,87312 AS ProcFlags,3 AS SpellTypeMask,2 AS SpellPhaseMask,3 AS HitMask,0 AS AttributesMask,0 AS DisableEffectsMask,0 AS ProcsPerMinute,100 AS Chance,0 AS Cooldown,0 AS Charges
 UNION ALL SELECT 90119,0,0,0,0,0,20,1,2,3,0,0,0,100,0,0
) AS candidate
CROSS JOIN (SELECT COUNT(*) AS conflicts FROM spell_proc WHERE ABS(SpellId) IN (90116,90119)) AS guard
WHERE guard.conflicts=0;
SELECT ROW_COUNT() AS proc_fixture_rows;
INSERT INTO spell_script_names (spell_id,ScriptName)
SELECT candidate.* FROM (
 SELECT 90116 AS spell_id,'spell_naxx_rfc_set_listener' AS ScriptName
 UNION ALL SELECT 90119,'spell_naxx_rfc_set_listener'
) AS candidate
CROSS JOIN (SELECT COUNT(*) AS conflicts FROM spell_script_names WHERE ABS(spell_id) IN (90116,90119) OR ScriptName='spell_naxx_rfc_set_listener') AS guard
WHERE guard.conflicts=0;
SELECT ROW_COUNT() AS listener_fixture_rows;
ROLLBACK;
