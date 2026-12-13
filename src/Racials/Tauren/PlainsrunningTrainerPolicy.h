#ifndef NAXXRAMAS_PLAINSRUNNING_TRAINER_POLICY_H
#define NAXXRAMAS_PLAINSRUNNING_TRAINER_POLICY_H
#include <cstdint>

// Native Naxxramas development candidate. Credit: CosmicCuddle.
namespace Plainsrunning
{
// Shared default for movement and trainer settings. Do not enable
// until the native integration and final deployment prerequisites are met.
constexpr bool DefaultEnabled = false;
constexpr uint32_t BasicSpell = 90067;
constexpr uint32_t GreaterSpell = 90068;
constexpr uint32_t RidingTrainer = 3690;

// Only a previously learned, permanent upgrade can preserve the rank chain.
// This policy is intentionally independent of feature enablement and current race.
constexpr bool PreservePurchasedRankOnReset(uint32_t spell, bool hasPermanentGreater)
{
    return hasPermanentGreater && (spell == BasicSpell || spell == GreaterSpell);
}

constexpr bool CanListTraining(uint32_t spell, uint32_t npc, bool tauren, bool enabled)
{
    return spell != GreaterSpell || (enabled && tauren && npc == RidingTrainer);
}

constexpr bool CanBuyTraining(uint32_t spell, uint32_t npc, bool tauren, bool enabled,
    uint32_t level, bool knowsBasic, bool knowsGreater)
{
    return spell != GreaterSpell || (CanListTraining(spell, npc, tauren, enabled) &&
        level >= 40 && knowsBasic && !knowsGreater);
}

// Preserve the exact ordinary trainer pricing calculation for other spells.
// The proposed candidate row is 100g; use the row's undiscounted price.
constexpr int32_t TrainingCost(uint32_t spell, uint32_t baseCost, float reputationDiscount)
{
    return spell == GreaterSpell ? static_cast<int32_t>(baseCost) :
        static_cast<int32_t>(baseCost * reputationDiscount);
}
}
#endif
