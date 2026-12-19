# Alt Progression — character schema review (2026-12-17)

Owner: CosmicCuddle. **Development-only; not approved for production.**

The adjacent `character_schema_candidate.sql` consolidates the exact three current disposable-harness schema definitions, with source pins and blob hashes. The newly added legacy authorization and fresh-event observation tables have not yet been tested. It deliberately lives outside `data/sql` until the runtime design, production preflight, updater compatibility and migration tests are complete.

## Scope and restrictions

- 19 additive InnoDB table definitions. No fixture rows, balance changes, receipt commissioning, grants, backfill, deletes or drops.
- Includes shared operation/active-slot/reference/travel/provenance/resolution tables and the current managed ownership/journal dependencies. The final release may narrow this set only after proving all runtime dependencies.
- Existing `characters`, `character_settings`, `character_queststatus` and `character_queststatus_rewarded` are not altered.
- The existing Vezrath display-name SQL remains separate.
- Requires verified MySQL 8.0.16+ CHECK enforcement, strict SQL mode, correct schema permissions, exact key/column compatibility and no conflicting tables or triggers. Do not import into a live database or an owner backup.
- MySQL DDL implicitly commits. A partial migration cannot be treated as rolled back, and `CREATE TABLE IF NOT EXISTS` must not hide a collision.

## Review and deployment gates

1. Verify the final matched Core/IP/Character Services/Playerbots revisions and schema dependency inventory. Review the original production database schema through read-only inspection, not a guessed structure.
2. Check that all 19 candidate names are absent; if any exist, stop and compare definitions, constraints and contents. Do not overwrite or drop them.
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

Exact source DDL has been consolidated for review. Earlier disposable test runs exercised the previous 17 table definitions separately. The new 19-table package, including the legacy authorization and event observation candidates, has not been tested as a migration, and no updater or production action is authorised.


## Read-only preflight (DEV-01, 2026-12-19)

`schema_preflight.sql` reports version/strict/foreign-key settings (CHECK enforcement needs a separate disposable constraint test), collisions with all 19 candidate names (including case variants), base-table engine/column/primary-key mismatches, receipt collation, triggers and potentially conflicting foreign-key names. It reads only schema metadata, not character identities or receipt data. Source base definitions verified at Core `ddead98be68e5f489a8768f791693afc4c8e12b7`; candidate DDL source blob hashes remain unchanged at that Core and IP `a265b7328de01dd323402c1b89f20c21bc797c3d`. Run on a disposable restored copy only, with the expected schema selected and MySQL 8.0.16+; missing metadata privileges, unsupported settings, any SQL error, any mismatch or collision is a stop-and-review condition. Empty result sets do not prove permissions, external writer absence, updater compatibility or migration success. Inspect all results manually. No automatic repair or promotion. After a partial import, do not rerun blindly: preserve evidence, compare exact DDL and existing contents; rebuild the disposable copy rather than drop production tables. This script is source-reviewed only, not yet executed on MySQL. No owner action or production migration requested.


## Disposable migration validation runner

`validate_disposable_schema.py` is restricted to the existing GitHub-hosted isolated test branch. It creates two fresh test-only databases on the local runner, imports the exact pinned Core base and seven character updates, executes preflight metadata checks, tests partial-DDL collision refusal, applies the exact consolidated 19-table candidate, and exercises CHECK/FK/unique enforcement without leaving seed or character rows. It never accesses a production DB, installs a worldserver, or promotes the candidate into the updater. New runner is source-only pending approved workflow invocation; no database test result is claimed yet. Runtime and actual updater acceptance remain separate.
