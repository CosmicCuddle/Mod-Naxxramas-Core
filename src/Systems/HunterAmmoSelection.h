#ifndef NAXXRAMAS_CORE_HUNTER_AMMO_SELECTION_H
#define NAXXRAMAS_CORE_HUNTER_AMMO_SELECTION_H

#include <cstdint>
#include <string_view>

// Research-only selection policy for an opt-in Bot Consumables feature.
// The live C++ caller STILL validates item_template, ranged weapon durability,
// actual ammo compatibility, effective IP/dungeon cap and inventory capacity.
// Numeric subclasses here are from pinned AzerothCore ItemTemplate.h:
// bow 2, gun 3, crossbow 18; projectile arrow 2, bullet 3.
namespace NaxxramasHunterAmmo
{
    enum class Decision : uint8_t
    {
        Selected,
        VendorFallback,
        UnsupportedWeapon,
        UnsupportedSelectedAmmo,
        LevelTooLow
    };

    struct Selection
    {
        uint32_t itemId = 0;
        uint32_t projectileSubclass = 0;
        Decision decision = Decision::UnsupportedWeapon;
    };

    struct KnownAmmo
    {
        uint32_t itemId;
        uint32_t projectileSubclass;
        uint32_t requiredLevel;
        bool vendorFallback;
    };

    // Conservative Classic catalog, not the entire WotLK item database.
    // Quest-exchanged / engineered Thorium ammunition is never a vendor
    // fallback and is only replenished when already selected AND a separate
    // default-DENY owner configuration explicitly permits duplication.
    constexpr KnownAmmo Catalog[] =
    {
        {2512, 2, 1, true},    // Rough Arrow
        {2515, 2, 10, true},   // Sharp Arrow
        {3030, 2, 25, true},   // Razor Arrow
        {11285, 2, 40, true}, // Jagged Arrow
        {18042, 2, 52, false},// Thorium Headed Arrow, selected-only
        {2516, 3, 1, true},    // Light Shot
        {2519, 3, 10, true},   // Heavy Shot
        {3033, 3, 25, true},   // Solid Shot
        {11284, 3, 40, true}, // Accurate Slugs
        {15997, 3, 52, false} // Thorium Shells, selected-only
    };

    // Pure arithmetic policy for repeatable, inventory-safe top-ups.
    // maxCount <= 0 means unlimited in the item template, NOT unlimited
    // supply; the separately configured 1..1000 hard ceiling still applies.
    constexpr uint32_t TargetCount(int32_t configuredTarget, int32_t maxCount)
    {
        uint32_t bounded = configuredTarget < 1 ? 1u :
            configuredTarget > 1000 ? 1000u :
            static_cast<uint32_t>(configuredTarget);

        if (maxCount > 0 && static_cast<uint32_t>(maxCount) < bounded)
            bounded = static_cast<uint32_t>(maxCount);

        return bounded;
    }

    constexpr uint32_t Shortfall(uint32_t current, uint32_t target)
    {
        return current < target ? target - current : 0u;
    }

    // Core AddItem may store fewer pieces than requested if anything goes
    // wrong, so account for actual observed change, never assumed success.
    constexpr uint32_t ObservedAdded(uint32_t before, uint32_t after,
                                     uint32_t attempted)
    {
        uint32_t const delta = after > before ? after - before : 0u;
        return delta < attempted ? delta : attempted;
    }

    constexpr uint32_t ProjectileForWeapon(uint32_t weaponSubclass)
    {
        return weaponSubclass == 2 || weaponSubclass == 18 ? 2 :
               weaponSubclass == 3 ? 3 : 0;
    }

    // A single controlled rare-allocation target, not the WotLK 1000-arrow
    // inventory stack size. 200 keeps the rest of the 600-arrow allowance
    // available for ordinary vendor ammunition.
    constexpr uint32_t DoomshotItemId = 12654;
    constexpr uint32_t DoomshotRareAllocation = 200;
    constexpr uint32_t MoltenCoreQuiverSlotTarget = 200;
    constexpr uint32_t MoltenCoreQuiverSlotCount = 16;

    // Independent owner-approved raid targets. Keep the legacy dungeon
    // rare allocation above unchanged.
    constexpr uint32_t RaidPremiumTarget = 600;
    constexpr uint32_t RaidStandardTarget = 2200;
    constexpr uint32_t MiniatureCannonBallsItemId = 13377;

    struct RaidAmmo
    {
        uint32_t premiumItem;
        uint32_t standardItem;
        uint32_t subclass;
        uint32_t premiumMinLevel;
        uint32_t premiumItemLevel;
    };

