// The Path of Shu'halo — CosmicCuddle.
// One ceremony per Elder spawn; no global or cross-map lock.
#include "PlainsrunningCeremony.h"
#include "PlainsrunningAncestralRitual.h"
#include "TemporarySummon.h"
#include "SpellInfo.h"
#include <array>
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

namespace Ritual = Plainsrunning::AncestralRitual;
constexpr std::array<uint32, 3> SpiritEntries{91007, 91008, 91009};
constexpr std::array<float, 3> SpiritAngles{1.0f, 0.0f, -1.0f};
constexpr float SpiritRadius=6.5f;
constexpr float HalfTurn=3.14159265358979323846f;
// Candidate single-target blessings; verify current DBC and owner balance before release.
constexpr std::array<uint32, 3> Blessings{8907, 8914, 2791};
constexpr uint32 GhostVisual = 22650;
constexpr uint32 SpiritLifetime = 300000;

struct CeremonyState : DataMap::Base
{
    ObjectGuid participant;
    Ritual::Timeline timeline;
    std::array<ObjectGuid, 3> spirits{};
    Ritual::Calling calling = Ritual::Calling::Warrior;
    uint8 originalStand = UNIT_STAND_STATE_STAND;
};

struct ParticipantState : DataMap::Base
{
    ObjectGuid elder;
};

bool GetCalling(Player const* player, Ritual::Calling& calling)
{
    if (!player)
        return false;
    switch (player->getClass())
    {
        case CLASS_WARRIOR: calling = Ritual::Calling::Warrior; return true;
        case CLASS_HUNTER: calling = Ritual::Calling::Hunter; return true;
        case CLASS_SHAMAN: calling = Ritual::Calling::Shaman; return true;
        case CLASS_DRUID: calling = Ritual::Calling::Druid; return true;
        default: return false;
    }
}

bool Eligible(Player* player, Creature const* elder)
{
    return player && player->IsInWorld() && player->IsAlive() && !player->IsInCombat() && !player->IsBeingTeleported() &&
        player->getRace(true) == RACE_TAUREN && player->GetLevel() >= 39 &&
        elder && elder->GetEntry() == Elder && elder->IsInWorld() && elder->IsAlive() &&
        !elder->IsInCombat() &&
        player->IsWithinDistInMap(elder, CeremonyRadius, true, false, false) &&
        player->GetQuestStatus(Plainsrunning::CeremonyQuest) == QUEST_STATUS_INCOMPLETE &&
        !player->GetQuestRewardStatus(Plainsrunning::CeremonyQuest) &&
        player->GetReqKillOrCastCurrentCount(Plainsrunning::CeremonyQuest, Plainsrunning::CeremonyCredit) == 0;
}

TempSummon* OwnedSpirit(Creature* elder, CeremonyState const& state, std::size_t i)
{
    if (state.spirits[i].IsEmpty())
        return nullptr;
    auto* map = elder->FindMap();
    Creature* creature = map ? map->GetCreature(state.spirits[i]) : nullptr;
    auto* spirit = creature ? creature->ToTempSummon() : nullptr;
    return spirit && spirit->GetSummonerGUID() == elder->GetGUID() &&
        spirit->GetEntry() == SpiritEntries[i] ? spirit : nullptr;
}

void DespawnSpirits(Creature* elder, CeremonyState& state)
{
    for (std::size_t i = 0; i < state.spirits.size(); ++i)
    {
        if (auto* spirit = OwnedSpirit(elder, state, i))
            spirit->UnSummon();
        state.spirits[i] = ObjectGuid::Empty;
    }
}

float AncestorFacing(Creature const* elder)
{
    return Position::NormalizeOrientation(elder->GetHomePosition().GetOrientation()+HalfTurn);
}

bool SummonSpirit(Player* player, Creature* elder, CeremonyState& state, std::size_t i)
{
    if (!state.spirits[i].IsEmpty())
        return false;
    // Reverse the original home-facing arc, independent of asynchronous turning.
    // NearPosition adjusts height; exact local scenery clearance needs gameplay.
    float relative=AncestorFacing(elder)+SpiritAngles[i]-elder->GetOrientation();
    Position pos=elder->GetNearPosition(SpiritRadius,relative);
    auto* spirit=elder->SummonCreature(SpiritEntries[i],pos,
        TEMPSUMMON_TIMED_DESPAWN,SpiritLifetime);
    if (!spirit)
        return false;
    state.spirits[i]=spirit->GetGUID();
    spirit->SetReactState(REACT_PASSIVE);
    spirit->SetImmuneToAll(true);
    spirit->RemoveUnitFlag2(UNIT_FLAG2_DO_NOT_FADE_IN);
    spirit->SetFacingToObject(player);
    return spirit->AddAura(GhostVisual,spirit)!=nullptr;
}

