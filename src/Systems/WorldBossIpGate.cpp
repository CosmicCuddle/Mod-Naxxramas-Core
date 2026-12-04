#include "WorldBossIpGate.h"

// Do not include PlayerbotAI.h in this translation unit: IP and Playerbots
// both currently define an unscoped global GENERAL enumerator.
#if __has_include("IndividualProgression.h")
#include "Player.h"
#include "IndividualProgression.h"
#endif

namespace NaxxramasWorldBossConsumables
{
    bool WorldBossIpAvailable()
    {
#if defined(COSMIC_IP_PAID_EXPANSION_API_VERSION)
        return true;
#else
        return false;
#endif
    }

    bool WorldBossProgressionAllowed(Player* player)
    {
#if defined(COSMIC_IP_PAID_EXPANSION_API_VERSION)
        return player && player->IsInWorld() && sIndividualProgression->enabled &&
            sIndividualProgression->GetEffectiveProgression(player) < PROGRESSION_PRE_TBC;
#else
        (void)player;
        return false;
#endif
    }
}
