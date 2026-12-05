#pragma once

#include <cstddef>

namespace NaxxramasWorldBossConsumables
{
    // An outdoor command must never remove an old instance's tracked auras.
    // Until legacy tracking ends normally, defer rather than guess ownership
    // or discard pending instance-only timers. An outdoor tracker may be
    // replaced: its cleanup only forgets tracking and never removes auras.
    constexpr bool CanReplaceTrackerForOutdoor(bool hasPrevious, bool previousOutdoor,
        std::size_t auras, std::size_t timed, std::size_t oneShots)
    {
        return !hasPrevious || previousOutdoor || (!auras && !timed && !oneShots);
    }
}
