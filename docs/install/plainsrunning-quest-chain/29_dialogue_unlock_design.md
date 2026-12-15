# Beyond the Plains — dialogue unlock (review design)
CosmicCuddle | isolated follow-up to presentation candidate 98c140c3ac6da19119a3806bec47fe5505cd6d50. No executable changes or migrations in this checkpoint.

## Exact routes
| Elder | Creature | Final selection menu / option | Final text menu | Trial |
|---|---:|---|---:|---:|
| Hadoken Swiftstrider | 7875 | 31011 / 90 | 31012 | 91004 |
| Vark Battlescar | 11823 | 31021 / 90 | 31022 | 91005 |
| Motega Firemane | 10428 | 31031 / 90 | 31032 | 91006 |

Q4 (91003) blessing counters 91002/91003/91004 are deliberately awarded only after the trial rewards. Do not reuse them as dialogue markers: the 04 migration explicitly removed that circular prerequisite. Q8 (91007) still requires Q4 and all trials rewarded. Leave Hamuul and Cairne and the accepted ritual presentation unchanged.

## Preferred persistence and condition integration
Use three independent bits in a dedicated character_settings source (proposed naxx_plr_dialogue, index 0, masks 1/2/4). Reuse normal settings storage; require PlayerSettings.Enabled (verify exact config and live value). Add a non-mutating read API if necessary; current GetPlayerSetting creates a missing settings row. Preserve all other setting sources including paid-expansion receipts. No new character table or quest log slots. Avoid fake rewarded quests: GetRewardedQuestCount counts all rewarded IDs and achievement login recomputes from it.

Pinned Core acda9eeac8b043ef9f0188efa35fbd9c3493c054 has native ConditionScript dispatch commented out in Condition::Meets; existing ScriptName is not sufficient. CONDITION_NONE is rejected by the loader. A global re-enable is not recommended. Propose a new narrowly scoped, opt-in scripted quest-availability condition (unused enum value 107 on this exact revision, recheck live database and upstream changes), requiring a registered script, failing closed for missing script, validating source type 19 and parameters, never enabling previously ignored ScriptNames globally. A dedicated PLR condition is an alternative if generic hook integration is too invasive. Separate reviewed Core branch and Naxxramas branch required; no change to IP/Playerbots. Check loader, registry, condition evaluation, quest menu and status marker paths; avoid hot reload with partial dependencies.

For each trial, add one dialogue condition to EACH existing OR group (parent active/complete and parent rewarded) via guarded forward migration 07 in Naxxramas Core after confirming current condition rows. Preserve existing active/completed/failed or rewarded trials by recognizing their actual quest status in the dialogue condition, not by awarding new quest credit. New offers require corresponding bit and original prerequisites. Previously accepted and then abandoned trials without a marker may require dialogue again; owner review. Preserve unlock after ordinary abandon/reaccept, logouts and restarts when settings enabled. Existing conditions already apply to quest markers and native CanTakeQuest; do not replace or bypass them.

Existing RiteElderGossip final-selection checks validate NPC entry, sender GUID, menu, option, destination, alive/race/level and quest status; native interaction checks range. Only after the valid regional final selection OR the matching bit into the setting; no auto-accept, no blessing credit. Then use existing PrepareGossipMenu(creature, finalMenu, true) and SendPreparedGossip(creature), which rebuilds the native quest list and preserves final text. Review native quest marker refresh (SendQuestGiverStatusMultiple is private; do not call it directly from the module). Verify actual client behavior. If settings disabled, fail closed for new unlocks and log actionable diagnostics rather than silently losing persistence. Existing quest progress must not be reset. Ensure rollback of migration before running an older core that cannot load the new condition type; never rely on unknown conditions failing closed.

## Required regression tests
- Fresh eligible Tauren: no trial offered before its final choice, intermediate dialogue cannot unlock, final menu shows only corresponding new trial, manual acceptance.
- All six elder visit orders; each independent bit, no premature parent completion; reward each trial once; Q4 and Q8 requirements unchanged.
- Wrong NPC/menu/option/sender, dead/teleporting/non-Tauren/underlevel/ineligible player rejected; no direct acceptance bypass.
- Reopen, logout, restart, abandon and reaccept with persisted bit; full quest log; no duplicate unlock or reward.
- Existing active/completed/rewarded trials and Q4 progress preserved; ordinary quests and services unchanged.
- Missing/disabled persistence, absent registered condition, unknown type, partial migration, exact replay, rollback; test on disposable world and characters copy.
- No changes to DBCs, ritual visuals, timings, blessing spells, rank/trainer, other workstreams.

## Release gate
Owner review of additional Core condition interface and legacy abandon behavior; verify live settings config, collision inventory, focused model/source/SQL tests, isolated native compile and actual gameplay with approval. No stable merge or production update in this checkpoint.