    // Vanilla inherits one catalog for every currently supported encounter.
    // The caller must independently validate the actual IP era and scope.
    constexpr bool IsVanillaRaidAmmoProfile(std::string_view profile, uint32_t map)
    {
        return (profile == "mc" && map == 409) ||
            (profile == "onyxia" && map == 249) ||
            (profile == "bwl" && map == 469) ||
            (profile == "zg" && map == 309) ||
            (profile == "aq20" && map == 509) ||
            (profile == "aq40" && map == 531) ||
            (profile == "naxx" && map == 533) ||
            (profile == "kazzak" && map == 0) ||
            (profile == "azuregos" && map == 1);
    }

    constexpr RaidAmmo VanillaRaidAmmo(uint32_t weaponSubclass)
    {
        return ProjectileForWeapon(weaponSubclass) == 2
            ? RaidAmmo{DoomshotItemId, 11285, 2, 54, 59}
            : ProjectileForWeapon(weaponSubclass) == 3
                ? RaidAmmo{MiniatureCannonBallsItemId, 11284, 3, 56, 61}
                : RaidAmmo{};
    }

    constexpr bool PremiumEligible(RaidAmmo ammo, uint32_t selected,
        uint32_t owned, uint32_t level, bool optIn)
    {
        return optIn && ammo.premiumItem && selected == ammo.premiumItem &&
            owned > 0 && level >= ammo.premiumMinLevel && level <= 60;
    }

    constexpr uint32_t RaidSlotShortfall(uint32_t owned, uint32_t target,
        uint32_t inSlot, uint32_t slotLimit)
    {
        uint32_t remaining = Shortfall(owned, target);
        uint32_t capacity = Shortfall(inSlot, slotLimit);
        return remaining < capacity ? remaining : capacity;
    }

    // A true quiver layout is counted per slot, not inferred from inventory
    // total. The item_template stack size may be smaller than 200.
    constexpr uint32_t QuiverSlotTarget(int32_t actualStackSize)
    {
        return actualStackSize <= 0 ? 0u :
            static_cast<uint32_t>(actualStackSize) < MoltenCoreQuiverSlotTarget
                ? static_cast<uint32_t>(actualStackSize)
                : MoltenCoreQuiverSlotTarget;
    }

    constexpr uint32_t DoomshotAllocationTarget(uint32_t totalTarget,
                                                uint32_t selectedAmmoId,
                                                uint32_t weaponSubclass,
                                                uint32_t effectiveLevel,
                                                uint32_t existingDoomshot,
                                                bool optIn)
    {
        if (!optIn || selectedAmmoId != DoomshotItemId ||
            ProjectileForWeapon(weaponSubclass) != 2 ||
            effectiveLevel < 54 || existingDoomshot == 0)
            return 0;
        return totalTarget < DoomshotRareAllocation
            ? totalTarget : DoomshotRareAllocation;
    }

    constexpr bool IsApprovedVendorAmmo(uint32_t itemId)
    {
        for (KnownAmmo const& ammo : Catalog)
            if (ammo.itemId == itemId)
                return ammo.vendorFallback;
        return false;
    }

    inline Selection ChooseAmmo(uint32_t weaponSubclass,
                                uint32_t selectedAmmoId,
                                uint32_t effectiveLevel,
                                bool allowSelectedNonVendor = false)
    {
        uint32_t const wanted = ProjectileForWeapon(weaponSubclass);
        if (!wanted)
            return {0, 0, Decision::UnsupportedWeapon};

        if (selectedAmmoId)
        {
            for (KnownAmmo const& item : Catalog)
            {
                if (item.itemId != selectedAmmoId)
                    continue;

                // Prefer the existing selection only when it can be supplied
                // legally. Keep rare/quest/earned ammunition untouched.
                if (item.projectileSubclass == wanted &&
                    item.requiredLevel <= effectiveLevel &&
                    (item.vendorFallback || allowSelectedNonVendor))
                    return {item.itemId, wanted, Decision::Selected};

                break;
            }
        }

        // Unsupported, mismatched, out-of-level or protected selected ammo
        // remains SELECTED, but can have separate ordinary vendor backup
        // placed in bags. Never overwrite PLAYER_AMMO_ID or mint arbitrary rare ammo.
        // With nothing selected, the same safe vendor fallback applies.
        Selection best{0, wanted, Decision::LevelTooLow};
        for (KnownAmmo const& item : Catalog)
        {
            if (item.vendorFallback &&
                item.projectileSubclass == wanted &&
                item.requiredLevel <= effectiveLevel)
            {
                best = {item.itemId, wanted, Decision::VendorFallback};
            }
        }
        if (!best.itemId && selectedAmmoId)
            return {0, wanted, Decision::UnsupportedSelectedAmmo};
        return best;
    }
}
#endif // NAXXRAMAS_CORE_HUNTER_AMMO_SELECTION_H
