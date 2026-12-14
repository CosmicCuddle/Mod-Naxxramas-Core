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
- Planner lists 210 reputation but nine individual rewards total 195. Preserve individual figures (10,25,10,25,25,25,25,25,25) pending any explicit adjustment. XP target 14500; verify reward scaling and no gold conversion.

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
