#pragma once

#include <array>
#include <cstddef>
#include <cstdint>
#include <optional>

namespace Naxxramas::Rfc
{
struct Entry
{
    std::uint32_t item;
    unsigned weight;
    bool secondary;
};

struct Pool
{
    Entry const* entries;
    std::size_t size;
};

inline constexpr Entry Oggleflint[] = {
    {102000,15,false}, {102001,15,false}, {102002,15,false},
    {102003,20,true}, {102004,15,true}, {102005,20,true}
};
inline constexpr Entry Taragaman[] = {
    {14145,10,false}, {102006,8,false}, {102007,8,false}, {102008,8,false},
    {14148,12,false}, {14149,12,false}, {102009,12,false},
    {102010,15,true}, {102011,15,true}
};
inline constexpr Entry Jergosh[] = {
    {14150,18,false}, {14147,17,false}, {14151,12,false},
    {102012,13,false}, {102013,14,false}, {102014,14,true}, {102015,12,true}
};
inline constexpr Entry Bazzalan[] = {
    {102016,10,false}, {102017,10,false}, {102018,20,false},
    {102019,18,true}, {102020,17,true}, {102021,19,true},
    {102022,2,false}, {102023,2,false}, {102024,2,false}
};

template <std::size_t N>
constexpr Pool View(Entry const (&entries)[N]) { return {entries,N}; }

constexpr bool ValidPool(Pool pool)
{
    unsigned total = 0;
    unsigned secondaryCount = 0;
    for (std::size_t i = 0; i < pool.size; ++i)
    {
        Entry const& row = pool.entries[i];
        if (!row.item || !row.weight || row.weight > 100)
            return false;
        total += row.weight;
        secondaryCount += row.secondary ? 1u : 0u;
        for (std::size_t j = 0; j < i; ++j)
            if (pool.entries[j].item == row.item)
                return false;
    }
    return total == 100 && secondaryCount >= 2;
}

static_assert(ValidPool(View(Oggleflint)));
static_assert(ValidPool(View(Taragaman)));
static_assert(ValidPool(View(Jergosh)));
static_assert(ValidPool(View(Bazzalan)));

constexpr Pool BossPool(std::uint32_t creature)
{
    switch (creature)
    {
        case 11517: return View(Oggleflint);
        case 11518: return View(Jergosh);
        case 11519: return View(Bazzalan);
        case 11520: return View(Taragaman);
        default: return {nullptr,0};
    }
}

struct Plan
{
    std::uint32_t primary;
    std::uint32_t secondary; // zero when the independent gate fails
};

// Pure policy: caller supplies unbiased integer draws from [0, exclusiveMax).
// This does not establish source eligibility, mutate loot, or reserve slots.
// A failed draw contract produces no plan; never return a partial reward.
template <typename Draw>
std::optional<Plan> SelectBossLoot(std::uint32_t creature, Draw&& draw)
{
    Pool const pool = BossPool(creature);
    if (!pool.size)
        return std::nullopt;

    unsigned ticket = draw(100u);
    if (ticket >= 100u)
        return std::nullopt;
    std::uint32_t primary = 0;
    for (std::size_t i = 0; i < pool.size; ++i)
    {
        Entry const& row = pool.entries[i];
        if (ticket < row.weight)
        {
            primary = row.item;
            break;
        }
        ticket -= row.weight;
    }
    if (!primary)
        return std::nullopt;

    unsigned const gate = draw(4u);
    if (gate >= 4u)
        return std::nullopt;
    if (gate != 0u)
        return Plan{primary,0};

    unsigned total = 0;
    for (std::size_t i = 0; i < pool.size; ++i)
    {
        Entry const& row = pool.entries[i];
        if (row.secondary && row.item != primary)
            total += row.weight;
    }
    if (!total)
        return std::nullopt;
    ticket = draw(total);
    if (ticket >= total)
        return std::nullopt;
    for (std::size_t i = 0; i < pool.size; ++i)
    {
        Entry const& row = pool.entries[i];
        if (!row.secondary || row.item == primary)
            continue;
        if (ticket < row.weight)
            return Plan{primary,row.item};
        ticket -= row.weight;
    }
    return std::nullopt;
}
}
