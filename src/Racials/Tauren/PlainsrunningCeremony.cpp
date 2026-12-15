// The Rite of the Eternal Plains — CosmicCuddle.
// One ceremony per Elder spawn; no global or cross-map lock.
#include "PlainsrunningCeremony.h"
#include "AllCreatureScript.h"
#include "Creature.h"
#include "GossipDef.h"
#include "Map.h"
#include "ObjectAccessor.h"
#include "Player.h"
#include "PlayerScript.h"
#include "ScriptedGossip.h"
#include <string>

namespace
{
constexpr uint32 Elder = 91000;
constexpr uint32 ElderMenu = 31000;
constexpr uint32 CeremonyOption = 1;
constexpr float CeremonyRadius = 15.0f;
constexpr char StateKey[] = "NaxxramasCore.Plainsrunning.Ceremony";
constexpr char ParticipantKey[] = "NaxxramasCore.Plainsrunning.CeremonyParticipant";

struct CeremonyState : DataMap::Base
{
    ObjectGuid participant;
    Plainsrunning::Ceremony timeline;
    uint8 originalStand = UNIT_STAND_STATE_STAND;
};

struct ParticipantState : DataMap::Base
{
    ObjectGuid elder;
};

bool Eligible(Player* player, Creature const* elder)
{
    return player && player->IsInWorld() && player->IsAlive() && !player->IsBeingTeleported() &&
        player->getRace(true) == RACE_TAUREN && player->GetLevel() >= 39 &&
        elder && elder->GetEntry() == Elder && elder->IsInWorld() && elder->IsAlive() &&
        !elder->IsInCombat() &&
        player->IsWithinDistInMap(elder, CeremonyRadius, true, false, false) &&
        player->GetQuestStatus(Plainsrunning::CeremonyQuest) == QUEST_STATUS_INCOMPLETE &&
        !player->GetQuestRewardStatus(Plainsrunning::CeremonyQuest) &&
        player->GetReqKillOrCastCurrentCount(Plainsrunning::CeremonyQuest, Plainsrunning::CeremonyCredit) == 0;
}

void Emit(Player* player, Creature* elder, std::size_t stage)
{
    switch (stage)
    {
        case 0:
            // The manually placed spawn's home orientation should face the tribal fire.
            elder->SetFacingTo(elder->GetHomePosition().GetOrientation());
            elder->SetStandState(UNIT_STAND_STATE_KNEEL);
            elder->Say("Come, " + player->GetName() + ". Let us honour our ancestors.", LANG_UNIVERSAL, player);
            break;
        case 1:
            elder->SetStandState(UNIT_STAND_STATE_STAND);
            elder->HandleEmoteCommand(EMOTE_ONESHOT_BOW);
            break;
        case 2:
            elder->HandleEmoteCommand(EMOTE_ONESHOT_SPELL_CAST);
            elder->Say("Earth Mother, guide us. Ancestors, lend us your wisdom.", LANG_UNIVERSAL, player);
            break;
        case 3:
            elder->SetFacingToObject(player);
            elder->Say("May their wisdom guide you on the path ahead.", LANG_UNIVERSAL, player);
            break;
        default:
            break;
    }
}

void Reset(Creature* elder, Player* player)
{
    auto* state = elder->CustomData.Get<CeremonyState>(StateKey);
    if (!state)
        return;
    if (player && player->GetGUID() == state->participant)
    {
        auto* participant = player->CustomData.Get<ParticipantState>(ParticipantKey);
        if (participant && participant->elder == elder->GetGUID())
            player->CustomData.Erase(ParticipantKey);
    }
    if (elder->IsAlive())
    {
        elder->SetStandState(state->originalStand);
        if (elder->IsInWorld() && !elder->IsInCombat() && elder->IsStopped())
            elder->SetFacingTo(elder->GetHomePosition().GetOrientation());
    }
    elder->CustomData.Erase(StateKey);
}

void Clear(Player* player)
{
    auto* participant = player->CustomData.Get<ParticipantState>(ParticipantKey);
    if (!participant)
        return;
    ObjectGuid const guid = participant->elder;
    player->CustomData.Erase(ParticipantKey);
    auto* map = player->FindMap();
    Creature* elder = map ? map->GetCreature(guid) : nullptr;
    if (elder)
        if (auto* state = elder->CustomData.Get<CeremonyState>(StateKey);
            state && state->participant == player->GetGUID())
            Reset(elder, player);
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
        if (!Eligible(player, elder))
        {
            CloseGossipMenuFor(player);
            return true;
        }
        if (auto* state = elder->CustomData.Get<CeremonyState>(StateKey))
        {
            if (state->participant != player->GetGUID())
                elder->Whisper("I am conducting a rite. Return in a moment, young one.", LANG_UNIVERSAL, player);
            CloseGossipMenuFor(player);
            return true;
        }
        Clear(player);
        auto* state = elder->CustomData.GetDefault<CeremonyState>(StateKey);
        state->participant = player->GetGUID();
        state->originalStand = elder->getStandState();
        player->CustomData.GetDefault<ParticipantState>(ParticipantKey)->elder = elder->GetGUID();
        state->timeline.Start(true, [&](std::size_t stage) { Emit(player, elder, stage); });
        CloseGossipMenuFor(player);
        return true;
    }

    void OnAllCreatureUpdate(Creature* elder, uint32 diff) override
    {
        if (elder->GetEntry() != Elder)
            return;
        auto* state = elder->CustomData.Get<CeremonyState>(StateKey);
        if (!state)
            return;
        Player* player = ObjectAccessor::GetPlayer(*elder, state->participant);
        auto* participant = player ? player->CustomData.Get<ParticipantState>(ParticipantKey) : nullptr;
        bool const eligible = participant && participant->elder == elder->GetGUID() && Eligible(player, elder);
        bool const finished = state->timeline.Advance(diff, eligible,
            [&](std::size_t stage) { Emit(player, elder, stage); });
        if (!state->timeline.Active())
            Reset(elder, player);
        if (finished && Eligible(player, elder))
            player->KilledMonsterCredit(Plainsrunning::CeremonyCredit);
    }

    void OnCreatureRemoveWorld(Creature* elder) override
    {
        if (elder->GetEntry() != Elder)
            return;
        if (auto* state = elder->CustomData.Get<CeremonyState>(StateKey))
            Reset(elder, ObjectAccessor::GetPlayer(*elder, state->participant));
    }
};

class RiteCeremonyPlayer final : public PlayerScript
{
public:
    RiteCeremonyPlayer() : PlayerScript("NaxxramasRiteCeremonyPlayer", {
        PLAYERHOOK_ON_BEFORE_LOGOUT, PLAYERHOOK_ON_LOGOUT,
        PLAYERHOOK_ON_MAP_CHANGED, PLAYERHOOK_ON_BEFORE_TELEPORT, PLAYERHOOK_ON_QUEST_ABANDON }) {}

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
