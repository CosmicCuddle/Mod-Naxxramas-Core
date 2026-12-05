#include "WorldBossTrackerTransition.h"
#include <array>
#include <cstdlib>
#include <iostream>
#include <limits>

int main()
{
    using NaxxramasWorldBossConsumables::CanReplaceTrackerForOutdoor;
    unsigned cases = 0;
    constexpr std::array<std::size_t, 4> counts{{0, 1, 40, std::numeric_limits<std::size_t>::max()}};
    for (bool hasPrevious : {false, true})
    for (bool previousOutdoor : {false, true})
    for (auto auras : counts)
    for (auto timed : counts)
    for (auto oneShots : counts)
    {
        bool const blocked = hasPrevious && !previousOutdoor && (auras != 0 || timed != 0 || oneShots != 0);
        if (CanReplaceTrackerForOutdoor(hasPrevious, previousOutdoor, auras, timed, oneShots) == blocked)
            std::abort();
        ++cases;
    }
    std::cout << cases << " transition cases passed\n";
}
