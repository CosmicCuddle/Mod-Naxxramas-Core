# Plainsrunning — release preparation (CosmicCuddle)

These SQL files are **rollback-only previews**. They belong outside the automatic module SQL migration directories. Do not execute them on production and do not remove their ROLLBACK statements to deploy.

## Dependencies

- Generic engine hooks: CosmicCuddle/azerothcore-wotlk at 5780fa07cc1eb434f951a7056fbc1e006d9e92f0.
- Naxxramas Core racial source: ca3f2a75f19c7fddfa231f934198beecf6902596.
- Matching candidate Spell.dbc (server and client), candidate SHA-256 b8d91f8ef9c9b239f864af1e3cad27961ac8a21e2353aed4254da169c28730dc.
- Final spell ID clearance and actual installed schema checks.
- Feature remains default OFF; restart-only activation.
- The 100g fixed trainer price remains provisional.

## Preview order

1. On isolated backups, verify the database schema, transactional tables, and baseline spell/skill data. Stop on any mismatch or SQL error.
2. Run world rank/starting-spell preview. Require zero conflicting rows, exactly two contiguous ranks and the Tauren-only starting-spell row.
3. Run trainer preview. Require snapshot_checks_passed=1 and preserve all original riding rows. Trainer 37 is shared by five NPCs, so the native NPC-specific guard is mandatory.
4. Run character preview on a separate disposable character schema. Verify only active existing Tauren without either rank would receive Rank 1. No purchased ranks may be overwritten.
5. Confirm each transaction rolled back. These three previews are independent; they are not an atomic installation across databases.

## Release gates

Compile and link the exact Core/module pair in isolation. Exercise both ranks, trainer purchase and refund, ordinary riding, spell reset, race-change round trip, reload/relog, feature off/on, movement restrictions and client buff presentation. Test with Playerbots and Individual Progression. Run the standalone model suites with bash tests/plainsrunning/run.sh (150 assertions per mode); these do not exercise native server callbacks.

Final installation needs owner approval and the actual changed DBC files, original backups, record-level export and reproducibility helper. Back up world and character databases, deployed binaries, source revisions, configuration and client patch before installation. Preserve purchased-rank data on disablement; do not issue a broad spell-row deletion as rollback. Final install and rollback scripts must be reviewed against the verified deployed baseline. No live installation or merge is authorised by this document.
