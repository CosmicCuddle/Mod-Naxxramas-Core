#pragma once

#include "WorldBossConsumableProfiles.h"

namespace NaxxramasWorldBossConsumables
{
    // Proposed encounter radius, not a zone-wide supply entitlement.
    inline constexpr float PreparationRadius = 100.0f;

    // Runtime-shaped adapter. The caller must supply the exact selected/resolved
    // creature and authoritative IP eligibility for both leader and recipient.
    // It does not resolve GUIDs, grant items, apply auras or retain pointers.
    template<class PlayerT, class CreatureT>
    bool CanPrepareMember(WorldBossProfile const& profile, PlayerT* leader,
        PlayerT* member, CreatureT* boss, bool leaderProgression, bool memberProgression)
    {
        if (!leader || !member || !boss || !leaderProgression || !memberProgression ||
            !leader->IsInWorld() || !member->IsInWorld() || !boss->IsInWorld() ||
            !leader->IsAlive() || !member->IsAlive() || !boss->IsAlive())
            return false;

        auto* group = leader->GetGroup();
        auto* map = leader->GetMap();
        if (!group || !group->isRaidGroup() || member->GetGroup() != group ||
            !map || map->IsDungeon() || member->GetMap() != map || boss->GetMap() != map ||
            boss->GetZoneId() != profile.ZoneId || boss->GetEntry() != profile.CreatureEntry)
            return false;

        // Check both viewers, not only the raid leader; same map alone is
        // insufficient for IP phasing and far-away members.
        auto eligible = [&](PlayerT* player, bool progression)
        {
            bool const visible = player->InSamePhase(boss) && player->CanSeeOrDetect(boss);
            return CanPrepare(profile, Scope{player->GetMapId(), player->GetZoneId(),
                player->GetLevel(), boss->GetEntry(), true, true, true, visible, true,
                player->IsWithinDistInMap(boss, PreparationRadius), progression});
        };
        return eligible(leader, leaderProgression) && eligible(member, memberProgression) &&
            leader->InSamePhase(member) && member->InSamePhase(leader);
    }
}
