#ifndef NAXXRAMAS_PLAINSRUNNING_SPEED_H
#define NAXXRAMAS_PLAINSRUNNING_SPEED_H
#include "PlainsrunningMomentum.h"

// Candidate native Core integration helpers. Credit: CosmicCuddle.
namespace Plainsrunning
{
// Resolve rank independently of lower-rank spellbook activity. Only the
// purchased rank can replace the free rank. Caller supplies eligibility.
constexpr Rank SelectRank(bool enabled, bool tauren, bool basic, bool greater)
{
    return !enabled || !tauren ? Rank::None :
        greater ? Rank::Greater : basic ? Rank::Basic : Rank::None;
}

// Apply BEFORE native normalization, slows and minimum-speed rules.
// nativeRate includes the native positive aura composition. Select the
// stronger bonus rather than add or multiply. A disallowed travel state
// must contribute no momentum, even if a previously stored bonus exists.
constexpr float ComposeRunRate(float nativeRate, Rank rank, bool eligible, uint32_t halfPoints)
{
    if (!eligible || rank == Rank::None || halfPoints == 0)
        return nativeRate;
    uint32_t capped = std::min(halfPoints, GetRules(rank).cap);
    float const candidate = 1.0f + static_cast<float>(capped) / 200.0f;
    return std::max(nativeRate, candidate);
}
}
#endif
