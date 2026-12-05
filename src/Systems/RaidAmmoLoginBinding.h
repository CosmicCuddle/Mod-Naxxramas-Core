#pragma once
#include <cstdint>

namespace NaxxramasHunterAmmo
{
    // Capture before preparation, not when a delayed selection is consumed.
    // Zero means there is no authoritative live login. Matching epochs are
    // necessary, but do not prove group, encounter or native object lifetime.
    struct RaidAmmoLoginBinding
    {
        std::uint64_t owner = 0;
        std::uint64_t bot = 0;
        std::uint64_t ownerScope = 0;
        std::uint64_t botScope = 0;

        constexpr bool Matches(std::uint64_t currentOwner, std::uint64_t currentBot) const noexcept
        {
            return owner && bot && owner == currentOwner && bot == currentBot;
        }

        constexpr bool MatchesScope(std::uint64_t currentOwner, std::uint64_t currentBot) const noexcept
        {
            return ownerScope && botScope && ownerScope == currentOwner && botScope == currentBot;
        }
    };
}
