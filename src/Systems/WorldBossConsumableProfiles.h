#pragma once

#include "VanillaRaidConsumableProfiles.h"

namespace NaxxramasWorldBossConsumables
{
    using NaxxramasRaidConsumables::Profile;

    struct WorldBossProfile
    {
        Profile Preparation;
        std::uint32_t CreatureEntry;
        std::uint32_t ZoneId;
    };

    // Outdoor profiles are deliberately separate from instance-map lookup.
    inline constexpr WorldBossProfile Profiles[] = {
        {{"kazzak", "Lord Kazzak", 0, 13459, "Greater Shadow Protection", false}, 12397, 4},
        {{"azuregos", "Azuregos", 1, 13456, "Greater Frost Protection", false}, 6109, 16}
    };

    constexpr WorldBossProfile const* Find(std::string_view command)
    {
        for (WorldBossProfile const& profile : Profiles)
            if (profile.Preparation.Command == command)
                return &profile;
        return nullptr;
    }

    // The runtime caller must resolve the exact visible encounter creature,
    // not a selected NPC with a similar name. No map-wide fallback.
    struct Scope
    {
        std::uint32_t MapId;
        std::uint32_t ZoneId;
        std::uint32_t Level;
        std::uint32_t BossEntry;
        bool OutdoorMap;
        bool InRaid;
        bool SameGroup;
        bool SamePhaseAndMap;
        bool BossAlive;
        bool WithinEncounterRange;
        bool ProgressionAllowed;
    };

    constexpr bool CanPrepare(WorldBossProfile const& profile, Scope const& scope)
    {
        return scope.MapId == profile.Preparation.MapId &&
            scope.ZoneId == profile.ZoneId && scope.BossEntry == profile.CreatureEntry &&
            scope.Level >= 50 && scope.Level <= 60 && scope.OutdoorMap && scope.InRaid &&
            scope.SameGroup && scope.SamePhaseAndMap && scope.BossAlive &&
            scope.WithinEncounterRange && scope.ProgressionAllowed;
    }
}
