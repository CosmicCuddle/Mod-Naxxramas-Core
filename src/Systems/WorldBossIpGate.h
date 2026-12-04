#pragma once

class Player;

namespace NaxxramasWorldBossConsumables
{
    // Keep this interface independent of both IP and Playerbots headers.
    bool WorldBossIpAvailable();
    bool WorldBossProgressionAllowed(Player* player);
}
