-- CosmicCuddle: read-only historical eligibility review.
-- Execute ONLY against a restored disposable copy of the character DB.
-- One row per active character. No names, login details or account secrets.
-- No new tables needed, no DDL/DML, no authorization or backfill.
-- Raw hidden markers and historic receipts do NOT certify earned boss kills.
-- Review only relevant candidates with owner; retain actual evidence/audit refs.
SELECT c.guid AS character_guid,
       c.account AS account_id,
       COALESCE((SELECT MAX(q.quest-66000)
          FROM character_queststatus_rewarded q
          WHERE q.guid=c.guid AND q.active=1 AND q.quest BETWEEN 66001 AND 66018),0) AS recorded_raw_stage,
       COALESCE((SELECT BIT_OR(CAST(1 AS UNSIGNED) << (q.quest-66001))
          FROM character_queststatus_rewarded q
          WHERE q.guid=c.guid AND q.active=1 AND q.quest BETWEEN 66001 AND 66018),0) AS active_marker_mask,
       (SELECT COUNT(*) FROM character_queststatus_rewarded q
          WHERE q.guid=c.guid AND q.quest BETWEEN 66001 AND 66018 AND (q.active IS NULL OR q.active<>1)) AS inactive_marker_count,
       EXISTS (SELECT 1 FROM character_queststatus_rewarded q
          WHERE q.guid=c.guid AND q.quest=10259 AND q.active=1) AS into_the_breach_rewarded,
       (SELECT COUNT(*) FROM character_settings s
          WHERE s.guid=c.guid AND s.source='ip_paid_expansion') AS receipt_row_count,
       (SELECT COUNT(*) FROM character_settings s
          WHERE s.guid=c.guid AND BINARY s.source=BINARY 'ip_paid_expansion') AS exact_receipt_source_count,
       (SELECT CASE WHEN COUNT(*)=1 THEN MAX(HEX(s.data)) ELSE NULL END
          FROM character_settings s
          WHERE s.guid=c.guid AND s.source='ip_paid_expansion') AS receipt_raw_hex
FROM characters c
WHERE c.deleteDate IS NULL
ORDER BY c.account,c.guid;
