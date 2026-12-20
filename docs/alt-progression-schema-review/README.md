# Alt Progression — character schema review (2026-12-17)

Owner: CosmicCuddle. **Development-only; not approved for production.**

The adjacent `character_schema_candidate.sql` consolidates the exact six current disposable-harness schema definitions, with source pins and blob hashes. The legacy authorization and fresh-event observation tables are included in the validated consolidated DDL; runtime authority remains unverified. It deliberately lives outside `data/sql` until the runtime design, production preflight, updater compatibility and migration tests are complete.

## Scope and restrictions

- 27 additive InnoDB table definitions. No fixture rows, balance changes, receipt commissioning, grants, backfill, deletes or drops.
- Includes shared operation/active-slot/reference/travel/provenance/resolution tables and the current managed ownership/journal dependencies. The final release may narrow this set only after proving all runtime dependencies.
- Existing `characters`, `character_settings`, `character_queststatus` and `character_queststatus_rewarded` are not altered.
- The existing Vezrath display-name SQL remains separate.
- Requires verified MySQL 8.0.16+ CHECK enforcement, strict SQL mode, correct schema permissions, exact key/column compatibility and no conflicting tables or triggers. Do not import into a live database or an owner backup.
- MySQL DDL implicitly commits. A partial migration cannot be treated as rolled back, and `CREATE TABLE IF NOT EXISTS` must not hide a collision.

## Review and deployment gates

1. Verify the final matched Core/IP/Character Services/Playerbots revisions and schema dependency inventory. Review the original production database schema through read-only inspection, not a guessed structure.
2. Check that all 27 candidate names are absent; if any exist, stop and compare definitions, constraints and contents. Do not overwrite or drop them.
3. Verify the candidate on a newly created disposable database using the exact supported server version, strict mode, keys and constraints. Test interrupted DDL, safe restart/refusal, updater bookkeeping and schema presence checks.
4. Resolve first-use and legacy receipt commissioning separately. Missing, malformed or ambiguous receipts remain unknown; no blanket unpaid receipt creation or automatic refunds.
5. Complete actual gameplay, reference provenance, writer exclusion, owner reconciliation and restart recovery. The schema does not provide these by itself.
6. Obtain owner approval for production build, migration and commissioning. Take and verify a restorable source/build/config/character database backup before any live SQL. Retain paid features OFF until acceptance tests pass.
7. Promote only the reviewed schema to the Naxxramas Core updater, with a unique update name and compatibility record. Keep the candidate history.

## Rollback

Before production, document a tested restore procedure from the verified pre-migration backup. After any real purchase, do not drop tables, discard journals, or restore individual gold/receipt rows in isolation. Stop sales and reconcile payment, progression and receipt state under the owner-approved recovery plan. No automated downgrade is supplied.

## Legacy eligibility authorization

The additional `ip_alt_legacy_authorization` candidate is empty by design. Only a separately reviewed, owner-approved audit may authorize a specific character/account, ceiling, revision and audit reference. Reference approval does not establish earned final boss completion: the two optional final-milestone bits require independent evidence of actual Kel'Thuzad or Kil'jaeden completion. No automatic promotion from raw markers, purchased stages or imported records. Revocation prevents further eligibility and must not remove settled purchases. The audit writer, identity/lifecycle review and complete natural evidence path are outstanding. No real approvals have been inserted.

## Fresh-event observations

`ip_alt_event_observation` is an append-only diagnostic candidate, not reference or expansion authority. Fresh callbacks are captured separately from previously loaded settings. The ordinary full-save transaction appends a guarded observation after character/quest writes; missing ownership or rewarded marker (and the actual quest reward for a quest event) inserts nothing. Duplicate saves retain the original timestamp. No historical import or automatic authorization. Producer legitimacy (including GM intervention, custom encounters and GUID lifecycle), save/restart testing and actual earned authorization remain release gates. Missing schema skips the observation append; deployed schema must not be altered while the realm is active.

## Current status

Exact source DDL has been consolidated for review. Earlier disposable test runs exercised the previous 17 table definitions separately. The exact 19-table package passed disposable migration workflow #50491526155 (Core ddead98, Naxx 67e4e24, manifest 34423a2). No updater or production action is authorised.


## Read-only preflight (DEV-01, 2026-12-19)

`schema_preflight.sql` reports version/strict/foreign-key settings (CHECK enforcement needs a separate disposable constraint test), collisions with all 19 candidate names (including case variants), base-table engine/column/primary-key mismatches, receipt collation, triggers and potentially conflicting foreign-key names. It reads only schema metadata, not character identities or receipt data. Source base definitions verified at Core `ddead98be68e5f489a8768f791693afc4c8e12b7`; candidate DDL source blob hashes remain unchanged at that Core and IP `a265b7328de01dd323402c1b89f20c21bc797c3d`. Run on a disposable restored copy only, with the expected schema selected and MySQL 8.0.16+; missing metadata privileges, unsupported settings, any SQL error, any mismatch or collision is a stop-and-review condition. Empty result sets do not prove permissions, external writer absence, updater compatibility or migration success. Inspect all results manually. No automatic repair or promotion. After a partial import, do not rerun blindly: preserve evidence, compare exact DDL and existing contents; rebuild the disposable copy rather than drop production tables. Preflight passed on both fresh disposable schemas in #50491526155. No owner action or production migration requested.


