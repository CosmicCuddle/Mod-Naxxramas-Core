# Hunter ammunition — raid-tier policy

Owner direction, 2026-12-04: implement equivalent arrow and bullet supplies at every tier; inherit previous ammunition where no canonical upgrade has unlocked. Preserve the previous one-premium-stack plus standard quiver allocation. First release scope is Vanilla; later expansion upgrades must be researched against their own IP stages.

## Candidate Vanilla catalog (research, not permission to grant)

| Type | Ordinary vendor backup | Optional earned premium |
| --- | --- | --- |
| Bow or crossbow | Jagged Arrow 11285 | Doomshot 12654, LBRS, required level 54, item level 59 |
| Gun | Accurate Slugs 11284 | Miniature Cannon Balls 13377, Stratholme Cannon Master Willey, required level 56, item level 61 |

Miniature Cannon Balls are a Vanilla dungeon drop; the existing item-level-60 ceiling cannot be used as a universal era classifier. Require a narrow, explicitly reviewed item identity/source/level exception, not a general ceiling increase. The existing owner-approved Doomshot exception requires actual possession and selection, separate default-off enablement, and a maximum 200-piece refill target. Proposed equivalent bullet policy must be tested before activation. No new free grants of unapproved rare, crafted, quest, PvP or expansion ammunition.

Thorium Headed Arrow 18042 and Thorium Shells 15997 remain selected-only under the separate existing opt-in. Consider these and Alterac Valley ammunition only after source, stage and acquisition restrictions are confirmed. Do not assume a higher raid tier unlocks either.

## Tier inheritance

All seven implemented Vanilla instance raid profiles (mc, onyxia, bwl, zg, aq20, aq40, naxx), Kazzak/Azuregos and future Emerald Dragons should inherit the same verified initial Vanilla catalog unless the actual server data establishes a legitimate tier upgrade. No fabricated upgrade based on raid item level. IP stage represents completed progression, not the current raid tier; use the actual effective stage and encounter availability. Exact IP stage gates and live item metadata still need verification. Do not extend Vanilla supplies to later-era bots simply because their character level fits.

## Distribution and acceptance

- Preserve existing ammunition/weapon and legitimate inventory. No deletion or conversion.
- Equivalent 200-piece premium allocation and ordinary backup; existing owned ammo counts toward the cap.
- Full compatible equipped-quiver/pouch supply in 200-piece logical slots, respecting actual capacity. Prior 16-slot MC plan is 200 premium + 3000 standard; equivalent gun case requires reviewed bullet policy. Do not force a 16-slot container on a bot with a smaller one.
- Scope to explicit raid preparation, not automatic free refill on updates, login, or combat. Preserve owner eligibility, cooldown, and default-off options.
- Validate every native destination and observed stored count. No spill into unrelated inventory in quiver mode.
- Verify native selection/switching when preferred ammo is exhausted; inventory-only grants do not prove shots work.
- Test bows, crossbows, guns, wrong ammo, no selection, existing rare inventory, empty/full/mixed quivers, missing templates, wrong level/era, duplicate calls, pet absent, disabled options, all raid profiles and prior dungeon behavior.
- The recovered code is initial MC-only quiver logic, not the completed tier-wide implementation. Do not merge or enable until composition, native compilation and runtime acceptance.

References:
- https://classicdb.ch/?item=12654
- https://classicdb.ch/?item=13377
- https://warcraft.wiki.gg/wiki/Ammunition
- https://github.com/CosmicCuddle/Mod-Naxxramas-Core/issues/31
- https://github.com/CosmicCuddle/Mod-Naxxramas-Core/pull/290