bool SpiritReady(Creature* elder, CeremonyState const& state, std::size_t i)
{
    auto* spirit = OwnedSpirit(elder, state, i);
    return spirit && spirit->IsInWorld() && spirit->IsAlive() && spirit->HasAura(GhostVisual);
}

bool ExistingBlessing(Player* player, std::size_t i)
{
    // Conservative candidate: never overwrite any existing rank of the same buff.
    if (player->GetAuraOfRankedSpell(Blessings[i]))
        return true;
    if (i == 0)
        return player->GetAuraOfRankedSpell(21849) != nullptr;
    if (i == 2)
        return player->GetAuraOfRankedSpell(21562) != nullptr;
    return false;
}

bool Emit(Player* player, Creature* elder, CeremonyState& state, Ritual::Stage stage)
{
    using Stage = Ritual::Stage;
    auto speech = Ritual::Speech(stage, state.calling, player->GetName());
    if (stage >= Stage::Tahok && stage <= Stage::BlessingMahala)
    {
        for (std::size_t i = 0; i < state.spirits.size(); ++i)
            if (!SpiritReady(elder, state, i))
                return false;
        bool blessing = stage >= Stage::BlessingTahok;
        auto index = static_cast<std::size_t>(stage) -
            static_cast<std::size_t>(blessing ? Stage::BlessingTahok : Stage::Tahok);
        auto* spirit = OwnedSpirit(elder, state, index);
        spirit->SetFacingToObject(player);
        spirit->Say(speech, LANG_UNIVERSAL, player);
        if (blessing)
        {
            spirit->HandleEmoteCommand(EMOTE_ONESHOT_SPELL_CAST);
            if (!ExistingBlessing(player, index) &&
                spirit->CastSpell(player, Blessings[index], true) != SPELL_CAST_OK)
                return false;
        }
        return true;
    }

    switch (stage)
    {
        case Stage::Preparation:
            elder->SetFacingTo(elder->GetHomePosition().GetOrientation());
            elder->SetStandState(UNIT_STAND_STATE_KNEEL);
            break;
        case Stage::FromEarth:
            elder->SetStandState(UNIT_STAND_STATE_STAND);
            elder->HandleEmoteCommand(EMOTE_ONESHOT_BOW);
            break;
        case Stage::TurnToAncestors:
            elder->SetFacingTo(AncestorFacing(elder));
            break;
        case Stage::SummonTahok:
        case Stage::SummonKahan:
        case Stage::SummonMahala:
            return SummonSpirit(player,elder,state,static_cast<std::size_t>(stage)-static_cast<std::size_t>(Stage::SummonTahok));
        case Stage::DepartTahok:
        case Stage::DepartKahan:
        case Stage::DepartMahala:
        {
            auto i=static_cast<std::size_t>(stage)-static_cast<std::size_t>(Stage::DepartTahok);
            auto* spirit=OwnedSpirit(elder,state,i);
            if (!spirit || !SpiritReady(elder,state,i))
                return false;
            // Stagger departures; the client controls model fading on removal.
            spirit->UnSummon();
            state.spirits[i]=ObjectGuid::Empty;
            break;
        }
        case Stage::Beseech:
            elder->HandleEmoteCommand(EMOTE_ONESHOT_SPELL_CAST);
            break;
        case Stage::Farewell:
            for (std::size_t i = 0; i < state.spirits.size(); ++i)
                if (!SpiritReady(elder, state, i))
                    return false;
            elder->HandleEmoteCommand(EMOTE_ONESHOT_BOW);
            break;
        case Stage::Conclusion:
            DespawnSpirits(elder, state);
            elder->SetFacingToObject(player);
            break;
        default:
            break;
    }
    if (!speech.empty())
        elder->Say(speech, LANG_UNIVERSAL, player);
    return true;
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
    DespawnSpirits(elder, *state);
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
    // Player lifecycle hooks only clear the local token. The owning Elder's
    // map update observes invalid eligibility and cleans up its own summons.
    player->CustomData.Erase(ParticipantKey);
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
        Ritual::Calling calling;
        if (!Eligible(player, elder) || !GetCalling(player, calling))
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
        state->calling = calling;
        state->originalStand = elder->getStandState();
        player->CustomData.GetDefault<ParticipantState>(ParticipantKey)->elder = elder->GetGUID();
        if (!state->timeline.Start(true, state->calling, player->GetName(), [&](Ritual::Stage stage) { return Emit(player, elder, *state, stage); }))
            Reset(elder, player);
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
            [&](Ritual::Stage stage) { return Emit(player, elder, *state, stage); });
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
