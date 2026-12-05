#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <string_view>
#include "../../../src/Systems/RaidAmmoLoginBinding.h"
struct ObjectGuid { unsigned n=0; static const ObjectGuid Empty; bool IsEmpty()const{return n==0;} friend bool operator==(ObjectGuid a,ObjectGuid b){return a.n==b.n;} friend bool operator!=(ObjectGuid a,ObjectGuid b){return !(a==b);} }; const ObjectGuid ObjectGuid::Empty{};
struct PlayerbotIdentityGeneration
{
    std::uint64_t owner = 10, bot = 20, ownerScope = 30, botScope = 40;
    static PlayerbotIdentityGeneration& Instance(){static PlayerbotIdentityGeneration epochs; return epochs;}
    std::uint64_t CurrentLogin(ObjectGuid guid) const {return guid.n==1?owner:guid.n==2?bot:0;}
    std::uint64_t CurrentAmmoScope(ObjectGuid guid) const {return guid.n==1?ownerScope:guid.n==2?botScope:0;}
};
struct Player;
struct Session { bool logout=false; Player* p=nullptr; bool IsLoggingOut()const{return logout;} Player* GetPlayer()const{return p;} };
struct Map { unsigned id=9; unsigned GetInstanceId()const{return id;} };
struct Group { ObjectGuid guid{3}; ObjectGuid GetGUID()const{return guid;} };
constexpr int CLASS_HUNTER=3, ITEM_CLASS_WEAPON=2, RANGED_ATTACK=2, PLAYER_AMMO_ID=0;
struct ItemTemplate { int Class=2; uint32_t SubClass=2; };
struct Item { ItemTemplate proto; bool broken=false; ObjectGuid guid{4}; bool IsBroken()const{return broken;} ObjectGuid GetGUID()const{return guid;} ItemTemplate const* GetTemplate()const{return &proto;} };
struct Player { bool real=false,world=true,alive=true,teleport=false,removing=false,ip=true,validAmmo=true,accept=true; Session* session=nullptr; Map* map=nullptr; Group* group=nullptr; Item* item=nullptr; ObjectGuid guid{5}; unsigned selected=0,stock=0,backup=2200,calls=0,level=60,mapId=409,cls=3; bool IsInWorld()const{return world;} bool IsAlive()const{return alive;} bool IsBeingTeleported()const{return teleport;} bool IsDuringRemoveFromWorld()const{return removing;} Session* GetSession()const{return session;} Map* GetMap()const{return map;} Group* GetGroup()const{return group;} ObjectGuid GetGUID()const{return guid;} Item* GetWeaponForAttack(int,bool usable)const{if(!usable)std::abort();return item;} unsigned getClass()const{return cls;} unsigned GetLevel()const{return level;} unsigned GetMapId()const{return mapId;} unsigned GetUInt32Value(int)const{return selected;} unsigned GetItemCount(unsigned id,bool bank)const{if(bank)std::abort();return id==11285||id==11284?backup:stock;} void SetAmmo(unsigned id){++calls;if(accept)selected=id;} };
bool IsRealPlayer(Player* p){return p && p->real;}
struct PlayerbotAI { bool alt=true; Player* master=nullptr; bool IsAltBot()const{return alt;} Player* GetMaster()const{return master;} };
struct PlayerbotMgr { Player* master=nullptr; Player* bot=nullptr; Player* GetMaster()const{return master;} Player* GetPlayerBot(ObjectGuid g)const{return bot && bot->guid==g ? bot:nullptr;} };
struct PlayerbotsMgr { PlayerbotAI* ai=nullptr; PlayerbotMgr* mgr=nullptr; static PlayerbotsMgr& instance(){static PlayerbotsMgr s;return s;} PlayerbotAI* GetPlayerbotAI(Player*){return ai;} PlayerbotMgr* GetPlayerbotMgr(Player*){return mgr;} };
struct Config {bool enabled=true,select=true,fill=true,alias=false;template<typename T>T GetOption(std::string_view s,T fallback){if(fallback)std::abort();if(s=="NaxxramasCore.BotConsumables.HunterAmmo.Enabled")return enabled;if(s=="NaxxramasCore.BotConsumables.HunterAmmo.Raid.AutoSelectBackup.Enabled")return select;if(s=="NaxxramasCore.BotConsumables.HunterAmmo.Raid.FillQuiver.Enabled")return fill;if(s=="NaxxramasCore.BotConsumables.HunterAmmo.MoltenCore.FillQuiver.Enabled")return alias;std::abort();}} cfg,*sConfigMgr=&cfg;
namespace NaxxramasWorldBossConsumables{bool WorldBossProgressionAllowed(Player* p){return p->ip;}}
namespace NaxxramasHunterAmmo{
struct RaidAmmo {uint32_t premiumItem,standardItem;};
RaidAmmo VanillaRaidAmmo(uint32_t sub){return sub==2||sub==18?RaidAmmo{12654,11285}:sub==3?RaidAmmo{13377,11284}:RaidAmmo{};}
bool IsVanillaRaidAmmoProfile(std::string_view p,uint32_t map){return p=="mc"&&map==409;}
bool RaidAmmoUsable(Player* p,uint32_t id,RaidAmmo policy,bool premium,uint32_t level){if(premium||level!=60||id!=policy.standardItem)std::abort();return p->validAmmo;}
#include "adapter.inc"
}
int main(){using namespace NaxxramasHunterAmmo;unsigned checks=0,permits=0;auto check=[&](bool x){++checks;if(!x)std::abort();};
for(bool grouped:{false,true})for(unsigned fault=0;fault<59;++fault)for(unsigned sub:{2u,3u,18u})for(unsigned chosen:{0u,12654u,13377u,11285u,11284u,18042u})for(unsigned stock:{0u,1u})for(unsigned backup:{0u,2200u}){
 Player owner,bot,other;owner.real=true;owner.guid={1};bot.guid={2};other.guid={6};Session os{false,&owner},bs{false,&bot};Map map,otherMap;Group group,otherGroup;Item weapon;weapon.proto.SubClass=sub;owner.session=&os;bot.session=&bs;owner.map=bot.map=&map;owner.group=bot.group=grouped?&group:nullptr;bot.item=&weapon;bot.selected=chosen;bot.stock=stock;bot.backup=backup;PlayerbotAI ai{true,&owner};PlayerbotMgr mgr{&owner,&bot};PlayerbotsMgr::instance()={&ai,&mgr};Player* o=&owner;Player* b=&bot;ObjectGuid w=weapon.guid,g=grouped?group.guid:ObjectGuid::Empty;unsigned inst=9;bool scope=true;auto pol=VanillaRaidAmmo(sub);unsigned id=pol.standardItem;cfg={};PlayerbotIdentityGeneration::Instance()={};RaidAmmoLoginBinding binding{10,20,30,40};
 switch(fault){case 0:break;case 1:o=nullptr;break;case 2:b=nullptr;break;case 3:b=o;break;case 4:owner.real=false;break;case 5:owner.world=false;break;case 6:owner.alive=false;break;case 7:owner.teleport=true;break;case 8:owner.removing=true;break;case 9:owner.session=nullptr;break;case 10:os.logout=true;break;case 11:os.p=&other;break;case 12:bot.world=false;break;case 13:bot.alive=false;break;case 14:bot.teleport=true;break;case 15:bot.removing=true;break;case 16:bot.session=nullptr;break;case 17:bs.logout=true;break;case 18:bs.p=&other;break;case 19:owner.map=nullptr;break;case 20:bot.map=&otherMap;break;case 21:inst=8;break;case 22:w={};break;case 23:bot.group=&otherGroup;break;case 24:g={99};break;case 25:PlayerbotsMgr::instance().ai=nullptr;break;case 26:ai.alt=false;break;case 27:ai.master=&other;break;case 28:PlayerbotsMgr::instance().mgr=nullptr;break;case 29:mgr.master=&other;break;case 30:mgr.bot=nullptr;break;case 31:mgr.bot=&other;break;case 32:bot.item=nullptr;break;case 33:weapon.broken=true;break;case 34:weapon.guid={99};break;case 35:bot.map=nullptr;break;case 36:os.p=nullptr;break;case 37:bs.p=nullptr;break;case 38:scope=false;break;case 39:cfg.enabled=false;break;case 40:cfg.select=false;break;case 41:cfg.fill=false;break;case 42:bot.ip=false;break;case 43:bot.validAmmo=false;break;case 44:bot.level=59;break;case 45:bot.cls=1;break;case 46:id=999;break;case 47:binding.owner=0;break;case 48:binding.bot=0;break;case 49:PlayerbotIdentityGeneration::Instance().owner=0;break;case 50:PlayerbotIdentityGeneration::Instance().bot=0;break;case 51:PlayerbotIdentityGeneration::Instance().owner=11;break;case 52:PlayerbotIdentityGeneration::Instance().bot=21;break;case 53:binding.ownerScope=0;break;case 54:binding.botScope=0;break;case 55:PlayerbotIdentityGeneration::Instance().ownerScope=0;break;case 56:PlayerbotIdentityGeneration::Instance().botScope=0;break;case 57:PlayerbotIdentityGeneration::Instance().ownerScope=31;break;case 58:PlayerbotIdentityGeneration::Instance().botScope=41;break;}
 bool expected=fault==0&&backup&&(!chosen||(chosen==pol.premiumItem&&!stock));bool got=TrySelectRaidBackupAmmo(o,b,"mc",id,w,g,inst,binding,scope);check(got==expected);check(bot.calls==unsigned(expected));check(bot.selected==(expected?pol.standardItem:chosen));if(got){++permits;check(!TrySelectRaidBackupAmmo(o,b,"mc",id,w,g,inst,binding,scope));check(bot.calls==1);}
}
std::cout<<checks<<" checks; "<<permits<<" successful selection cases\n";}
