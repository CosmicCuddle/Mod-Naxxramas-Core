#ifndef NAXXRAMAS_PLAINSRUNNING_TRAINER_POLICY_H
#define NAXXRAMAS_PLAINSRUNNING_TRAINER_POLICY_H
#include <cstdint>

// Native Naxxramas development candidate. Credit: CosmicCuddle.
namespace Plainsrunning
{
constexpr uint32_t BasicSpell = 90067;
constexpr uint32_t GreaterSpell = 90068;
constexpr uint32_t RidingTrainer = 3690;

// Only a previously learned, permanent upgrade can preserve the rank chain.
// This policy is intentionally independent of current race.
constexpr bool PreservePurchasedRankOnReset(uint32_t spell, bool hasPermanentGreater)
{
    return hasPermanentGreater && (spell == BasicSpell || spell == GreaterSpell);
}

constexpr bool CanListTraining(uint32_t spell, uint32_t npc, bool tauren)
{
    return spell != GreaterSpell || (tauren && npc == RidingTrainer);
}

constexpr bool CanBuyTraining(uint32_t spell, uint32_t npc, bool tauren,
    uint32_t level, bool knowsBasic, bool knowsGreater)
{
    return spell != GreaterSpell || (CanListTraining(spell, npc, tauren) &&
        level >= 40 && knowsBasic && !knowsGreater);
}

// Preserve the exact ordinary trainer pricing calculation for other spells.
// The approved Greater Plainsrunning row is 100g; use the row's undiscounted price.
constexpr int32_t TrainingCost(uint32_t spell, uint32_t baseCost, float reputationDiscount)
{
    return spell == GreaterSpell ? static_cast<int32_t>(baseCost) :
        static_cast<int32_t>(baseCost * reputationDiscount);
}
}
#endif
