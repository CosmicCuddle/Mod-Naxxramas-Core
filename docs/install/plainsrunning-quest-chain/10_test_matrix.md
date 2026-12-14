# The Rite of the Eternal Plains — isolated acceptance matrix

Owner: CosmicCuddle. This is a test plan, not test results or permission to deploy.

## Candidate identity
- Core: 5780fa07cc1eb434f951a7056fbc1e006d9e92f0
- Playerbots: e88169d4647570489330a8d5e376ca94ce5e30ad
- Individual Progression: b7d1eaf2260b05266b29f7c30e2c5f87e87821d0
- Character Services: f43bc2c98aa7a291b673158fd578be304607b5e1
- Naxxramas Core: exact approved feature/plainsrunning-quest-chain PR head; record full SHA at execution.
- SQL preview blob: 203776ca31be3942b5717f715a166fbc8c6d654e
- Item.dbc: candidate SHA-256 a1ad391b83edda0e4f437a31815bc7595be853325294036a6a1f82f46b61c97f; revalidate owner's deployed original before release.

## Test gates

| Gate | Expected | State |
|---|---|---|
| Trainer policy standalone debug UBSan / optimized | 1573 assertions each | PASS, rerun locally; header and test match Git blob IDs 1336fec44bc6338260af65a9f621d9275fdbb612 and f61fefdfdd7a75b019f1c8ced6d508c270359069 |
| Ceremony model debug UBSan / optimized | 100 assertions each | PASS, rerun locally; header and test match 4a47230ba50be5f46892f0cfd698da7a42fa07be and 6b02d46e88907233dff90ee0c7671b3c7ccc98b9 |
| Complete standalone suite | All tests/plainsrunning/run.sh pass | Pending |
| Native link | All five new/changed translation units compile; worldserver links; recorded binary hash and script symbols | Pending owner-authorized isolated build |
| SQL preview | Disposable schema plr_rite_test_*, all 19 tables InnoDB, owner-confirmed current trainer fixture, eight guards and 24 row counts pass, total 204 affected rows, rollback leaves original data unchanged | Pending MySQL execution |
| SQL rejection | Wrong schema, stale trainer fixture, custom-ID collision, unexpected menu or loot mappings each block later writes; rollback restores originals | Pending |
| Persistent test migration | Separate reviewed migration applied only to disposable copy; verify dependencies and backup | Pending |
| Gameplay | All tests below pass on pinned stack and current client patch | Pending |
| Release | Approval, validated DBC backups/CSV, migration and rollback, exact deployed versions, owner-placed spawn export | Pending |

## Gameplay cases
- Level 38/non-Tauren cannot start rite; all Vanilla Tauren classes can start Q1 at 39 and finish Q1–3; Q4–9 at 40. Q2 collection and binding rules, inventory full and group loot, preexisting loot unchanged.
- Ceremony: two participants start at different times; private dialogue only; 90 seconds; voluntary sitting; death, leaving radius/phase, logout, teleport and abandon cancel without credit. Retry without Q2 items, exact one credit. Test 15-yard provisional radius with manually placed Elder.
- Q4: all six regional visit orders, each branch offered after its own final selection, restart incomplete conversations, Q4 turn-in any elder; Q8 unavailable until Q4–7 rewarded. Hamuul then Cairne, five selections each. Normal quests and Cairne hoofprint unchanged; Vark/Motega ordinary questgiver interaction and non-participant behaviour.
- Rewards: normal XP scaling; expected base XP indexes; TB reputation 195 total before normal modifiers; no unintended money, rep spillover or reward duplication. Inspect max-level XP-to-gold behaviour explicitly.
- Trainer: Q9 active vs rewarded, missing earlier reward, wrong NPC, non-Tauren, under 40, missing rank 1, insufficient gold, exact 150000 copper at every rep, successful/repeated purchase, existing rank 2, race-change/reset/relog. Ordinary riding unaffected. Actual movement and momentum unchanged.
- Altbots: manual login and bot trainer command obey same rules; no discount/cheat/free maintenance grant, native refund on failed learning. Check other modules' automatic learning paths.
- Random bots: automatic learning inactive until explicitly approved; default candidate must not auto-learn. If approved later, test positive and negative ownership identity, already learned, level threshold, missing rank 1, reassignment, relog and no quest/money/XP/rep side effects.
- DBC: four custom icons and item names, client display, inventory/loot, original record bytes and checksum, no changes to other DBC files.

## Approval boundary
Workflow .github/workflows/plainsrunning-quest-chain-pinned-link.yml is prepared for an isolated labelled PR event only. No label or PR was created for this build. Authorize the exact candidate before starting; no worldserver startup, SQL execution, deployment or stable merge is part of the compilation job. A passing link is not gameplay proof.
