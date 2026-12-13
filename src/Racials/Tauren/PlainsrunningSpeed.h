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

// 3.3.5a ShapeshiftForm values; checked against native enum in the adapter.
// A purchased greater rank retains only Basic in Cat, Bear, Dire Bear and Ghost Wolf.
constexpr bool IsBasicOnlyForm(uint32_t form)
{
    return form == 1 || form == 5 || form == 8 || form == 16;
}

constexpr Rank SelectFormRank(Rank learned, uint32_t form)
{
    switch (form)
    {
        case 0: case 3: case 17: case 18: case 19:
            return learned;
        case 1: case 5: case 8: case 16:
            return learned == Rank::None ? Rank::None : Rank::Basic;
        default:
            return Rank::None;
    }
}

constexpr bool IsSwiftTravel(Rank rank, uint32_t form)
{
    return rank == Rank::Greater && form == 3;
}

// Display only: retain fractional speed internally. Clamp before conversion.
constexpr uint32_t DisplayStacks(Rank rank, uint32_t halfPoints, bool swiftTravel = false)
{
    uint32_t const capped = std::min(halfPoints, GetRules(rank, swiftTravel && rank == Rank::Greater).cap);
    uint32_t const perStack = rank == Rank::Basic ? 6u : 8u;
    return capped && capped < perStack ? 1u : capped / perStack;
}

// Apply BEFORE native normalization, slows and minimum-speed rules.
// nativeRate includes the native positive aura composition. Select the
// stronger bonus rather than add or multiply. A disallowed travel state
// must contribute no momentum, even if a previously stored bonus exists.
constexpr float ComposeRunRate(float nativeRate, Rank rank, bool eligible, uint32_t halfPoints, bool swiftTravel = false, uint32_t form = 0)
{
    if (!eligible || rank == Rank::None || halfPoints == 0)
        return nativeRate;
    swiftTravel = swiftTravel && rank == Rank::Greater;
    uint32_t capped = std::min(halfPoints, GetRules(rank, swiftTravel).cap);
    // Travel momentum measures only the extra 0–20 percentage points above the native form's 40%.
    // Never add to other native modifiers; preserve stronger native bonuses.
    if (rank == Rank::Basic && (form == 1 || form == 16))
    {
        float const ceiling = form == 16 ? 1.4f : 1.3f;
        return std::max(nativeRate, std::min(nativeRate, ceiling) + static_cast<float>(capped) / 200.0f);
    }
    float const candidate = (swiftTravel ? 1.4f : 1.0f) + static_cast<float>(capped) / 200.0f;
    return std::max(nativeRate, candidate);
}
}
#endif
