-- CosmicCuddle — DISPOSABLE TEST ONLY, not an updater migration.
-- One individually reviewed ordinary Vanilla character, no inferred approval.
-- Caller binds every expected field in the SAME connection/transaction.
-- @commission_review is a fixture gate, NOT evidence of actual owner consent.
-- No REPLACE, no correction of existing rows, no entitlement or provenance grant.
-- Affected rows must be exactly one; otherwise stop and inspect, never retry blindly.
INSERT INTO character_settings(guid,source,data)
SELECT c.guid,'ip_paid_expansion','0 0 0 1 0 0 0 0 '
FROM characters c
WHERE BINARY DATABASE()=BINARY 'ip_schema_review_clean'
  AND @commission_review='SYNTHETIC-REVIEW-ONLY'
  AND @commission_guid>0 AND @commission_account>0
  AND c.guid=@commission_guid AND c.account=@commission_account
  AND c.race=@commission_race AND c.class=@commission_class
  AND c.level=@commission_level AND c.money=@commission_money
  AND c.online=0 AND c.deleteDate IS NULL
  AND @commission_marker_mask BETWEEN 0 AND 127
  AND @commission_marker_mask=COALESCE((
      SELECT BIT_OR(CAST(1 AS UNSIGNED) << (q.quest-66001))
      FROM character_queststatus_rewarded q
      WHERE q.guid=c.guid AND q.active=1 AND q.quest BETWEEN 66001 AND 66018),0)
  AND NOT EXISTS (SELECT 1 FROM character_queststatus_rewarded q
      WHERE q.guid=c.guid AND (q.quest=10259 OR
        (q.quest BETWEEN 66001 AND 66018 AND (q.active IS NULL OR q.active<>1))))
  AND NOT EXISTS (SELECT 1 FROM character_queststatus q
      WHERE q.guid=c.guid AND q.quest IN (66008,10259))
  AND NOT EXISTS (SELECT 1 FROM character_settings s
      WHERE s.guid=c.guid AND s.source='ip_paid_expansion')
  AND NOT EXISTS (SELECT 1 FROM ip_alt_operation o WHERE o.buyer_guid=c.guid)
  AND NOT EXISTS (SELECT 1 FROM ip_alt_active_operation a WHERE a.buyer_guid=c.guid)
  AND NOT EXISTS (SELECT 1 FROM ip_alt_travel t WHERE t.buyer_guid=c.guid)
  AND NOT EXISTS (SELECT 1 FROM ip_alt_purchased_milestone m WHERE m.buyer_guid=c.guid)
  AND NOT EXISTS (SELECT 1 FROM cosmic_character_owner_active a WHERE a.guid=c.guid);