## Disposable migration validation runner

`validate_disposable_schema.py` is restricted to the existing GitHub-hosted isolated test branch. It creates two fresh test-only databases on the local runner, imports the exact pinned Core base and seven character updates, executes preflight metadata checks, tests partial-DDL collision refusal, applies the exact consolidated 19-table candidate, and exercises CHECK/FK/unique enforcement without leaving seed or character rows. It never accesses a production DB, installs a worldserver, or promotes the candidate into the updater. Initial runner passed in #50491526155; subsequent synthetic commissioning extension is untested until its next isolated run. Runtime and actual updater acceptance remain separate.


## Individually reviewed unpaid receipt — staging-only candidate

`commission_unpaid_receipt_candidate.sql` is an insert-only, deliberately disposable-schema-bound test of commissioning a missing canonical unpaid receipt for one explicitly identified ordinary Vanilla character. It refuses a stale account/race/class/level/money/marker snapshot, online or deleted character, existing receipt (including case variants), raw stage 8+, Into the Breach evidence, active entry quests, inactive markers, purchase history, or managed owner. A synthetic review token is not authorization and no real character is selected. The runner exercises refusal, exact canonical bytes, replay, and preservation of unrelated character/quest/settings records. This candidate must never be copied into the updater or run on production: owner-approved individual dispositions, verified account type/race/start/access and external writer exclusion, actual restore/relog testing, a reviewed production adapter and explicit activation remain mandatory. Testdruid and Nyxipha are not commissioned by this test. No legacy authority or paid access granted.


## MA2 natural authority review extension (2026-12-19)

The previously validated 19-table package is unchanged byte-for-byte in its original source sections (Core and IP source blobs rechecked against Core `7281a42` and IP `2309b79`). The two natural-authority definitions from IP `2309b794c1dee1d700097803c7a8e356ec6d3eb6`, blob `e4a28d5485c994adf6bb4a02bc5d19a656bbfc69`, are appended verbatim. DEV-00 #61 decision 7874656099 permits fresh disposable MySQL validation only; standalone constraints passed #50539550324. Preflight now includes both natural tables and existing FK namespace. The consolidated 21-table package and partial natural-table collision check require a fresh isolated validation. No updater registration, production adoption, backfill, commissioning or certified writer. Natural authority remains unqualified until actual trusted provenance, atomic save, exact debit binding, transfer protection and gameplay acceptance are implemented. Previous 19-table validation references above are historical; they do not verify this extension.


## Forward-only trust replacement (2026-12-19)
DEV-00 #61 decision 7876441987 authorizes the six-table alternative in a fresh disposable environment only. IP `c6b067b104d1e212366eb7303486b599b4540078` blob `52bd3b7935282a10f88bd2a05ee7f88bc2f9ae4f` passed isolated MySQL workflow #50553184677. The original 19-table package remains byte-identical in its source sections; replace the prior two-table natural definitions with the exact six-table candidate, for 25 total. This is a pre-adoption review alternative, not a migration of an existing two-table deployment. Preflight recognizes all six names and trust/natural FK namespaces. Synthetic cross-package checks must pass before further acceptance. Actual generation lifecycle, canonical origin, exact protected save, administrative gates, reader and quote integration, external restore domain registry and gameplay remain outstanding. No production updater, activation, backfill, real commissioning or automatic grant. Historical 19/21-table records are not proof of the 25-table package.

## Retained allocation and settlement intent integration (2026-12-20)

The previous 25 table definitions are preserved verbatim. The two tested Core DDL definitions at `e6924eafd68094d06aee595b8c43e567a7eb868d` are appended verbatim: allocation blob `7d303ce6b1826dab2f7751ca6735321a88f81df6`, settlement blob `54f4c8d54ae3bd834c5f39733cc3c3c3dff8e2c0`. Runtime disposable workflow #50692361753 passed both audited recovery paths; the consolidated 27-table package requires its own fresh migration validation.

State 0 is unresolved; state 1 is reserved for original acknowledged execution; state 2 records an independently audited recovery disposition (allocation: exact uncredited abort; settlement: exact already committed effect). A state-2 row is not a reconstructed acknowledgement, and missing/ambiguous outcomes remain blocked. The retained payload, owner and original identities must never be discarded. Runtime accounts must not receive DELETE privilege on either intent table. No automatic clearance, retry, seed, receipt backfill or activation.

Preflight covers both new table names and triggers. The isolated runner verifies all 27 empty tables, both retained-intent CHECK/unique constraints, partial-schema collisions, and earlier base-table and individual receipt fixture tests. Root-only synthetic fixture cleanup is not a recovery mechanism. This is still a review package outside the updater: verify actual installed schema, deployment tuple, external writer exclusion, privilege policy, recovery runbook, backup/restore and actual gameplay before promotion. Do not treat a fresh-schema test as an upgrade plan for a partially installed or existing schema. No production migration is authorized.
