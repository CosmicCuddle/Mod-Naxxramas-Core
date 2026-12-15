// Naxxramas Core - FAP Package B. Pure era and refresh helpers.
#pragma once
#include "FeralWeaponScalingPolicy.h"

namespace NaxxramasFeralWeaponScaling
{
    // IP's effective stage reader alone does not enforce ProgressionLimit.
    // Missing, invalid, or unavailable state must never be treated as Vanilla.
    inline Era ResolveLimitedEra(std::optional<unsigned> effectiveStage, int limit)
    {
        if (!effectiveStage || *effectiveStage > 18 || limit < 0)
            return Era::Unknown;
        if (limit > 0 && static_cast<unsigned>(limit) < *effectiveStage)
            effectiveStage = static_cast<unsigned>(limit);
        return FromEffectiveStage(effectiveStage);
    }

    // Per-character timer: one comparison at most per update, even on a large
    // elapsed value. First eligible update checks immediately. No accumulation.
    struct RefreshClock
    {
        static constexpr std::uint32_t IntervalMs = 250;
        std::uint32_t remaining = 0;

        bool Due(std::uint32_t elapsed)
        {
            if (elapsed < remaining)
            {
                remaining -= elapsed;
                return false;
            }
            remaining = IntervalMs;
            return true;
        }
    };

    inline bool NeedsRefresh(std::uint32_t publishedAdditionalAP, std::uint32_t currentAdditionalAP)
    {
        return publishedAdditionalAP != currentAdditionalAP;
    }
}
