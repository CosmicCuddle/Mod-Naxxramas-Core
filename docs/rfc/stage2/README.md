# RFC Stage 2 — boss equipment catalogue (candidate only)

Owner: CosmicCuddle. Authority: v1.0 master specification, later quality/secondary-pool decisions and scoped Stage 1 acceptance recorded in the RFC rolling handover. All 25 new rows are Bind on Pickup, fixed-stat equipment, stack size one. The existing five unchanged original items 14145,14147,14149,14150,14151 must not be rewritten. All 31 boss equipment identities remain in the approved selection policy.

The tab-separated catalogue is the reviewed attribute input, not an executable SQL migration. Prices are copper. Stats use native ItemMod IDs 3 Agility,4 Strength,5 Intellect,6 Spirit,7 Stamina,45 Spell Power. Weapon damage school0 Physical,5 Shadow. A zero effect_role means no custom effect. Nonzero effect_role is a provisional role ID, not a loadable spell. All new stats are explicit, not inherited from comparator items.

Model_ref supplies candidate Item.dbc structural fields; display supplies candidate display ID. Felblade variants use original14145 appearance, Shroud uses original14149, Ritual Blade uses original14151. Other appearances need thematic and client verification. Horns use the trinket structural reference21566 with proposed horn icons; no PvP flags, skill, faction or other unrelated restrictions are inherited. Horn family category90 is equip-only, maximum one across all three, with shared cooldown required. The catalogue records both unique-equipped flags and family membership; actual category and cooldown data do not exist yet.

Economy: approved reference prices, durability and conventional level-matched disenchant brackets. For Smouldering Ember and Searing Blade Grimoire, select ordinary armour-style green iLvl20 disenchant skill1/template2 rather than copying the anomalous offhand comparator skill25/template22; retain this explicit choice for disposable economy verification. Ring102004 also uses level-matched armour-style1/2. No shared disenchant templates are edited.

## Existing Crystalline Cuffs (14148)

Guard against installed snapshot drift: original green quality2, iLvl18, required13, armor14, +1 Intellect/+2 Spirit, no spell power, durability20, existing display24983. Approved changes only: quality3, iLvl19, required14, armor16, +3 Intellect/+2 Spirit/+4 Spell Power. Preserve original appearance and unspecified fields. Quality-related disenchant handling requires exact preimage review before migration; do not guess existing price, flags or disenchant fields. Five other originals stay unchanged, including green quality.

## Effect role contracts

- 90100: Bonecrusher, 10 Physical to one other engaged non-CC target, ~2 PPM.
- 90101: Flintstone Bow, ranged hit, 8 Physical to one other engaged non-CC target, ~2 PPM.
- 90102: Blazing Felblade, 18 Fire over 6 seconds, ~2 PPM.
- 90103: Hungerer's Felblade, drain 12 health to wielder, ~1.5 PPM.
- 90104: Hungerer's Cleaver, 12 Fire to primary and up to two other engaged non-CC enemies within five yards of primary, ~1.5 PPM.
- 90105: Bazzalan's Fang, 18 Nature over 9 seconds, 6 per 3 seconds, non-stacking Poison separate from Rogue poison, ~2 PPM.
- 90106: Wicked Fang, 10 additional Physical, ~1.5 PPM.
- 90109/90110: +6 Fire/+5 Shadow spell damage respectively, not general spell power.
- 90111/90112/90113: horn on-use +10 AP/+8 SP/+100 armor respectively, 15 seconds, shared 300-second cooldown, no passive stats.

Effects need Stage 6 native event, scaling, target and cooldown validation. No recursion or pulling unengaged targets, no breaking CC. No effect or DBC is installed by this catalogue.

## Verification

`python tests/rfc/verify_boss_catalogue.py --catalogue docs/rfc/stage2/boss-items.tsv --dbc-dir /path/to/read-only/dbc-copy`

Verifier reads snapshot bytes, checks layout, duplicate IDs and candidate collisions, candidate displays and basic catalogue invariants, outputs 25 proposed Item.dbc structural rows as JSON to stdout. It is not a writer, full item-template generator, activation check or proof of matching client bytes. Requires fresh exact snapshot before writing any definitions. SQL migrations remain outside scanned updater directories until separately validated; no production changes or activation.
