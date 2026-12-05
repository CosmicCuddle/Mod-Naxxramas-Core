// Compile with the exact UpdatePreparedHunterAmmo body extracted into update.inc.
// This fixture tests the caller's admission and pruning, not native map scheduling.
#include "../../../src/Systems/RaidAmmoLoginBinding.h"
#include <algorithm>
#include <cstdlib>
#include <iostream>
#include <string>
#include <string_view>
#include <vector>
using uint32 = std::uint32_t;
using Guid = uint32;
constexpr uint32 CLASS_HUNTER = 3;
struct Player;
struct Creature { bool alive = true; };
struct MapMember { Player* player; Player* GetSource() const { return player; } };
struct Map {
    std::vector<MapMember> players;
    Creature* boss = nullptr;
    auto const& GetPlayers() const { return players; }
    Creature* GetCreature(Guid) const { return boss; }
};
struct Group { Guid guid=3, leader=1; Guid GetGUID() const { return guid; } Guid GetLeaderGUID() const { return leader; } };
struct Player {
    Guid guid=0;
    bool world=true, alive=true, progression=true, location=true, scope=true;
    Map* map=nullptr;
    Group* group=nullptr;
    uint32 level=60, cls=CLASS_HUNTER, mapId=409;
    bool IsInWorld() const { return world; }
    bool IsAlive() const { return alive; }
    Map* GetMap() const { return map; }
    Group* GetGroup() const { return group; }
    Guid GetGUID() const { return guid; }
    uint32 GetLevel() const { return level; }
    uint32 getClass() const { return cls; }
    uint32 GetMapId() const { return mapId; }
};
struct PlayerbotMgr {};
struct PlayerbotsMgr {
    PlayerbotMgr manager;
    bool available=true;
    static PlayerbotsMgr& instance(){ static PlayerbotsMgr mgr; return mgr; }
    PlayerbotMgr* GetPlayerbotMgr(Player*) { return available ? &manager : nullptr; }
};
struct PlayerbotIdentityGeneration {
    std::uint64_t loginOwner=10, loginBot=20, scopeOwner=30, scopeBot=40;
    static PlayerbotIdentityGeneration& Instance(){ static PlayerbotIdentityGeneration e; return e; }
    std::uint64_t CurrentLogin(Guid guid) const { return guid==1?loginOwner:guid==2?loginBot:0; }
    std::uint64_t CurrentAmmoScope(Guid guid) const { return guid==1?scopeOwner:guid==2?scopeBot:0; }
};
struct Config {
    bool enabled=true, automatic=true, fill=true, alias=false, outdoor=true;
    template<class T> T GetOption(std::string_view key, T fallback) const {
        if (fallback) std::abort();
        if (key=="NaxxramasCore.BotConsumables.HunterAmmo.Enabled") return enabled;
        if (key=="NaxxramasCore.BotConsumables.HunterAmmo.Raid.AutoSelectBackup.Enabled") return automatic;
        if (key=="NaxxramasCore.BotConsumables.HunterAmmo.Raid.FillQuiver.Enabled") return fill;
        if (key=="NaxxramasCore.BotConsumables.HunterAmmo.MoltenCore.FillQuiver.Enabled") return alias;
        std::abort();
    }
} cfg, *sConfigMgr=&cfg;
bool WorldBossProgressionAllowed(Player* p){ return p && p->progression; }
bool WorldBossPreparationEnabled(){ return cfg.outdoor; }
bool IsProfileLocationValid(Player* p,uint32,int){ return p && p->location; }
namespace NaxxramasWorldBossConsumables {
    struct Profile {};
    Profile const* Find(std::string_view name){ static Profile profile; return name=="kazzak"?&profile:nullptr; }
    bool CanPrepareMember(Profile const&,Player* owner,Player* bot,Creature* boss,bool a,bool b){
        return owner->scope && bot->scope && boss && boss->alive && a && b;
    }
}
unsigned selections=0;
namespace NaxxramasHunterAmmo {
    bool RaidAmmoOwnerMatches(Player* owner,Player* bot,Guid weapon,Guid group,uint32 instance){
        return owner->scope && bot->scope && bot->alive && owner->group && bot->group==owner->group &&
            owner->group->guid==group && weapon==4 && instance==9;
    }
    bool IsVanillaRaidAmmoProfile(std::string_view profile,uint32 map){return (profile=="mc"&&map==409)||(profile=="kazzak"&&map==0);}
    bool TrySelectRaidBackupAmmo(Player*,Player*,std::string_view,uint32 id,Guid weapon,Guid,uint32,
        RaidAmmoLoginBinding binding,bool valid){
        if (id!=11285||weapon!=4||!binding.Matches(10,20)||!binding.MatchesScope(30,40)||!valid) std::abort();
        ++selections; return true;
    }
}
struct PreparedHunterAmmo {
    Guid BotGuid=2, WeaponGuid=4;
    uint32 StandardId=11285;
    NaxxramasHunterAmmo::RaidAmmoLoginBinding Login{10,20,30,40};
    bool MaintenanceReservation=true;
};
struct RaidConsumableTracker {
    std::vector<PreparedHunterAmmo> AmmoRecords;
    std::string Profile="mc";
    Guid AmmoOwnerGuid=1, AmmoGroupGuid=3, WorldBossGuid=0, WorldBossGroupGuid=3;
    uint32 AmmoInstanceId=9, AmmoUpdateTimer=0, RequiredMapId=409;
    int RequiredArea=0;
    bool IsWorldBoss() const { return WorldBossGuid!=0; }
};
#include "update.inc"

