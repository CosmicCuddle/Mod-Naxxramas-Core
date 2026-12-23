#pragma once

#include "RfcBossLootPolicy.h"
#include "CreatureDeathLootPlan.h"

namespace Naxxramas::Rfc
{
// Both decisions are captured at startup. An incomplete migration must never
// enable the replacement pool. Default construction authorizes nothing.
struct Activation
{
    bool requested = false;
    bool assetsValidated = false;
};

struct BossSource
{
    std::uint32_t map;
    std::uint32_t creature;
    std::uint32_t lootId;
    std::uint16_t lootMode;
};

constexpr unsigned ExpectedQuality(Entry const& entry)
{
    // Five legacy items stay green. Cuffs14148 and Shroud102009 are blue.
    return entry.secondary || entry.item == 14145 || entry.item == 14147 ||
        entry.item == 14149 || entry.item == 14150 || entry.item == 14151 ? 2u : 3u;
}

inline std::vector<Acore::LootPolicy::ExpectedPlainRow> LegacyGroup(std::uint32_t boss)
{
    if (boss == 11518)
        return {{14147,40},{14150,40},{14151,20}};
    if (boss == 11520)
        return {{14145,20},{14148,40},{14149,40}};
    return {};
}

// The native caller separately establishes reward-authorized static death.
// Check every candidate item and the exact replacement group before any RNG.
// Asset validation is a separate startup gate, not inferred from template presence.
template <typename CheckItem, typename CheckGroup, typename Draw>
std::optional<Acore::LootPolicy::CreatureDeathLootPlan> BuildBossOffer(
    Activation activation, BossSource source, CheckItem&& checkItem,
    CheckGroup&& checkGroup, Draw&& draw)
{
    if (!activation.requested || !activation.assetsValidated || source.map != 389 ||
        source.lootId != source.creature || source.lootMode != 1)
        return std::nullopt;
    Pool const pool = BossPool(source.creature);
    if (!pool.size)
        return std::nullopt;
    for (std::size_t i = 0; i < pool.size; ++i)
        if (!checkItem(pool.entries[i].item, ExpectedQuality(pool.entries[i])))
            return std::nullopt;
    auto expected = LegacyGroup(source.creature);
    std::uint8_t const group = expected.empty() ? 0 : 1;
    if (group && !checkGroup(group, expected))
        return std::nullopt;
    auto selected = SelectBossLoot(source.creature, draw);
    if (!selected)
        return std::nullopt;
    return Acore::LootPolicy::CreatureDeathLootPlan{selected->primary, selected->secondary, group, expected};
}
}
