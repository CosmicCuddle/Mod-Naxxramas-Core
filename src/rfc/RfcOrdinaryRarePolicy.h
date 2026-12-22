#pragma once
#include <array>
#include <cstdint>

namespace Naxxramas::Rfc
{
inline constexpr std::array<std::uint32_t, 3> OrdinaryRareItems{102040,102041,102042};

constexpr bool IsOrdinaryRfcEntry(std::uint32_t entry)
{
    return entry >= 11318 && entry <= 11324;
}

// One draw per eligible corpse; each of the first three tickets is unique.
// All 997 other tickets award nothing. Never retry or reroll on refusal.
constexpr std::uint32_t SelectOrdinaryRare(std::uint32_t ticket)
{
    return ticket < OrdinaryRareItems.size() ? OrdinaryRareItems[ticket] : 0;
}
}
