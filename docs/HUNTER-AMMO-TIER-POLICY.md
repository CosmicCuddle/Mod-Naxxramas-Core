# Hunter ammunition — raid-tier policy

Owner direction, 2026-12-04: implement equivalent arrow and bullet supplies at every tier; inherit previous ammunition where no canonical upgrade has unlocked. Owner's updated allocation supersedes the previous one-stack plan: **600 premium + 2,200 standard = 2,800 pieces** per eligible Hunter per raid preparation. Apply the same quantity targets to arrows and bullets in each supported tier. First release scope is Vanilla; later expansion upgrades must be researched against their own IP stages.

## Candidate Vanilla catalog (research, not permission to grant)

| Type | Ordinary vendor backup | Optional earned premium |
| --- | --- | --- |
| Bow or crossbow | Jagged Arrow 11285 | Doomshot 12654, LBRS, required level 54, item level 59 |
| Gun | Accurate Slugs 11284 | Miniature Cannon Balls 13377, Stratholme Cannon Master Willey, required level 56, item level 61 |

Miniature Cannon Balls are a Vanilla dungeon drop; the existing item-level-60 ceiling cannot be used as a universal era classifier. Require a narrow, explicitly reviewed item identity/source/level exception, not a general ceiling increase. The existing owner-approved Doomshot exception requires actual possession and selection, separate default-off enablement, and a previously approved 200-piece refill target, now superseded by the owner's 600-piece premium target for the new tier-aware raid mode. Proposed equivalent bullet policy must be tested before activation. No new free grants of unapproved rare, crafted, quest, PvP or expansion ammunition.

Thorium Headed Arrow 18042 and Thorium Shells 15997 remain selected-only under the separate existing opt-in. Consider these and Alterac Valley ammunition only after source, stage and acquisition restrictions are confirmed. Do not assume a higher raid tier unlocks either.

## Tier inheritance

All seven implemented Vanilla instance raid profiles (mc, onyxia, bwl, zg, aq20, aq40, naxx), Kazzak/Azuregos and future Emerald Dragons should inherit the same verified initial Vanilla catalog unless the actual server data establishes a legitimate tier upgrade. No fabricated upgrade based on raid item level. IP stage represents completed progression, not the current raid tier; use the actual effective stage and encounter availability. Exact IP stage gates and live item metadata still need verification. Do not extend Vanilla supplies to later-era bots simply because their character level fits.

## Distribution and acceptance

- Preserve existing ammunition/weapon and legitimate inventory. No deletion or conversion.
- Independent raid top-up targets: 600 premium and 2,200 standard (2,800 total target). Existing eligible ammunition in accessible bags counts toward each respective target. Never delete existing excess, add 2,800 on every command, or treat unused premium allowance as permission to exceed the standard target. Premium eligibility and provenance gates remain in force; if premium cannot be supplied, provide eligible standard ammo up to its target.
- For a 16-slot container with 200-piece logical slots, the intended layout is three premium slots and eleven standard slots, leaving two slots available when initially empty. Respect actual equipped quiver/pouch capacity, item stack limits and existing contents; this is a target, not a guarantee of physical slot layout on WotLK. Do not force a 16-slot container on a bot with a smaller one. The previous 200 + 3,000 plan is superseded for the new raid mode. Preserve dungeon behavior unless separately requested.
- Scope to explicit raid preparation, not automatic free refill on updates, login, or combat. Preserve owner eligibility, cooldown, and default-off options.
- Validate every native destination and observed stored count. No spill into unrelated inventory in quiver mode.
- Verify native selection/switching when preferred ammo is exhausted; inventory-only grants do not prove shots work.
- Test bows, crossbows, guns, wrong ammo, no selection, existing rare inventory, empty/full/mixed quivers, missing templates, wrong level/era, duplicate calls, pet absent, disabled options, all raid profiles and prior dungeon behavior. Verify independent shortfalls for 600/2,200, mixed existing stacks, over-target stock, no premium eligibility, smaller containers and repeated preparations.
- The combined draft now implements the initial nine-encounter Vanilla mode (seven instance raids, Kazzak, Azuregos). Future Emerald Dragons and later expansions are not implemented.
- Configuration: HunterAmmo.Enabled, HunterAmmo.Raid.FillQuiver.Enabled, and HunterAmmo.Raid.AllowPremium are independently default OFF. The historical MC-only option aliases the new raid quantities for MC. The historical dungeon rare allocation remains 200 with its separate permission, not the raid 600 target.
- Existing Playerbots FindAmmo and equip actions are reused; automatic selection after depletion is an acceptance test, not a new Naxx ammo-switching implementation. Do not claim automatic switching merely from possession of backup ammo.
- Do not merge or enable until composition, native compilation and runtime acceptance.

References:
- https://classicdb.ch/?item=12654
- https://classicdb.ch/?item=13377
- https://warcraft.wiki.gg/wiki/Ammunition
- https://github.com/CosmicCuddle/Mod-Naxxramas-Core/issues/31
- https://github.com/CosmicCuddle/Mod-Naxxramas-Core/pull/290
