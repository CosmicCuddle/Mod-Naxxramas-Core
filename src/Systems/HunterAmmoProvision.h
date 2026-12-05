#ifndef NAXXRAMAS_CORE_HUNTER_AMMO_PROVISION_H
#define NAXXRAMAS_CORE_HUNTER_AMMO_PROVISION_H

#include "RaidAmmoLoginBinding.h"

#include <cstdint>
#include <string_view>

class Player;
class ObjectGuid;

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
        // Observed accessible stock after validated raid-quiver preparation only.
        // Legacy dungeon results and refusals leave this zero.
        uint32_t raidBackupStock = 0;
    };

    // Shared owner/session/weapon validation; caller supplies fresh identities
    // in the native execution context. This is not itself an authorization.
    bool RaidAmmoOwnerMatches(Player* owner, Player* bot, ObjectGuid const& preparedWeapon,
                             ObjectGuid const& preparedGroup, uint32_t preparedInstance);

    // Dormant review adapter; future caller must authenticate the current scope
    // and serialize inventory/selection reads and mutation on the native owner context.
    // Returns true only when existing standard ammo is successfully selected.
    bool TrySelectRaidBackupAmmo(Player* owner, Player* bot, std::string_view raidProfile,
                                 uint32_t preparedStandardId, ObjectGuid const& preparedWeapon,
                                 ObjectGuid const& preparedGroup, uint32_t preparedInstance,
                                 RaidAmmoLoginBinding preparedLogin, bool currentScopeValidated);

    // Only called by the already authenticated, cooldown-limited
    // Bot Consumables preparation command. NEVER a per-tick refill.
    Result TopUpHunterAmmo(Player* bot, uint32_t effectiveLevel,
                           std::string_view raidProfile = {});
}
#endif // NAXXRAMAS_CORE_HUNTER_AMMO_PROVISION_H
