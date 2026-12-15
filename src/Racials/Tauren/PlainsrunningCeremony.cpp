// The Rite of the Eternal Plains — CosmicCuddle.
// Native development candidate; requires staged Q3, Elder and gossip records.
#include "PlainsrunningCeremony.h"
#include "AllCreatureScript.h"
#include "Creature.h"
#include "GossipDef.h"
#include "Map.h"
#include "Player.h"
#include "PlayerScript.h"
#include "ScriptedGossip.h"
#include <array>
#include <string>
#include <string_view>

namespace
{
constexpr uint32 Elder = 91000;
constexpr uint32 ElderMenu = 31000;
constexpr uint32 CeremonyOption = 1;
constexpr float CeremonyRadius = 15.0f; // provisional; test at the selected sacred fire
constexpr char StateKey[] = "NaxxramasCore.Plainsrunning.Ceremony";

struct CeremonyState : DataMap::Base
{
    ObjectGuid elder;
    Plainsrunning::Ceremony timeline;
};

constexpr std::array<std::string_view, 9> Lines{{
    "Elder Stonehoof kneels and arranges the offerings. Come, $N. Sit beside me. There is no need to speak. The spirits listen to more than our words.",
    "Elder Stonehoof places Purple Lotus and Spiritroot on the embers. Earth Mother, giver of life, guide our thoughts beyond the concerns of this world.",
    "Elder Stonehoof places Seer's Bark. May this sacred smoke carry our prayers to those who wandered these lands before us.",
    "Elder Stonehoof raises feathers to the sky and bows. Ancestors of the Shu'halo, we remember your journeys, your hardships and your wisdom.",
    "The fragrance quiets your mind; memories begin to stir.",
    "You glimpse herds crossing endless plains and tribes wandering with the seasons, guided by the Earth Mother.",
    "The centaur descend upon the wandering tribes, forcing them to abandon their camps.",
    "Our ancestors carried no walls upon their backs, $N. Their strength came from the land, their kin and their faith in the Earth Mother.",
    "Elder Stonehoof opens his eyes and rises. Remember what you have witnessed this day. There is much yet to learn from the paths they travelled."
}};

bool Eligible(Player* player, Creature const* elder)
{
    return player->IsInWorld() && player->IsAlive() && !player->IsBeingTeleported() &&
        player->getRace(true) == RACE_TAUREN && player->GetLevel() >= 39 &&
        elder && elder->GetEntry() == Elder && elder->IsInWorld() && elder->IsAlive() &&
        player->IsWithinDistInMap(elder, CeremonyRadius, true, false, false) &&
        player->GetQuestStatus(Plainsrunning::CeremonyQuest) == QUEST_STATUS_INCOMPLETE &&
        !player->GetQuestRewardStatus(Plainsrunning::CeremonyQuest) &&
        player->GetReqKillOrCastCurrentCount(Plainsrunning::CeremonyQuest, Plainsrunning::CeremonyCredit) == 0;
}

void Emit(Player* player, Creature* elder, std::size_t stage)
{
    std::string line(Lines.at(stage));
    for (auto pos = line.find("$N"); pos != std::string::npos; pos = line.find("$N", pos + player->GetName().size()))
        line.replace(pos, 2, player->GetName());
    // Unit::Whisper sends directly to the specified player, no shared NPC animation.
    elder->Whisper(line, LANG_UNIVERSAL, player);
}

void Clear(Player* player)
{
    player->CustomData.Erase(StateKey);
}

class RiteCeremonyGossip final : public AllCreatureScript
{
public:
    RiteCeremonyGossip() : AllCreatureScript("NaxxramasRiteCeremonyGossip") {}

    bool CanCreatureGossipSelect(Player* player, Creature* elder, uint32 sender, uint32 action) override
    {
        if (elder->GetEntry() != Elder || sender != 0 || action != GOSSIP_OPTION_GOSSIP)
            return false;
        auto const& menu = player->PlayerTalkClass->GetGossipMenu();
        if (menu.GetMenuId() != ElderMenu || menu.GetSenderGUID() != elder->GetGUID() ||
            !menu.GetItem(CeremonyOption))
            return false;
        // This menu has a single ordinary gossip choice, reserved for Q3.
        if (!Eligible(player, elder))
        {
            CloseGossipMenuFor(player);
            return true;
        }
        auto* state = player->CustomData.GetDefault<CeremonyState>(StateKey);
        if (!state->timeline.Active())
        {
            state->elder = elder->GetGUID();
            state->timeline.Start(true, [&](std::size_t stage) { Emit(player, elder, stage); });
        }
        CloseGossipMenuFor(player);
        return true;
    }
};

class RiteCeremonyPlayer final : public PlayerScript
{
public:
    RiteCeremonyPlayer() : PlayerScript("NaxxramasRiteCeremonyPlayer", {
        PLAYERHOOK_ON_UPDATE, PLAYERHOOK_ON_BEFORE_LOGOUT, PLAYERHOOK_ON_LOGOUT,
        PLAYERHOOK_ON_MAP_CHANGED, PLAYERHOOK_ON_BEFORE_TELEPORT, PLAYERHOOK_ON_QUEST_ABANDON }) {}

    void OnPlayerUpdate(Player* player, uint32 diff) override
    {
        auto* state = player->CustomData.Get<CeremonyState>(StateKey);
        if (!state)
            return;
        auto* map = player->FindMap();
        Creature* elder = map ? map->GetCreature(state->elder) : nullptr;
        bool const eligible = Eligible(player, elder);
        bool const finished = state->timeline.Advance(diff, eligible,
            [&](std::size_t stage) { Emit(player, elder, stage); });
        bool const active = state->timeline.Active();
        if (!active)
            Clear(player);
        if (finished && Eligible(player, elder))
            player->KilledMonsterCredit(Plainsrunning::CeremonyCredit);
    }

    void OnPlayerBeforeLogout(Player* player) override { Clear(player); }
    void OnPlayerLogout(Player* player) override { Clear(player); }
    void OnPlayerMapChanged(Player* player) override { Clear(player); }
    bool OnPlayerBeforeTeleport(Player* player, uint32, float, float, float, float, uint32, Unit*) override
    {
        Clear(player);
        return true;
    }
    void OnPlayerQuestAbandon(Player* player, uint32 quest) override
    {
        if (quest == Plainsrunning::CeremonyQuest)
            Clear(player);
    }
};
}

void AddTaurenPlainsrunningCeremonyScripts()
{
    new RiteCeremonyGossip();
    new RiteCeremonyPlayer();
}
