#pragma once

#include <cstdint>
#include <string_view>

namespace NaxxramasRaidConsumables
{
    struct Profile
    {
        std::string_view Command;
        char const* Label;
        std::uint32_t MapId;
        std::uint32_t ProtectionItem;
        char const* ProtectionName;
        bool ClassicDifficultyRequired;
    };

    // Onyxia and Naxx40 reuse the Wrath maps at IP's internal heroic difficulty.
    // Protection is the initial raid-wide preparation, not a boss-specific rotation.
    inline constexpr Profile Profiles[] = {
        {"mc", "Molten Core", 409, 13457, "Greater Fire Protection", false},
        {"onyxia", "Onyxia's Lair", 249, 13457, "Greater Fire Protection", true},
        {"bwl", "Blackwing Lair", 469, 13457, "Greater Fire Protection", false},
        {"zg", "Zul'Gurub", 309, 13458, "Greater Nature Protection", false},
        {"aq20", "Ruins of Ahn'Qiraj", 509, 13458, "Greater Nature Protection", false},
        {"aq40", "Temple of Ahn'Qiraj", 531, 13458, "Greater Nature Protection", false},
        {"naxx", "Naxxramas (40)", 533, 13456, "Greater Frost Protection", true}
    };

    constexpr Profile const* Find(std::string_view command)
    {
        if (command == "ony" || command == "onyxia40")
            command = "onyxia";
        if (command == "naxx40")
            command = "naxx";
        for (Profile const& profile : Profiles)
            if (profile.Command == command)
                return &profile;
        return nullptr;
    }

    constexpr Profile const* FindByMap(std::uint32_t mapId)
    {
        for (Profile const& profile : Profiles)
            if (profile.MapId == mapId)
                return &profile;
        return nullptr;
    }

    constexpr bool LocationAllowed(Profile const& profile, std::uint32_t mapId, bool raid,
        std::uint32_t level, bool classicDifficulty)
    {
        if (mapId != profile.MapId)
            return false;
        // Keep the established MC map-only profile restriction.
        if (profile.Command == "mc")
            return true;
        return raid && level >= 50 && level <= 60 &&
            (!profile.ClassicDifficultyRequired || classicDifficulty);
    }
}
