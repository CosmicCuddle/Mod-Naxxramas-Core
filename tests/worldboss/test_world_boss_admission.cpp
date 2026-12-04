#include "../../src/Systems/WorldBossConsumableAdmission.h"
#include <cassert>
#include <iostream>
using namespace NaxxramasWorldBossConsumables;
struct Map { bool dungeon = false; bool IsDungeon() const { return dungeon; } };
struct Group { bool raid = true; bool isRaidGroup() const { return raid; } };
struct Actor
{
    Map* map;
    unsigned mapId, zone, level, entry, phase = 1;
    bool world = true, alive = true, visible = true, near = true;
    bool IsInWorld() const { return world; }
    bool IsAlive() const { return alive; }
    Map* GetMap() const { return map; }
    unsigned GetMapId() const { return mapId; }
    unsigned GetZoneId() const { return zone; }
    unsigned GetLevel() const { return level; }
    unsigned GetEntry() const { return entry; }
    bool InSamePhase(Actor const* other) const { return phase == other->phase; }
    bool CanSeeOrDetect(Actor const*) const { return visible; }
    bool IsWithinDistInMap(Actor const*, float radius) const { assert(radius == 100.0f); return near; }
};
struct Player : Actor { Group* group; Group* GetGroup() const { return group; } };
int main()
{
    unsigned cases = 0, admitted = 0;
    for (auto const& profile : Profiles)
        for (unsigned flags = 0; flags < (1u << 19); ++flags)
        {
            auto on = [&](unsigned bit) { return bool(flags & (1u << bit)); };
            Map map, otherMap;
            Group raid, otherGroup;
            Actor base{&map, profile.Preparation.MapId, profile.ZoneId, 60, profile.CreatureEntry};
            Player leader{base, &raid}, member{base, &raid};
            Actor boss = base;
            leader.world = on(0); member.world = on(1); boss.world = on(2);
            leader.alive = on(3); member.alive = on(4); boss.alive = on(5);
            raid.raid = on(6); member.group = on(7) ? &raid : &otherGroup;
            member.map = on(8) ? &map : &otherMap; boss.map = on(9) ? &map : &otherMap;
            leader.visible = on(10); member.visible = on(11);
            leader.near = on(12); member.near = on(13);
            member.phase = on(14) ? 1 : 2;
            boss.entry = on(15) ? profile.CreatureEntry : 999u;
            map.dungeon = !on(16);
            bool actual = CanPrepareMember(profile, &leader, &member, &boss, on(17), on(18));
            bool expected = flags == (1u << 19) - 1;
            assert(actual == expected); ++cases; admitted += actual;
        }
    assert(admitted == 2);
    // Single-boundary cases outside the Boolean matrix.
    for (auto const& profile : Profiles)
    {
        Map map; Group raid;
        Actor base{&map, profile.Preparation.MapId, profile.ZoneId, 60, profile.CreatureEntry};
        Player leader{base, &raid}, member{base, &raid}; Actor boss = base;
        auto check = [&](bool expected) { assert(CanPrepareMember(profile, &leader, &member, &boss, true, true) == expected); ++cases; };
        check(true); member.level = 49; check(false); member.level = 50; check(false); member.level = 59; check(false); member.level = 60; check(true);
        leader.level = 61; check(false); leader.level = 60; member.zone = 999; check(false);
        member.zone = profile.ZoneId; boss.zone = 999; check(false); boss.zone = profile.ZoneId;
        member.mapId = 249; check(false); member.mapId = profile.Preparation.MapId;
        leader.group = nullptr; check(false); leader.group = &raid; boss.phase = 2; check(false);
        assert(!CanPrepareMember(profile, static_cast<Player*>(nullptr), &member, &boss, true, true)); ++cases;
        assert(!CanPrepareMember(profile, &leader, static_cast<Player*>(nullptr), &boss, true, true)); ++cases;
        assert(!CanPrepareMember(profile, &leader, &member, static_cast<Actor*>(nullptr), true, true)); ++cases;
    }
    std::cout << cases << " admission cases passed; " << admitted << " matrix admits\n";
}
