# The Rite of the Eternal Plains — development register

Owner and design: CosmicCuddle. Specification: Development Planner v1.5, 14 December 2026.
Base module commit: 9ce01048694ccb73307b663b5debd1d213dcd1c6.
This branch is isolated. No live SQL, DBC, binary, configuration, or stable merge is authorised.

## Rules
- Tauren of every class, Q1–Q3 minimum 39, Q4–Q9 minimum 40.
- Q4 branches unlock after individual elder credit, Q8 requires Q4–Q7 rewarded.
- Greater Plainsrunning (90068) fixed cost changes from 100g to 15g (150000 copper), only Kar Stormsinger (3690), only after Q9 (91008) rewarded, minimum 40 and Rank 1 (90067) known. No automatic learning on hand-in. Keep movement/shape-shift behaviour, ordinary riding and all unrelated features unchanged.
- Altbots obey player rules. Retain previously learned Rank 2 and random-bot automatic learning are recommended policies; owner continuation received, confirm precise migration/classification semantics before activation. Do not revoke spells or enable automatic learning in this data package.
- Four new items, nine quests, one visible NPC, six reserved virtual credits. Preserve quest text from planner; reconstructed dialogue and provisional junk rules remain reviewable.
- Planner lists 210 reputation but nine individual rewards total 195. Preserve individual figures (10,25,10,25,25,25,25,25,25) pending any explicit adjustment. Original XP guideline 14500; owner clarified exact XP is not required. Use standard DBC XP difficulty indexes; verify normal scaling and no unintended gold conversion.

## SQL preview order and safety
1. Inspect installed fork/schema and transactional engines. For the first package, item_template and creature_loot_template MUST both be InnoDB. Verify test database identity, no concurrent writers, backup and stop on SQL errors. Never use on production or remove ROLLBACK to install.
2. Execute 01_items_and_loot_preview.sql on a disposable world copy in one session. Require all_preconditions_passed=1, inserted_item_rows_expected_4=4, inserted_loot_rows_expected_10=10. Check no rows remain after rollback. Q2 loot IDs assumed to match creature entries; if local mapping differs stop and review, not overwrite. Preview requires each of the seven loot entries to have no additional creature_template users.
3. Validate item defaults, binding, icons (including custom Item.dbc need), existing loot preservation and grouped 27:73 behavior with eligible/ineligible and mixed groups in a separate full test candidate. SQL group configuration alone is not proof of runtime rates. Grey sell price 250 copper and ineligible 73% grey outcome are provisional planner defaults.
4. Next: add Elder Stonehoof (91000, display 3815, staff 2495) and separate six non-spawned credit templates if required; exact spawn GUID/coordinates/faction and menu integration must be verified.
5. Stage nine quests, relations, gossip/conditions, XP/rep policy, private ceremony, then guarded trainer migration and runtime checks. No publicly accessible starter quests or discounted trainer until all prerequisite enforcement is present.
6. Test SQL and actual gameplay on disposable copies before release; prepare targeted backups/rollback that preserve legitimate character quest/spell progress. Existing DBC and movement records are not modified by current package.

## Status
- Branch created; item and loot preview drafted, source-schema columns inspected. No SQL execution, native compilation, gameplay testing or deployment performed.
- Existing trainer code has list and purchase hooks. Need exact quest reward state check in both paths; review automatic bot training separately. Trainer 37 is shared. Preserve unrelated spells and price calculations.
- Current source Rank 2 grace is 10 seconds before progressive decay, not planner's stated 30-second retention. Keep installed mechanics unchanged and verify live revision.

## Development checkpoint — trainer and DBC

