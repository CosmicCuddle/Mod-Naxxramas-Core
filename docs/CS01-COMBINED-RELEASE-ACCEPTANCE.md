# Combined Vanilla release acceptance gate (CS01)

Status: plan and source evidence, not gameplay acceptance. Owner: CosmicCuddle.
Frozen Naxx 1c4e35109b9c05f713767e86ea758823f23b3482. Companion pins Core c748fe789af005e0911134bfcc89e49ad9955d16, Playerbots d4652b5529fbda32ba46026fc409fa5d1dee04b5, IP fa8609ba4443cd243f098227853b62d83c1f58f5, WPS 36ad573c0ee22e24abf3f48b6e40c4bc360ec8e8, CS f43bc2c98aa7a291b673158fd578be304607b5e1.
Native report: https://github.com/CosmicCuddle/Naxxramas-Server-Coordination/issues/79#issuecomment-7424655611 (1934/1934, rc0). Warning review: https://github.com/CosmicCuddle/Naxxramas-Server-Coordination/issues/79#issuecomment-7424749144 (27, no changed Naxx TU warnings; unchanged PB pin). No install, startup, gameplay or database acceptance. Later review adapters and AutoGear are excluded.

## Preflight and safety

- Owner approval for specific isolated startup/test operations must follow feasibility. Use exact preserved artifacts, verify SHA256, clean source tuple and dependencies. Never run on the production endpoint or expose public listeners. No private backup transfer or production data import without approval.
- Inventory compatible disposable DB/schema and client/DBC/map/vmap/mmap resources. Verify IP stage and actual item metadata. Record synthetic fixture and reset method; never modify retained original backup. Capture baseline configuration, inventory, selected ammo, aura identity/caster/duration, cooldown, group membership and logs. Test actual commands only in authorized isolated environment. If client/asset access is absent, mark gameplay cases blocked, not passed.
- Source-verified options (conf/mod_naxxramas_core.conf.dist): HunterAmmo.Enabled=0 (340); Raid.FillQuiver.Enabled=0 (377); Raid.AllowPremium=0 (383); MoltenCore.FillQuiver.Enabled=0 (387); WorldBoss.Enabled=0 (438). Existing live settings are not known. Other legacy HunterAmmo switches are independently off in dist. Never replace entire installed config. Check actual override/alias values before pilot. No global Playerbots AutoEquipUpgradeLoot change.
- Keep initial startup default-off. Preview is intentionally available for valid scope even while world-boss grants disabled. Source: BotRaidConsumables.cpp 3881–3904,3950–3954,4745–4749. Preview must leave inventory, auras, tracker and cooldown unchanged. It does not evaluate bag capacity.
- Proposed command examples for test realm only: .bot consumables preview kazzak; .bot consumables preview azuregos; .bot consumables kazzak; .bot consumables azuregos; .bot consumables onyxia. Do not execute grants in production.

## Acceptance matrix — all gameplay rows pending

| ID | Case | Expected evidence / gate |
| --- | --- | --- |
| R01 | Default-off startup and normal existing dungeon/raid command | No new HunterAmmo/world-boss grants; existing consumable behavior preserved; no startup/login grants. |
| R02 | Scholomance Viewing Room Key 13873 normal and master AI loot/roll, quest/always-loot/skin routes | Bot refuses reserved loot and passes rolls; human authorized manual loot/master assignment unchanged; ordinary item still lootable. |
| R03 | Onyxia P11 all supported roles; existing MC/dungeon baseline | Correct existing item/aura packages and observed quantities; no extra or repeated potion grants; preserve other class packages. |
| R04 | Bow and crossbow, eligible selected+owned Doomshot, 16-slot compatible equipped quiver | Count up to 600 premium / 2200 Jagged, not delta 2800; 200 logical slot planning, no spill, no forced gear change. |
| R05 | Gun, eligible selected+owned Miniature Cannon Balls, compatible pouch | Equivalent 600/2200 Accurate Slugs; exact narrow item 13377 exception, no unrelated item-level relaxation. |
| R06 | Premium off, absent, not selected, unusable or wrong weapon; incompatible/no container; partial or full bag | Standard only up to 2200 when eligible, no unearned premium; real shortfall reported; other items untouched. |
| R07 | Existing excess, bank stock, repeated command and cooldown | Accessible counts only; preserve excess and inventory; no unsolicited refill. |
| R08 | All seven instance raid profiles and both outdoor profiles; invalid stage/level/map/profile/human/random bot | Exact level60/IP and correct scope for Hunter raid grants; ordinary dungeon behavior retained; no unauthorized grant. |
| R09 | Last premium shot; stocked compatible standard; autoequip on/off; selected ID cleared or stale; mixed compatible types | Measure actual shot, selected ID and accessible stock; no generic gear changes introduced. Frozen release does not implement SetAmmo. Automatic fallback is not accepted if stalled, dependent on unsafe global setting or wrong stack selection. |
| R10 | Automatic vendor/AH/destroy paths and inventory pressure; explicit authorized owner sale | Measure reserve retention; distinguish existing behavior from proposal. Do not claim backup remains available simply because supplied. |
| R11 | Kazzak map0 zone4 entry12397 protection13459; Azuregos map1 zone16 entry6109 protection13456 | Valid selected living boss, raid leader, same map/phase, eligible Vanilla stage, within 100yd; actual item use spell and package correct. |
| R12 | Wrong boss/zone/phase/range/dead boss/nonleader/no raid/invalid IP | Refusal, no mutation. Preview counts exact eligible bots without granting. |
| R13 | Immediate repeat, unrelated group death, leader change, actual wipe | Measure cooldown policy; existing shared death reset may reopen outdoor grant. Do not accept unrestricted repeat. Owner decision needed on wipe reset behavior. |
| R14 | Existing independently earned same-spell buff; legacy instance tracker -> outdoor; conflicting aura category | Preserve legitimate aura; capture identity/duration before/after. Old ResetTracker cleanup is known source risk; do not approve outdoor activation on normal-expiry observation alone. |
| R15 | Boss death, leave group/phase/range, map change, logout, disabled option, clear | Outdoor monitoring ends without periodic grant or automatic reapplication; legitimate outdoor auras expire naturally. Verify actual cleanup and existing instance behavior. |

Record observed result PASS/FAIL/BLOCKED with exact fixture, command, source pin, actual before/after values, log evidence and tester. No row passes from source inspection, standalone fixture or compilation alone. R09/R10/R13/R14 are known release-risk cases; default-off is a containment option, not proof of working functionality.

## Release separation

Current main -> frozen candidate compare is ahead32/behind0, 15 files. Recheck immediately before any approved stable promotion. No new patches on frozen candidate. If active feature acceptance fails, propose isolated follow-up with exact new pins, native build and regression or seek explicit owner choice on staged default-off delivery of the tested baseline. Do not merge merely because native build is green. Never enable unaccepted options. Full installed-module manifest, dirty worktree preservation, backup/rollback and runtime configuration review remain required before owner production approval.
