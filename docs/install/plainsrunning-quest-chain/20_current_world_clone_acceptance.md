# Current-world clone acceptance and recovery gate
Owner: CosmicCuddle. Review only; no production migration, gameplay startup, stable merge or deployment authorised.

## Verified evidence
- Owner read-only preflight: all flags passed on acore_world, MySQL 8.0.46 Ubuntu package, all 14 owned scopes empty, trainer37 spell90068 price 1000000, expected NPC and external dependencies match.
- Synthetic migration: 16/16 on MySQL 8.0.46 and 16/16 on MySQL 8.4.13, run 49444932842.
- Supported PLR/EP native build: run 49443326717 at e8f2274f6e55bf9f8187f291d5955b3b832f8387, linked hash 82a22b46b81d17f018dbb55a8f10b1756927327e1a9490dd551df425a2606184.
- Real Core DBUpdater probe: run 49520999178 at faae0a74a8cfad3798902b3ffdfdbb2d54b39425, N01–N05 passed with synthetic fixture, MySQL 8.0.46.
- Exact review-only migration 19_world_updater_candidate.sql blob 3f56bd367817a14ed88c68241ae3ad2523242991. Proposed permanent filename 2026_12_15_00_plr_quest_chain.sql; not yet under repository data/sql.

## Private fixture boundary
1. Establish exact current installed source tuple and provenance of the compiled binary. Record only commit IDs and test results, not credentials, hostnames, database dumps or private player data. FAP trial is separate; do not replace its source or binary with this candidate.
2. Use a consistent, verified world-only backup of the current baseline. Prefer an existing suitable recent backup; if a new backup is necessary, arrange approved consistent backup without disrupting live gameplay. Check integrity and restoreability. Do not export auth, character or playerbots databases for this world-only test.
3. Restore solely into a new independently isolated MySQL 8.0.46 instance, dedicated private socket, no published ports and no connection to the live MySQL service. The schema inside that instance must be named acore_world for exact candidate 19. Never use that name on the live instance for testing. Confirm separate server identity and socket path, restricted test credentials and fresh instance provenance before any import or mutation. Keep all fixture files privately with restricted permissions; never upload dumps to GitHub.
4. Verify 19 reference/owned tables, PKs, metadata visibility and absence of triggers on mutation targets, strict mode, schema defaults, original clean scopes and baseline. Preserve complete initial fixture and snapshots. If any preflight differs, stop rather than adapt the migration blindly.

## Acceptance sequence
- Run rollback-only 09 combined preview in the isolated instance; verify exit zero, all stage gates 1 and unchanged persistent data.
- Use actual pinned DBUpdater probe or equivalent reviewed isolated updater run against a test-only source tree containing only the proposed module SQL and an empty include directory. Do not point the updater at the real production source tree; preserve the clone's original ledger separately. No editing of live ledger. The synthetic probe is not already a reusable private-host tool; adapt its hosted-runner guard and test connection boundary only after environment review.
- First automatic apply: exit zero, 201 inserts and three scoped updates, correct MODULE filename and SHA1. Compare all relevant rows against initial snapshot, including unrelated rows. Verify nine quests, four items, Elder/credit templates, additive gossip/conditions and existing services, 150000 copper trainer price. No automatic NPC spawn; owner placement is a separate approved test step.
- Second automatic apply: unchanged SQL hash skipped, no persistent data or ledger changes. On fresh separate copies repeat conflict/refusal and rollback tests from 16, including unchanged original rows and ledger. Do not deliberately damage a live database.
- Verify no change to unrelated tables, character spells/progression or owner spawn records. Retain original backup and test output until owner approval. Record exact fixture provenance and results without private data.

## Recovery gates
Before production approval, preserve exact pre-install backup of the affected world records and full consistent database backup, active binaries/configuration and exact server/client DBC versions. A failed transaction must leave baseline unchanged. A completed migration is not safely undone by deleting IDs blindly: a targeted rollback must compare current values to the recorded installed state, preserve unrelated changes and separately account for any Elder spawn and earned quest/spell progress. If drift exists, stop for review. A complete pre-install database restore is suitable for a failed pre-gameplay deployment only with approval, consistency checks and no intervening legitimate writes; do not restore an old live snapshot over player progress. Prefer reviewed forward repair if upstream overwrites custom rows after release. An unchanged updater hash does not cause automatic repair. Never manually manipulate live updates bookkeeping.
 
## Remaining approvals
Clone validation, exact FAP/current-stack compatibility, recovery rehearsal and gameplay acceptance precede stable merges/deployment. Prior approval covers disposable database testing only. No live startup or stable merge implied.