- The owner confirmed current Rank 1/2 mappings, Tauren starting spell, shared trainer 37, Greater rank cost 1000000 copper, no riding prerequisite and no spell_script_names rows for 90067–90069.
- 06_trainer_price_preview.sql prepares the approved 150000 copper price on an assembled disposable world copy. Do not release it separately.
- Commit dac09423466cb8468fd38031521a1c2f293b9497 adds the native trainer list and buy guard for **all nine** rewarded quest IDs 91000–91008. The extra all-nine check protects the intended progression even if an individual final quest reward is present without its prerequisites. Existing known-spell preservation and movement are unchanged. Native integration and other learning paths remain untested.
- Standalone test_trainer.cpp: 1573/1573 checks passed in debug with UBSan and optimised builds (g++ C++17, -Wall -Wextra -Werror). Local header and test Git blob hashes matched committed files. All 512 rewarded-state combinations covered. Not a native worldserver build; other model tests not run in this checkpoint.
- Item.dbc candidate built privately from owner's 46142-record WDBC (8 fields, 32 bytes/row), appending four new records only. All existing record bytes, order and string block preserved; header count 46146. The four display IDs and actual icon strings verified against owner ItemDisplayInfo.dbc. Original files not changed. Candidate is not published in the repository.
- Item.dbc field order: ID, ClassID, SubclassID, SoundOverrideSubclassID, Material, DisplayInfoID, InventoryType, SheatheType. New candidate rows:
  - 91000,12,0,-1,0,24690,0,0
  - 91001,12,0,-1,0,58200,0,0
  - 91002,12,0,-1,0,4433,0,0
  - 91003,15,0,-1,0,6629,0,0
  Material 0 and sound override -1 match current SQL template defaults; verify actual client behavior. Reuse existing icons. Rebuild against the then-current DBC if it changes before release. No QuestXP, Spell or other DBC edits yet.
- QuestXP owner file has 100 rows, 11 fields; level 41 alone needs multiple distinct target rewards not available in a single unused difficulty index. Historical finding; superseded by the owner decision below. Do not alter shared XP entries.
- Still required: gossip entry/credit integration, private ceremony, spawn placement, normal XP scaling validation, bot auto-learning review, assembled SQL tests, native compilation, client and gameplay regression, approval and release.

## DBC release record requirement (owner decision)
Every modified DBC requires the final updated file, original backup, import-ready full added records, original and updated versions of any modified records, deleted-record backup if applicable, field-by-field change register, SHA-256 checksums, dependencies and server/client installation and rollback instructions. Verify exact deployed originals again at release. Do not overwrite unrelated custom DBC rows or upload the owner's private database/DBC backups to public GitHub.
- Private Item.dbc development package verified: original 46142 rows; candidate 46146; 4 added, 0 modified, 0 deleted; existing record bytes and string block identical; archive CRC verification passed.
- Original SHA-256: 5c94c7bdec87a7dc796bcfc2fed96e161f62248892442597db95fba46fc4aac8
- Candidate SHA-256: a1ad391b83edda0e4f437a31815bc7595be853325294036a6a1f82f46b61c97f
- No other DBC edits in this checkpoint.

## Ceremony and gossip integration checkpoint
- Ceremony pure timing model commit 89253880e11841b7c3779be35469b796d4604121 and test commit a72dba09d7b4736b61c74966bd6e60a47117e550. 100/100 standalone checks passed in debug UBSan and optimised C++17 builds; tested Git blob hashes exactly match committed files. This is not native runtime integration.
- Timeline: 0,10,20,30,45,55,65,80,90 seconds per participant. Adapter must check alive, logged-in, active Q3 and uncredited objective, same elder identity and valid location/range on every update; cancel on death, departure, logout, quest abandonment and map/phase changes. Revalidate before final credit. No global emotes, forced posture, spells or shared timer. Deliver private narrative; represent ritual emotes privately as text if native private emote delivery is unsuitable. Exact radius remains a gameplay test decision.
- Source inspection found Cairne's existing npc_cairne_bloodhoof AI casts spell 23123 when gossip action is 0. Do NOT replace his ScriptName or allow PLR selection to trigger the existing action. The reserved conversation SQL currently has option IDs 0; native dispatch order and action mapping must be verified before integration and revised if needed. Preserve all old services and dialogue. Hadoken/Hamuul existing menu options must be preserved; Vark/Motega require additive gossip support. Inspect existing menu/condition and NPC AI callbacks before connecting any entries. No NPC gossip callbacks changed this checkpoint.
- The core exposes AllCreatureScript gossip selection and PlayerScript update/logout/map change hooks, as well as OnPlayerQuestComputeXP. Need verify native gossip hook execution order before deciding adapter implementation. No XP override implemented or required.

