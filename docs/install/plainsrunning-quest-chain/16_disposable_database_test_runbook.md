# PLR database execution gate — isolated test runbook
Owner: CosmicCuddle. The Rite of the Eternal Plains.
Candidate: a2f3bb77c41221302b0271979f44529f89fcfa07; 15_disposable_replay_migration.sql blob 7dbcef8379032e2b460c732caaf648df232c024d.
This is a test specification, not permission to execute on production. Native build evidence is separate (PR #379, run 49423862314). No live startup, deployment or stable merge.

## Environment and authorisation
Use a dedicated disposable MySQL instance, or separately authorised disposable schemas on an isolated test host, with a dedicated account restricted to those schemas. Never use production credentials, never start worldserver against these schemas, never import into acore_world or any live database. Require fresh schema name plr_rite_test_<unique_suffix>, no other writers, backup of original source fixture and explicit authorisation for test DB creation. Do not publish private dumps or account details. Preserve all existing databases, builds and branches. Record actual client/server product/version, SQL mode, character set, default completion_type, table engines, primary keys and triggers for the 19 affected/reference tables, schema defaults and source revision. Verify CREATE TEMPORARY TABLES and transaction behavior. Candidate rejects visible triggers on its 15 owned tables; independently verify metadata visibility and absence of triggers; any trigger requires review before executing the candidate; no blind assumption that temporary reconstruction matches its effects. Use a fresh batch client for each invocation, no --force. Capture stdout, stderr and exit code. Test on current owner-confirmed Plainsrunning baseline including spell ranks, trainer price 1000000 and NPC/menu/loot data; the unmodified upstream world database alone is insufficient.

## Test cases
| ID | Starting fixture | Action | Required result |
| --- | --- | --- | --- |
| T01 | Clean owner-compatible world clone | Run 09 rollback preview | all_stages_passed_expected_1=1; 24 expected DML counts; entire persistent world unchanged |
| T02 | Same clean fixture | Run exact 15 candidate | INSTALL, plr_success=1, client exit 0; affected_world_rows=204; 201 inserts and 3 scoped updates; full post-state matches |
| T03 | T02 installed | Run exact 15 candidate again | REPLAY, plr_success=1, exit 0; affected_world_rows=0; all 24 world DML counts zero; entire persistent world unchanged |
| T04 | T02 installed, no corresponding update ledger entry | Simulate retry by running exact 15 | Same no-op replay; no manual change to updater ledger |
| T05 | Separate clone of installed fixture missing one owned item or quest | Run 15 | REFUSE, nonzero exit; unchanged from deliberately damaged starting state |
| T06 | Separate clone with correct row counts but an altered quest reward or gossip text | Run 15 | REFUSE, nonzero exit; no additional writes |
| T07 | Separate baseline clone with reserved custom ID collision | Run 15 | REFUSE, nonzero exit; collision and all unrelated records preserved |
| T08 | Separate baseline clone with changed trainer cost, NPC flag/menu, or shared loot mapping | Run 15 | REFUSE, nonzero exit; fixture unchanged |
| T09 | Separate installed clone with unexpected condition or reserved quest relation | Run 15 | REFUSE, nonzero exit; fixture unchanged |
| T10 | Separate clean clone; test-only copy of 15 injects a deterministic error immediately after early world DML, then another run after final trainer update | Run modified copy, never production file | Nonzero batch exit and rollback of every persistent change; exact candidate remains untouched |
| T11 | Separate clean clone; test-only copy forces final post-state gate false after DML | Run modified copy | Nonzero exit and complete rollback; original price and NPC values retained |
| T12 | Separate schema without test prefix | Run exact 15 with account restricted to that disposable schema | Nonzero exit before world changes; no production connection |
| T13 | Separate clone with missing table, non-InnoDB reference/owned table or missing PK | Run exact 15 | Nonzero exit and no persistent changes |
| T14 | Current supported stack, disposable world clone and actual updater integration | After review and promotion to unique filename, run updater in isolated test | First apply succeeds and records correct MODULE entry; unchanged second run skips; failed apply not reported as success in normal mode |

For T01–T13, export deterministic before/after persistent world snapshots of relevant tables (including all rows, not just custom rows), schema and triggers, with stable ordering by primary key, no volatile dump metadata. Compare snapshots for refusal/replay/rollback and compare T02 against an approved row-level expected delta. Do not treat count equality alone as proof. Preserve every test fixture and log or archive them according to owner approval. Never drop an existing database to reset tests. Create new disposable copies for each fault injection. Test modifications are confined to isolated fixtures, not the actual migration or live database. Do not export character/auth data for this world-only test.

## Acceptance evidence
Record candidate SHA/blob, exact fixture provenance, DB engine/version, per-case expected and actual mode/status, process exit code, DML counts, before/after snapshot comparison and exception details. Verify no change to unrelated loot, NPC scripts, spawn positions, original gossip and character progression; no player/character table access in migration. Confirm current live DBC uploaded by owner separately; gameplay acceptance still required. T14 is deferred until SQL promotion after tests and approval, not a licence to start the live server.

## Recovery and rollback
A failed transaction should leave original fixture unchanged; prove it. A successfully committed migration needs a separate targeted recovery/rollback plan based on exact pre-install row snapshots, retaining owner-placed NPC spawn and character quest/spell progress; do not delete custom rows or revert prices blindly. Refusal on drift is intentional; do not change updates bookkeeping to force replay. Restoration of overwritten data needs a reviewed forward repair migration with owner approval, not silent repair. Release requires validated SQL, recovery procedure, reviewed dependency/CI compatibility, exact client/server DBC, gameplay acceptance and owner approval.
