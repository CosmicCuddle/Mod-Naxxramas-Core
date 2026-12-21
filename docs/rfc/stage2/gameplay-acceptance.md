# RFC Stage 2 — boss equipment acceptance

Owner: CosmicCuddle. Scope: master v1.0, seven-stage delivery plan and DL092,
DL099–DL102, with subsequent approved preservation and overflow rules.

## Stage boundaries

Stage 2 must prove the boss equipment and native loot behaviour; full spell,
client, proc and bot equipment integration is explicitly Stage 6. Stage 7
requires actual PvE/PvP, balance and final rollback acceptance. Preparatory spell
work already performed is retained, not counted as accepted functional gameplay.
Do not advance a stage without owner acceptance.

The current disposable startup run is content loading only, with replacement
disabled. No character login or corpse generation. Continue to a controlled
test-only enabled provider on a disposable realm, never the production realm.
Do not enable the provider merely because the startup succeeds.

## Native loot acceptance

Use exact current core/module revisions, matching SQL and DBC copies, and
a copy of reviewed RFC spawn/loot data. Record revision, fixture data hash,
actual results, and differences from installed data. No changes to production.

| Case | Required observed result |
|---|---|
| All 31 item definitions, including five untouched originals | Valid effective items; Cuffs only approved eight-field change; exact 25 new definitions |
| Oggleflint 11517 (6 entries), Taragaman 11520 (9), Jergosh 11518 (7), Bazzalan 11519 (9) | One primary from correct weighted pool per eligible native death |
| Secondary | Independent 25% gate, green-only, excludes selected primary, renormalizes remaining secondary weights |
| Three horns | Each 2% of Bazzalan primary rolls; never secondary; no duplicate |
| Four-boss clear | Four to eight dedicated items, mean five over sufficient sampled clears; no counting incidental or quest loot |
| Primary/secondary weights | Existing exhaustive policy test evidence plus native observed sample, distinguish generated corpse loot from what is visible/rolled to a particular player |
| Incidental and quest loot | Preserve native probabilities and group rights, including Taragaman heart 14540; original replacement groups alone suppressed |
| Overflow | Approved priority to dedicated equipment, ordinary cap unchanged, log only actual incidental stacks refused at cap; no reroll, mail or quest suppression |
| Ineligible sources | Non-RFC, non-instance, summons, pets, shared/wrong loot ID, altered exact group or reference overlap use original native path |
| Party composition | Solo, human party and player plus bots; compare generation independent of group size and AutoBalance, preserve normal group loot and IP access |

Use deterministic boundary coverage and sufficient sampled native rolls;
choose sample size/confidence before observing results. Never infer native
probabilities from a single clear. Capture corpse contents before individual
loot filtering and confirm actual visible loot/roll/award separately.
Do not use temporary test grants or test seeds in production.

## Known effect blocker carried to Stage 6

Core 7bffa98e490133252ffa2b052cfe9effc1812bb7:
- Spell.cpp lines 2976 and 2999 call CastItemCombatSpell on each processed
  target, including a normal/critical no-damage-hit path.
- Player.cpp lines 7503–7591 routes the weapon by attack type and rolls PPM
  per invocation. It does not receive originating cast identity.
- Unit.cpp line 2140 invokes the same function for melee damage events.

The seven custom chance-on-hit records (90100–90106) use this native path.
Outgoing proc-suppression attributes do not restrict the *incoming* event
that caused the roll. A multi-target weapon ability can therefore have
multiple roll opportunities; the current secondary-target script does not
solve that. The native source also admits certain successful non-damaging
hits. Neither is an observed gameplay result yet.

Before functional effect acceptance, resolve the exact incoming hit semantics:
one qualifying primary hit per originating attack/cast, actual intended
weapon slot (ranged for Flintstone), no triggered/reflect/pet amplification.
Use a narrowly scoped pre-roll gate for the seven RFC spells, not a global
change to existing weapons, enchants or Rogue poisons. Do not assume a
time-based debounce represents a cast identity. Verify explicit primary
target semantics, misses, immunity/absorb, normal autoattack, next-swing
abilities, off-hand, multi-target abilities and triggered attacks in the
native code before selecting the exact gate. Unspecified hit-event semantics
require review under the master; no approved PPM or damage values changed.

Also carry the actual damage/mitigation, secondary CC and engagement
(including party-only combat), health-leech healing scaling, poison refresh,
horn swap/relog/cooldown, client display and equipment-recognition cases
into Stage 6. All are unaccepted. Area spells must never be used unbound.

## Status

Thirteen native MySQL fixture scenarios passed. Four installed cooldown
conflict checks returned zero. Generated content and focused native compile
evidence retained. Run 50888147605 has passed source/checksum/DBC staging
and is compiling; no native startup or gameplay pass recorded yet.
No production modifications, stable merge or deployment.
