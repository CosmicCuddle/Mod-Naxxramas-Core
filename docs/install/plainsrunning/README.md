# Plainsrunning — release preparation (CosmicCuddle)

These SQL files are **rollback-only previews**. They belong outside the automatic module SQL migration directories. Do not execute them on production and do not remove their ROLLBACK statements to deploy.

## Dependencies

- Generic engine hooks: CosmicCuddle/azerothcore-wotlk at 5780fa07cc1eb434f951a7056fbc1e006d9e92f0.
- Naxxramas Core: use the exact reviewed release candidate. Prior owner-tested gameplay revision: bd7f4a23e85366e36972d92a0cfd6d99f87cdb57 (dedicated CI run 49172527456); always-active follow-up requires its own validation.
- Matching Spell.dbc and SkillLineAbility.dbc on server and client. Owner-reported active server SHA-256: Spell a8965c5a0cccf0dbc30ffedf38fc2b4e17d5534b4c03612b6b2e037bc7817302; SkillLineAbility 13e175843bde36a4d066b814d17bf20bb695198ec7fdf5c46578fe7885a5a351. Verify actual bytes and client patch before use.
- Final spell ID clearance and actual installed schema checks.
- Plainsrunning is always active for eligible Tauren with the learned rank; no enable switch. Install matching DBC/SQL prerequisites before deploying the binary. Optional diagnostic filter only.
- Approved Greater Plainsrunning price: fixed 100g, Kar Stormsinger only, level 40, no riding requirement.

## Preview order

1. On isolated backups, verify the database schema, transactional tables, and baseline spell/skill data. Stop on any mismatch or SQL error.
2. Run world rank/starting-spell preview. Require zero conflicting rows, exactly two contiguous ranks and the Tauren-only starting-spell row.
3. Run trainer preview. Require snapshot_checks_passed=1 and preserve all original riding rows. Trainer 37 is shared by five NPCs, so the native NPC-specific guard is mandatory.
4. Run character preview on a separate disposable character schema. Verify only active existing Tauren without either rank would receive Rank 1. No purchased ranks may be overwritten.
5. Confirm each transaction rolled back. These three previews are independent; they are not an atomic installation across databases.

## Release gates

Compile and link the exact Core/module pair in isolation. Exercise both ranks, trainer purchase and refund, ordinary riding, spell reset, race-change round trip, reload/relog, automatic racial activation without an enable setting, movement restrictions and client buff presentation. Test with Playerbots and Individual Progression. Run the standalone model suites with bash tests/plainsrunning/run.sh; these do not exercise native server callbacks.

Final installation needs owner approval and the actual changed DBC files, original backups, record-level export and reproducibility helper. Back up world and character databases, deployed binaries, source revisions, configuration and client patch before installation. Preserve purchased-rank data on rollback; do not issue a broad spell-row deletion as rollback. Final install and rollback scripts must be reviewed against the verified deployed baseline. No live installation or merge is authorised by this document.