int main(){
    unsigned checks=0;
    auto check=[&](bool value){if(!value)std::abort();++checks;};
    for(bool outdoor:{false,true})
    for(unsigned fault=0;fault<29;++fault){
        Player owner,bot; owner.guid=1;bot.guid=2;
        Map map,other; Creature boss; Group group;
        owner.map=bot.map=&map;owner.group=bot.group=&group;map.players={{&owner},{&bot}};map.boss=&boss;
        RaidConsumableTracker tracker;tracker.AmmoRecords.emplace_back();
        if(outdoor){tracker.Profile="kazzak";tracker.WorldBossGuid=8;owner.mapId=bot.mapId=0;}
        cfg={};PlayerbotsMgr::instance().available=true;PlayerbotIdentityGeneration::Instance()={};selections=0;
        Player* p=&owner;
        switch(fault){
            case 0:break;
            case 1:p=nullptr;break;
            case 2:owner.world=false;break;
            case 3:owner.alive=false;break;
            case 4:owner.map=nullptr;break;
            case 5:cfg.enabled=false;break;
            case 6:cfg.automatic=false;break;
            case 7:cfg.fill=false;break;
            case 8:owner.progression=false;break;
            case 9:tracker.AmmoRecords[0].MaintenanceReservation=false;break;
            case 10:PlayerbotsMgr::instance().available=false;break;
            case 11:PlayerbotIdentityGeneration::Instance().loginOwner=11;break;
            case 12:PlayerbotIdentityGeneration::Instance().loginBot=21;break;
            case 13:PlayerbotIdentityGeneration::Instance().scopeOwner=31;break;
            case 14:PlayerbotIdentityGeneration::Instance().scopeBot=41;break;
            case 15:map.players.pop_back();break;
            case 16:bot.world=false;break;
            case 17:bot.map=&other;break;
            case 18:bot.scope=false;break;
            case 19:bot.progression=false;break;
            case 20:bot.level=59;break;
            case 21:bot.cls=1;break;
            case 22:bot.mapId=999;break;
            case 23:if(outdoor)cfg.outdoor=false;else owner.location=false;break;
            case 24:if(outdoor)map.boss=nullptr;else bot.location=false;break;
            case 25:if(outdoor)group.leader=99;else bot.group=nullptr;break;
            case 26:if(outdoor)tracker.WorldBossGroupGuid=99;else tracker.AmmoGroupGuid=99;break;
            case 27:if(outdoor)boss.alive=false;else tracker.AmmoRecords[0].WeaponGuid=99;break;
            case 28:if(outdoor)tracker.Profile="unknown";else tracker.AmmoInstanceId=99;break;
        }
        UpdatePreparedHunterAmmo(p,tracker,499);
        check(selections==0);
        UpdatePreparedHunterAmmo(p,tracker,1);
        check(selections==unsigned(fault==0));
        check(tracker.AmmoRecords.size()==unsigned(fault==0));
        UpdatePreparedHunterAmmo(p,tracker,500);
        check(selections==2*unsigned(fault==0));
    }
    std::cout<<checks<<" caller checks passed\n";
}
