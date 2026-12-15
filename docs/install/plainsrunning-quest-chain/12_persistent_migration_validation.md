# PLR persistent migration validation contract — draft
Owner: CosmicCuddle. Isolated development only, based on Naxx 6ff9341285506b06b6487e3e2d65d0ed8e382236.
The 11_disposable_first_install_candidate.sql file is deliberately outside data/sql. It is not ready to be included in the automatic updater. The original rollback-only preview remains unchanged.

## First-install candidate
All executable SQL statements from SET NAMES through the last trainer preview query match the source preview exactly (excluding blank lines and comments). Eight stage guards, 24 world DML statements and immediate row counts, expected 204 affected rows (201 inserts/3 updates), 19 InnoDB table prerequisites. New session temporary sentinel table and conditional transaction finish: gate true -> prepared COMMIT, gate false -> prepared DO 0, then unconditional ROLLBACK; rejected guard returns duplicate-key error after rollback. No persistent DDL. Both prepared COMMIT and DO are documented on MySQL 8. Validate actual DB dialect, completion_type behavior, reconnect/error handling, temporary-table privilege and batch exit status. Run only in a dedicated disposable session with no --force and no concurrent writers; stop on any SQL error and disconnect. This is source inspection only, not SQL execution.
Reference: https://dev.mysql.com/doc/refman/8.0/en/sql-prepared-statements.html

## Required database execution matrix (not run)
- Wrong schema, non-InnoDB table, missing baseline, stale trainer price, reserved ID collision, altered existing menu/loot: nonzero client exit, no persistent changes.
- Clean fixture: first preview ends rolled back; first-install candidate commits exactly expected rows, unrelated rows byte/value equal, verifies four items, seven creature templates, nine quests, complete links/conditions/gossip, both NPC changes and trainer price.
- Late-stage failure (e.g. trainer mismatch): all earlier data changes rolled back, original price retained.
- Native SQL failure at early/middle/late statement: batch exits nonzero, session closes and transaction rolls back. Check actual updater CLI and settings, not a forced interactive client.
- Immediately rerun candidate: must currently refuse without mutation; NOT final desired replay behavior. Exact post-state verifier still required.
- Completed install but crash before updater ledger record: final migration must recognize exact fully installed state and succeed as no-op, not simply count records or assume hash.
- Partial or altered installation: final migration must refuse with diagnostic, targeted recovery is a separate reviewed/approved process.
- Unchanged auto-update file and recorded hash: updater skip expected. Simulated upstream overwrite: integrity verifier identifies drift; no automatic destructive repair.
- Rebuild/recovery: preserve unrelated rows and legitimate character quest/spell progress, including owner-placed spawn. No broad deletes or REPLACE. Verify actual current schema and migration order across modules, current FAP/Plainsrunning stack, Item.dbc installed and matching, native gates present before activation.

## Blockers before release
Exact full-row post-state comparison for all owned records, safe no-op replay, targeted backup/recovery/rollback, current database schema and runtime, actual CLI/updater success and failure bookkeeping, native build and gameplay acceptance. Do not move draft into auto-discovered directory, alter stable, start worldserver or apply any SQL to production. No SQL executed in this checkpoint.
