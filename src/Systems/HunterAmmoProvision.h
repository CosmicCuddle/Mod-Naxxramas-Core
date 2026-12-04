#ifndef NAXXRAMAS_CORE_HUNTER_AMMO_PROVISION_H
#define NAXXRAMAS_CORE_HUNTER_AMMO_PROVISION_H

#include <cstdint>
#include <string_view>

class Player;

namespace NaxxramasHunterAmmo
{
    enum class Status : uint8_t
    {
        Disabled,
        SkippedNotEligible,
        NoCompatibleRangedWeapon,
        UnsupportedSelection,
        ItemRejected,
        AlreadySupplied,
        NoBagSpace,
        NoMatchingQuiver,
        AddedSelectedAmmo,
        AddedVendorAmmoNeedsSelection
    };

    struct Result
    {
        uint32_t added = 0;
        uint32_t itemId = 0;
        Status status = Status::Disabled;
        uint32_t premiumAdded = 0;
        uint32_t standardMissing = 0;
        uint32_t premiumMissing = 0;
        bool needsSelection = false;
    };

    // Only called by the already authenticated, cooldown-limited
    // Bot Consumables preparation command. NEVER a per-tick refill.
    Result TopUpHunterAmmo(Player* bot, uint32_t effectiveLevel,
                           std::string_view raidProfile = {});
}
#endif // NAXXRAMAS_CORE_HUNTER_AMMO_PROVISION_H