## XP decision — owner clarification
The planner XP figures are rough guidelines, not exact requirements. Standard positive QuestXP.dbc difficulty indexes selected: Q1–Q4 and Q8–Q9 index 1; Q5–Q7 index 5. Owner DBC row values in quest order: 410,455,455,455,4820,4590,5050,505,505 (17245 total before normal player-level and server/module scaling). SQL commit 72ae89922eee716a91da7092e8dcdec2e1e837a7 replaces zero placeholders. Quest levels, objectives and reputation unchanged. No QuestXP.dbc modification or C++ XP override required. Verify actual displayed and granted XP at gameplay test.

## Native ceremony checkpoint
- Native adapter: 6146b55b86b0460ba1abd1593b01370e8c5c1bc4; Q3 start SQL preview: d6245a628936c9cc182ee2b96b8ff63fc1c5ab37; loader registration: 1e5621264c0a71b91f55c0c9ebfa2eb3b7379437. All files read back from development branch.
- Q3 text from planner v1.5 p.5. Use Unit::Whisper private delivery (core implementation directly addresses the selected player). Render ritual emotes as private descriptive text rather than globally changing the Elder's animations. Use per-player CustomData, GUID lookup each tick, same map/phase and provisional 15-yard radius, alive and active/uncredited Q3, cancel on logout/map change/teleport/abandonment. Final revalidation before KilledMonsterCredit. No spells, forced posture, forced movement or items removed by adapter. Native compilation, actual client text, interruption boundaries, credit, multiple-player behavior and quest transitions remain unverified.
- Q3 SQL preview requires earlier fixture records, one unique Elder menu, no existing options or conditions, and the expected Q3 objective. Do not deploy previews alone.
- NPCHandler/MiscHandler dispatch inspection: creature AI sGossipSelect executes BEFORE global AllCreatureScript selection. For Cairne, existing sGossipSelect casts 23123 on gossip list ID 0. Reserved dialogue options must avoid ID 0 and preserve all existing NPC behavior; native global selection can handle final objective credit after the existing AI callback. Five regional/final conversation adapters and additive entry options remain outstanding.
- No new DBC edits; standard quest XP decision unchanged. No native build, SQL execution, live deployment or stable merge in this checkpoint.

## Elder gossip integration checkpoint
- 05 conversation options and conditions now use reserved option/list ID 90 (0e24b91a0860270a4fe81abfdced02f2762870e8); Cairne's existing option 0 remains untouched. 08 additive entry preview (343edf96701002304401d522815fa1538a97dd03) copies first actual choices and conditions to Hadoken 6228, Hamuul 1629 and Cairne 5851. Vark and Motega get default menus 31020/31030 and gossip flag added to questgiver flag 2. No existing template scripts or text overwritten. Hamuul exact existing name is Arch Druid Hamuul Runetotem. Existing base menus and flag values checked against private owner export, which has one spawn per elder with no spawn-level npcflag/ScriptName overrides. Reverify current DB before release.
- Native final selection adapter (87b2f87a4d9392f4854509dbfa76dbfd476c937e), loader registration (bf2ef6bf6da423e8cf7c1161b97a264064c0db8c). Standard DB gossip handles intermediate responses; final callback checks expected NPC, active menu, sole option 90, destination, quest status and prior credit, Hamuul prerequisite for Cairne. Calls KilledMonsterCredit and prepares the final response with updated quest list. Native interaction checks used, no changes to ordinary scripts. Static mapping checks on exact branch readback: 5/5 final menu/option destinations and quest conditions matched, loader registration present, both SQL files rollback-only. Not native compilation or DB execution.
- Test ordinary NPC quest list and services for non-participants, especially Vark/Motega whose default interaction now becomes gossip; check actual branch offer immediately after final response, Q4 turn-in, Q8 final credit, interruption/restart, all NPCs and Cairne's original Hoofprint. Existing Hadoken/Hamuul fallback menu had no applicable visible option (generic questgiver option skipped by core); verify current data and non-participant behavior. No new DBC changes. Remaining: bot policy, combined SQL, Elder spawn, compile/test/release.
