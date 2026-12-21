# RFC — first boss-equipment playtest

Owner: CosmicCuddle. Test instructions, not deployment authorization.
This is a bounded Stage 2 loot smoke test, not Stage 6 effect acceptance.

## Entry conditions

- Finish isolated native loaded-content and storage checks. Resolve failures.
- Review the exact test build and matching world SQL/client/server DBC package.
- Use a separately approved, playable disposable clone with matching RFC source,
  loaded original loot/reference data, unique database names and separate client
  patch copy. The GitHub startup fixture is temporary and not player-accessible.
- Verify all 31 effective item records and existing loot group/closure checks
  against that clone. Preserve current quest chain, custom rules, IP and
  Playerbots. Do not copy the hosted PLR exclusion into an installed realm.
- Only after owner approval, enable the existing provider's two activation
  gates in a test-only build. Do not add another runtime audit or production
  switch. Current development registration stays disabled.
- The incoming multi-target proc blocker remains unresolved. Use existing
  equipment for combat, inspect and loot the new equipment only; do not equip
  or activate new effects during this loot-only smoke test. Area spells must
  have matching bindings even in this limited test. No production use.

## Short owner test

1. Enter RFC on an eligible test character with a normal clean instance.
   Kill each original boss through ordinary combat; do not summon a replacement
   or use a GM kill command, because source and reward eligibility are part
   of the implementation. Record a screenshot of each corpse before looting.
2. Check the four pools below. Expect one dedicated equipment item per boss
   and possibly a second listed eligible green. No duplicate dedicated item
   on one corpse. Ordinary incidental items are separate. A quest-eligible
   character must still see Taragaman's heart (14540).
3. Loot an equipment item and verify it appears in bags with correct name,
   quality, level and stats, using the matching client patch. Keep new effects
   unequipped until functional effect validation.
4. On a second clean run with a normal party (including a bot if available),
   check normal group loot, visible loot and loot award. Use ordinary instance
   reset with everyone outside. No global instance unlock or GM spawn.
5. Report any missing item, unexpected duplicate, absent eligible quest heart,
   incorrect tooltip, loot-rights problem, crash or existing gameplay
   regression; stop the test if found. Four corpse screenshots and a short
   note are enough for the initial solo smoke test.

No large manual grind is required. Native sampled distribution testing and
full gameplay compatibility remain separate engineering evidence. A few
boss kills cannot prove 25% or 2% rates. A horn is not guaranteed in the
first clear. Generated corpse contents and per-character visibility are
different, particularly for quest items.

## Expected probabilities (derived from the committed policy)

A primary draw is guaranteed. Independently, a secondary gate passes with
probability 1/4. Eligible green weights are renormalized after excluding
the selected primary. For item i the either-slot probability is its primary
probability plus the sum over other primary choices of primary probability
times 1/4 times its adjusted secondary weight. The same item cannot occupy
both slots. Five preserved original green items are primary-only by design.

| Dedicated equipment per four-boss clear | Probability |
|---:|---:|
| 4 | 31.640625% |
| 5 | 42.1875% |
| 6 | 21.09375% |
| 7 | 4.6875% |
| 8 | 0.390625% |

Expected count: 1.25 per boss, 5 per clear. Horns: 2% each, 6% any horn per
Bazzalan kill, mutually exclusive primary outcomes. These are mathematical
expectations of the reviewed policy, not measured native gameplay results.

### Oggleflint

| Entry | Item | Primary | Secondary eligible | Chance per kill (either slot) |
|---:|---|---:|---|---:|
| 102000 | Oggleflint's Bonecrusher | 15% | No | 15.00% |
| 102001 | Troggbone Bulwark | 15% | No | 15.00% |
| 102002 | Flintstone Bow | 15% | No | 15.00% |
| 102003 | Rockhide Leggings | 20% | Yes | 28.82% |
| 102004 | Trogg Chieftain's Band | 15% | Yes | 22.35% |
| 102005 | Earthcaller's Staff | 20% | Yes | 28.82% |

### Taragaman

| Entry | Item | Primary | Secondary eligible | Chance per kill (either slot) |
|---:|---|---:|---|---:|
| 14145 | Cursed Felblade | 10% | No | 10.00% |
| 102006 | Blazing Felblade | 8% | No | 8.00% |
| 102007 | Hungerer's Felblade | 8% | No | 8.00% |
| 102008 | Hungerer's Cleaver | 8% | No | 8.00% |
| 14148 | Crystalline Cuffs | 12% | No | 12.00% |
| 14149 | Subterranean Cape | 12% | No | 12.00% |
| 102009 | Subterranean Shroud | 12% | No | 12.00% |
| 102010 | Emberforged Gauntlets | 15% | Yes | 27.50% |
| 102011 | Smouldering Ember | 15% | Yes | 27.50% |

### Jergosh

| Entry | Item | Primary | Secondary eligible | Chance per kill (either slot) |
|---:|---|---:|---|---:|
| 14150 | Robe of Evocation | 18% | No | 18.00% |
| 14147 | Cavedweller Bracers | 17% | No | 17.00% |
| 14151 | Chanting Blade | 12% | No | 12.00% |
| 102012 | Invoker's Ritual Blade | 13% | No | 13.00% |
| 102013 | Invoker's Wand | 14% | No | 14.00% |
| 102014 | Searing Blade Grimoire | 14% | Yes | 26.96% |
| 102015 | Pendant of Dark Rituals | 12% | Yes | 24.04% |

### Bazzalan

| Entry | Item | Primary | Secondary eligible | Chance per kill (either slot) |
|---:|---|---:|---|---:|
| 102016 | Bazzalan's Fang | 10% | No | 10.00% |
| 102017 | Bazzalan's Wicked Fang | 10% | No | 10.00% |
| 102018 | Satyrhide Footpads | 20% | No | 20.00% |
| 102019 | Cloak of the Betrayer | 18% | Yes | 26.34% |
| 102020 | Shadowstalker Belt | 17% | Yes | 25.05% |
| 102021 | Gloves of Forbidden Rituals | 19% | Yes | 27.60% |
| 102022 | Horn of Bazzalan | 2% | No | 2.00% |
| 102023 | Enchanted Horn of Bazzalan | 2% | No | 2.00% |
| 102024 | Hardened Horn of Bazzalan | 2% | No | 2.00% |

## Stop and restore

Stop the isolated test realm on a failure. Preserve its logs and screenshots.
Restore or discard its test-only database, binaries and client/server patch
copies as a matched set. Do not delete awarded items or alter the live realm.
No production installation, stable merge or activation is authorized by this
checklist.
