# CS01 — native ammunition execution boundary review

Status: source review only. Not runtime wiring, approval, or thread-safety proof.
Owner: CosmicCuddle. Frozen release remains Naxx 1c4e35109b9c05f713767e86ea758823f23b3482.

## Pinned source evidence

Core c748fe789af005e0911134bfcc89e49ad9955d16:

- World/World.cpp:1228,1255,1356 — session updates, map updates, world script hook, in that order (blob 0405afdf7ed3f8d6d70dfc67fa6962a23417d860).
- Maps/MapMgr.cpp:251–300 — schedules map/LFG work, waits when updater active, then performs delayed updates (blob 46f627a10515001f7edfd956ccdbf4359a267400).
- Maps/MapInstanced.cpp:44–71 — schedules nested instance work (blob cbe0a3a17ed46aa0748a246539e9a4d513b99547).
- Maps/MapUpdater.cpp:124–143,161–189 — zero-pending predicate and worker task dispatch (blob d2ad9e6708834450eaaef576c6a838e9906c7a28).
- Scripting/ScriptDefines/WorldScript.cpp:57–60 — dispatches WORLDHOOK_ON_UPDATE (blob 94c93ede4681a1bec405aa73588b32ad4195be10).

Playerbots d4652b5529fbda32ba46026fc409fa5d1dee04b5:
- Bot/PlayerbotMgr.cpp:298–322 — holder processes session callbacks and queued packets (blob ca01962df049ea9f9e5b7aad119dc75dda58abed).
- Bot/PlayerbotAI.cpp:259–463,565–572 — AI update and internal guard for session, world and teleport state (blob f8d331017fb5c5258389dfa2e78999e35931470e).

The world hook after the map barrier is a candidate, not proof of exclusive owner access. In particular, pending_requests.fetch_sub uses memory_order_acquire; the zero predicate and completion notification alone do not prove a release/acquire chain from every worker's writes. Review synchronization semantics and existing ownership conventions rather than silently patching core or relying on this as a new happens-before guarantee. Other callbacks/modules and bot session processing remain to be traced.

## Proposed execution contract

- One serialized consumer of its own registry; do not traverse the existing shared RaidConsumableTrackers from world or other threads without proving its ownership. Never retain raw Player, Item, Group, Map or session pointers across a queued event.
- Publishers pass value-only authenticated identities and monotonic generation. Register only the exact verified raid-quiver result. Revoke on tracker reset/clear, logout, world removal, death, control/identity change, group/instance/weapon change, invalid progression, encounter termination or disable. No polling-only continuity claim: leave/rejoin between samples must revoke.
- Need a native event source and a serialized linearization point for each revocation and selection. A mailbox mutex alone does not protect native objects, and copying a snapshot under a mutex then releasing it before mutation cannot prevent a stale authorization.
- Resolve fresh identities in the verified native context. Validate original owner and bot control, session lifetime, generation, group/map/instance, weapon GUID and compatible ammo ID; outdoor requires exact living boss/phase/range and leader scope. Confirm active config/IP, alive/in world, not teleporting/removing. Recheck stock at mutation and use TrySelectRaidBackupAmmo only after authority is proven. Do not call TopUpHunterAmmo or generate items from updates.
- Bound work per world tick to enrolled bots; no scans of all players, no inventory changes on another map worker, no blocking I/O or lock held across external callbacks. On uncertainty revoke; do not resume the old generation. No general gear change.
- Native retention is separately guarded at disposal mutation sites; do not bypass owner commands or existing permissions. Validate interaction with AutoGear protection, no automatic disposal if protected stock would fall below floor.

## Static check result

On exact fetched source, eight lexical checks passed: world map before world hook; map scheduling before wait; nested instance enqueue; pending increment before queue push; zero wait predicate; worker executes request; world hook dispatch; session update before map update. Eight independent single-anchor removal/replacement controls were detected. These are source-order/anchor checks only, not compiler, behavioral concurrency, or runtime tests.

## Required acceptance before a native caller can be enabled

1. Trace all producer and revocation hooks, actual Playerbots session update ownership, and map barrier memory ordering; identify synchronization and lock-order requirements.
2. Native single-thread and multi-map-worker build; instrumentation for actual caller execution context and event generations.
3. Controlled Hunter raid tests: premium depletion, valid fallback, stock removed before selection, stale generation, leave/rejoin between ticks, relog, weapon/group/leader/instance change, outdoor boss death, option toggles, unknown or disconnected owner. No action on invalid record, no grants, no replacement of live selection.
4. Stress revocation versus selection and callback reentrancy, map transfer, concurrent session callbacks, shutdown and configuration reload. Verify no data races, deadlocks, dangling pointers or uncontrolled world-tick overhead; use sanitizer-capable harness where possible.
5. Pin composed candidate, native compile and gameplay acceptance before owner release approval.

The earlier review branch's dormant adapter and enrollment remain disconnected from automatic selection. Do not add a world hook based solely on the lexical evidence. No configuration activation or frozen release repin.
