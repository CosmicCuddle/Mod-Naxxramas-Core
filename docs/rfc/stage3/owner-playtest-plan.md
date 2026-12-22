# RFC Stage 3 — private owner playtest plan

Status: isolated combined startup passed, owner deployment approval pending.
This document is not an authorization to install. Keep the running Stage 2
realm unchanged until CosmicCuddle explicitly approves the Stage 3 test.

## Verified baseline and candidate

- Last verified Stage 2 deployment: core 7bffa98e490133252ffa2b052cfe9effc1812bb7,
  Naxxramas Core 0e9f25df65b7f20cd33e0649b7c7dd365e33da2c.
  Check current heads and local modifications first; other workstreams may
  have advanced. Never reset, stash or overwrite unrelated changes.
- Isolated Stage 3 source: core 61a6392b2ee49459f79671d5554cb80ac02e263e,
  Naxxramas Core 7966d53afd7054e90b4aeaa249679cd467f5b513,
  IP 40b101f750152edbd8d21a5a7ff19a7454baeb3a,
  Playerbots ea603b2b4ee6b8be19637c925cc2274aa1ab773d.
- Combined test: https://github.com/CosmicCuddle/azerothcore-wotlk/actions/runs/51102602165 .
  Full worldserver linked, seeded Stage 2/3 data, native fixture startup and
  clean stop passed. The test had no logged-in characters; nine owner-preimage
  migrations were temporarily excluded from import and restored. It is not
  evidence of the full installed module stack, player combat or normal
  Stage 3 automatic-updater execution.
- Combined SQL review SHA256
  763aa96c8bd25cd395173895092b1052bb34421111c64e312f2f80b0c493fae5 .
  Direct disposable MySQL 13 scenarios passed. The actual migration must
  retain the tested SQL bytes when copied into data/sql/db-world/ after
  approval. Never apply both the review file and module migration.
- The tested development branch keeps the set provider disabled. After
  approval create a dedicated playtest branch, change only its activation
  argument to true and place the exact reviewed SQL in the module updater.
  Do not include the transient hosted WorldScript fixtures in production
  source. Preserve Stage 2's activation and immutable migration.

## Matched DBC installation

Only Item.dbc, Spell.dbc and ItemSet.dbc change for Stage 3.
Check the exact present baseline and the staged candidate before replacement.

| File | Required baseline SHA256 | Candidate SHA256 |
|---|---|---|
| Item.dbc | e04c9100288eb75d157f47343fac48a834d9df92af686e1e5649aa1463bdbd06 | d24d219ec899a38a5c349f173621eaa6181ff17cd9cc42de2429628b82a6c0de |
| Spell.dbc | a2a8f7e8b3b4f82ef9025d10f098b479286527d0ccfaf4dc5ee9b24bcb694d53 | 835f3d559b14a4d6802e7b28deb82b766eb9891facd4c83586ec8d5f1243d242 |
| ItemSet.dbc | 28c285ea7cab86b74c06ad30138c62c26d5ea5303f1fd2bccb9b3285a95d3467 | 3bbf3c429e43e6280fcbef4c98e95c31c5c51eb36c19708a486b5accde26bc92 |

Preserve ItemLimitCategory.dbc and SpellCategory.dbc from Stage 2. Verify
current dependency data and merge against any intervening custom DBC changes
instead of overwriting them. Retain original client patches separately.
Record backups: Item 102025–102034; Spell 90114–90125; ItemSet 910–911.
CSV exports are supplementary, not substitutes for full binary copies.

## Approved maintenance sequence (not yet authorized)

1. Stop worldserver and authserver using the owner's normal graceful shutdown.
   Keep ordinary users and other maintenance writers out.
2. Take a fresh full backup of /root/cosmic_core, /root/azerothcore-wotlk
   including all modules/build and local changes, and all four databases
   (auth, characters, playerbots, world; routines/events/triggers and hex
   blobs). Check sufficient free space first. Verify rsync exit status,
   gzip integrity and SHA256; create BACKUP_COMPLETE only after success.
   The pre-Stage-2 backup alone is insufficient: restoring it could lose
   current character progression and the working boss equipment.
3. Check actual source heads, staged DBC baseline and collision guards.
   Confirm existing Stage 2 ledger, item/area bindings, no Stage 3 IDs or
   unexpected references/overrides, approved source templates and native
   conditions. Stop if another workstream has changed dependencies.
4. Fetch only the approved pinned commits, fast-forward only, no other
   module updates. Reconfigure the existing build, make -j8 and make install
   with successful exit status. Keep services stopped. Verify installed
   binaries and upload the three checksum-matched server/client DBCs.
5. Start normally with the world updater enabled. Require the actual
   RFC_STAGE3_MODULE_INSTALL_COMMITTED marker (10 items,10 drops,2 procs,
   2 bindings), correct ledger and worldserver readiness. Do not manually
   seed, force replay, or delete ledger records on failure.
6. First private gameplay: verify normal creature drops and unchanged boss
   loot/quest access. Check tooltips, binding, set membership and equipment
   thresholds; verify partial/complete set bonuses under controlled combat.
   Keep bots and ordinary players out of initial tests; record any unintended
   proc, cooldown reset, reward loss, or cross-module issue.

## Acceptance and rollback

No stable merge or permanent release. Do not claim exact live probabilities
from a short dungeon clear. Combat procs, helper scaling/mitigation,
gear-swap/relog cooldowns, AoE once-per-cast, shield/AP independence, visual
rendering, group/bot loot and economy regression require further evidence.

On unexpected behaviour, stop testing and gracefully stop services. Record
the actual log, migration ledger, source and DBC hashes, affected characters
and whether items were awarded. Do not force SQL or independently reset
source. Retain a backup of the failed state before any recovery. If full
rollback is approved, restore the matched fresh pre-Stage-3 server/source/
four-database/client snapshot using the verified archive; warn that restoring
character databases rolls back all intervening character activity. Validate
Stage 2 before reopening. A forward repair retaining earned progression may
be preferable if safe; review it with the owner. Never reuse an old backup
as a silent replacement for current character data.
