// Naxxramas Core - Plainsrunning development candidate. Credit: CosmicCuddle.
// Requires the separate generic run-speed hook in AzerothCore.
#include "PlainsrunningTravel.h"
#include "PlainsrunningTrainerPolicy.h"
#include "Config.h"
#include "Creature.h"
#include "Map.h"
#include "Log.h"
#include "NPCPackets.h"
#include "Trainer.h"
#include <string>
#include "Player.h"
#include "ScriptMgr.h"
#include "AllSpellScript.h"
#include "SpellAuras.h"
#include "Spell.h"
#include "SpellInfo.h"

namespace
{
// Startup-only exact character selector; empty disables per-player diagnostics.
std::string DiagnosticCharacter;
constexpr char DiagnosticKey[] = "NaxxramasCore.Plainsrunning.Diagnostic";
struct DiagnosticState : DataMap::Base
{
    uint32 elapsed = 0;
    uint32 emitted = 0;
    uint32 trainerEmitted = 0;
};
bool DiagnosticDue(Player* player, uint32 elapsed)
{
    if (DiagnosticCharacter.empty() || player->GetName() != DiagnosticCharacter)
        return false;
    auto* state = player->CustomData.GetDefault<DiagnosticState>(DiagnosticKey);
    if (state->emitted >= 30)
        return false;
    state->elapsed += elapsed;
    if (state->elapsed < 2000)
        return false;
    state->elapsed = 0;
    ++state->emitted;
    return true;
}

bool HasPermanentGreater(Player const* player)
{
    auto const& spells = player->GetSpellMap();
    auto const it = spells.find(Plainsrunning::GreaterSpell);
    return it != spells.end() && it->second->State != PLAYERSPELL_REMOVED &&
        it->second->State != PLAYERSPELL_TEMPORARY && it->second->specMask != 0;
}

constexpr char StateKey[] = "NaxxramasCore.Plainsrunning.Travel";
struct TravelState : DataMap::Base
{
    Plainsrunning::Travel travel;
};

Plainsrunning::Rank GetRank(Player const* player)
{
    static_assert(FORM_NONE == 0 && FORM_GHOSTWOLF == 16 && FORM_CAT == 1 && FORM_BEAR == 5 && FORM_DIREBEAR == 8 && FORM_TRAVEL == 3 &&
        FORM_BATTLESTANCE == 17 && FORM_DEFENSIVESTANCE == 18 && FORM_BERSERKERSTANCE == 19,
        "Plainsrunning form mapping must match native definitions");
    auto const learned = Plainsrunning::SelectRank(
        player->getRace(true) == RACE_TAUREN,
        player->HasSpell(Plainsrunning::BasicSpell),
        player->HasSpell(Plainsrunning::GreaterSpell));
    return Plainsrunning::SelectFormRank(learned, uint32(player->GetShapeshiftForm()));
}

bool IsEligible(Player const* player)
{
    // GetVictim is the active attack target, not the selected UI target.
    // Greater cannot retain momentum after initiating an attack, even before a hit.
    if (GetRank(player) == Plainsrunning::Rank::Greater && player->GetVictim())
        return false;
    // Conservative until city and general travel eligibility are verified.
    return player->IsInWorld() && player->IsAlive() &&
        !player->HasAura(1604) && !player->IsPolymorphed() && !player->IsCharmed() &&
        !player->IsMounted() && !player->IsInFlight() && !player->IsFlying() &&
        !player->IsInWater() && !player->GetVehicle() &&
        !player->IsBeingTeleported() && !player->HasStealthAura() &&
        player->FindMap() &&
        !player->FindMap()->Instanceable() && player->IsOutdoors();
}

constexpr uint32 MomentumAura = 90069;

void SyncMomentumAura(Player* player, uint32 points)
{
    if (!points)
    {
        player->RemoveAurasDueToSpell(MomentumAura);
        return;
    }
    Aura* aura = player->GetAura(MomentumAura);
    if (!aura)
        aura = player->AddAura(MomentumAura, player);
    if (aura && aura->GetStackAmount() != points)
        aura->SetStackAmount(static_cast<uint8>(points));
}

void Clear(Player* player)
{
    auto* state = player->CustomData.Get<TravelState>(StateKey);
    if (!state)
        return;
    SyncMomentumAura(player, 0);
    bool const changed = state->travel.BonusHalfPoints() != 0;
    player->CustomData.Erase(StateKey);
    if (changed && player->IsInWorld())
        player->UpdateSpeed(MOVE_RUN, true);
}

class PlainsrunningPlayerScript final : public PlayerScript
{
public:
    PlainsrunningPlayerScript() : PlayerScript("NaxxramasPlainsrunning", {
        PLAYERHOOK_ON_UPDATE, PLAYERHOOK_ON_LOGIN,
        PLAYERHOOK_ON_MAP_CHANGED, PLAYERHOOK_ON_BEFORE_LOGOUT,
        PLAYERHOOK_ON_BEFORE_TELEPORT, PLAYERHOOK_ON_MODIFY_TRAINER_OFFER,
        PLAYERHOOK_ON_MODIFY_POSITIVE_RUN_RATE, PLAYERHOOK_CAN_RESET_LEARNED_SPELL,
        PLAYERHOOK_ON_BEFORE_RECEIVE_SPELL_LIST_FROM_TRAINER, PLAYERHOOK_ON_GET_TRAINER_SPELL_STATE }) { }

    void OnPlayerUpdate(Player* player, uint32 elapsed) override
    {
        auto const rank = GetRank(player);
        bool const eligible = rank != Plainsrunning::Rank::None && IsEligible(player);
        bool const diagnostic = DiagnosticDue(player, elapsed);
        if (diagnostic)
            LOG_INFO("server.worldserver", "Plainsrunning diagnostic: race={} basic={} greater={} rank={} eligible={} world={} alive={} combat={} mounted={} flight={} flying={} water={} vehicle={} teleport={} stealth={} form={} map={} instance={} outdoors={}",
                uint32(player->getRace(true)), player->HasSpell(Plainsrunning::BasicSpell), player->HasSpell(Plainsrunning::GreaterSpell), uint32(rank), eligible,
                player->IsInWorld(), player->IsAlive(), player->IsInCombat(), player->IsMounted(), player->IsInFlight(), player->IsFlying(), player->IsInWater(),
                bool(player->GetVehicle()), player->IsBeingTeleported(), player->HasStealthAura(), uint32(player->GetShapeshiftForm()), bool(player->FindMap()),
                player->FindMap() && player->FindMap()->Instanceable(), player->IsOutdoors());
        if (!eligible)
        {
            Clear(player);
            return;
        }
        auto* state = player->CustomData.GetDefault<TravelState>(StateKey);
        Plainsrunning::TravelSample sample;
        sample.rank = rank;
        sample.inCombat = player->IsInCombat() || player->GetVictim();
        uint32 const currentForm = uint32(player->GetShapeshiftForm());
        sample.restrictedForm = Plainsrunning::IsBasicOnlyForm(currentForm) ? currentForm : 0;
        sample.swiftTravel = Plainsrunning::IsSwiftTravel(rank, uint32(player->GetShapeshiftForm()));
        sample.eligible = true;
        // Carrier motion is not character locomotion, regardless of object identity.
        sample.groundIntent = !player->GetTransport() && !player->IsWalking() && player->HasUnitMovementFlag(
            MOVEMENTFLAG_FORWARD | MOVEMENTFLAG_STRAFE_LEFT | MOVEMENTFLAG_STRAFE_RIGHT);
        sample.airborne = !player->GetTransport() && player->IsFalling();
        sample.map = player->GetMapId();
        sample.x = player->GetPositionX();
        sample.y = player->GetPositionY();
        if (state->travel.Advance(sample, elapsed))
            player->UpdateSpeed(MOVE_RUN, true);
        SyncMomentumAura(player, Plainsrunning::DisplayStacks(rank,
            state->travel.BonusHalfPoints(), state->travel.SwiftTravel()));
        if (diagnostic)
            LOG_INFO("server.worldserver", "Plainsrunning diagnostic: ground={} forward={} strafeLeft={} strafeRight={} walking={} transport={} airborne={} elapsed={} pendingMs={} windowDistance={} swiftTravel={} halfPoints={} aura={}",
                sample.groundIntent, player->HasUnitMovementFlag(MOVEMENTFLAG_FORWARD), player->HasUnitMovementFlag(MOVEMENTFLAG_STRAFE_LEFT),
                player->HasUnitMovementFlag(MOVEMENTFLAG_STRAFE_RIGHT), player->IsWalking(), bool(player->GetTransport()), sample.airborne, elapsed,
                state->travel.PendingMs(), state->travel.LastWindowDistance(), sample.swiftTravel, state->travel.BonusHalfPoints(), bool(player->GetAura(MomentumAura)));
    }

    void OnPlayerModifyPositiveRunRate(Player const* player, float& rate) override
    {
        auto const rank = GetRank(player);
        if (rank == Plainsrunning::Rank::None)
            return;
        auto const* state = player->CustomData.Get<TravelState>(StateKey);
        bool const swiftTravel = Plainsrunning::IsSwiftTravel(rank, uint32(player->GetShapeshiftForm()));
        uint32 const formId = uint32(player->GetShapeshiftForm());
        if (state && state->travel.RestrictedForm() == (Plainsrunning::IsBasicOnlyForm(formId) ? formId : 0) && rank == state->travel.CurrentRank() && swiftTravel == state->travel.SwiftTravel())
            rate = Plainsrunning::ComposeRunRate(rate, rank, IsEligible(player),
                state->travel.BonusHalfPoints(), swiftTravel, formId);
    }

    // Playerbots' generic CanTeachSpell path also uses this shared trainer state.
    // Only veto an available offer; never restore a restriction from another module.
    // Actual NPC identity and fixed price still require the native purchase hook.
    void OnPlayerGetTrainerSpellState(Player const* player, uint32 trainerId,
        uint32 spell, Trainer::SpellState& state) override
    {
        if (spell != Plainsrunning::GreaterSpell || state != Trainer::SpellState::Available)
            return;
        bool const riteRewarded = Plainsrunning::AllRiteQuestsRewarded([player](uint32 quest)
        {
            return player->GetQuestRewardStatus(quest);
        });
        if (trainerId != 37 || !Plainsrunning::CanBuyTraining(spell, Plainsrunning::RidingTrainer,
                player->getRace(true) == RACE_TAUREN, player->GetLevel(),
                player->HasSpell(Plainsrunning::BasicSpell), player->HasSpell(Plainsrunning::GreaterSpell),
                riteRewarded))
            state = Trainer::SpellState::Unavailable;
    }

    void OnPlayerModifyTrainerOffer(Player const* player, Creature const* trainer,
        uint32 spell, uint32 baseCost, bool buying, bool& allowed, int32& cost,
        bool& verifyDirectLearning) override
    {
        if (spell != Plainsrunning::GreaterSpell)
            return;
        bool const tauren = player->getRace(true) == RACE_TAUREN;
        bool const riteRewarded = Plainsrunning::AllRiteQuestsRewarded([player](uint32 quest)
        {
            return player->GetQuestRewardStatus(quest);
        });
        bool const permitted = buying ? Plainsrunning::CanBuyTraining(spell, trainer->GetEntry(),
            tauren, player->GetLevel(),
            player->HasSpell(Plainsrunning::BasicSpell), player->HasSpell(Plainsrunning::GreaterSpell), riteRewarded) :
            Plainsrunning::CanListTraining(spell, trainer->GetEntry(), tauren, riteRewarded);
        allowed = allowed && permitted;
        cost = Plainsrunning::TrainingCost(spell, baseCost, 1.0f);
        verifyDirectLearning = true;
    }

    // Observational only: do not bypass native or other module trainer filters.
    void OnPlayerBeforeReceiveSpellListFromTrainer(Player* player, Creature* trainer,
        WorldPackets::NPC::TrainerList& list) override
    {
        if (DiagnosticCharacter.empty() || player->GetName() != DiagnosticCharacter ||
            trainer->GetEntry() != Plainsrunning::RidingTrainer)
            return;
        auto* state = player->CustomData.GetDefault<DiagnosticState>(DiagnosticKey);
        if (state->trainerEmitted >= 10)
            return;
        ++state->trainerEmitted;
        auto it = std::find_if(list.Spells.begin(), list.Spells.end(), [](auto const& offer)
        {
            return offer.SpellID == int32(Plainsrunning::GreaterSpell);
        });
        bool present = it != list.Spells.end();
        LOG_INFO("server.worldserver", "Plainsrunning trainer diagnostic: npc={} level={} basic={} greater={} fit={} present={} state={} cost={}",
            trainer->GetEntry(), uint32(player->GetLevel()), player->HasSpell(Plainsrunning::BasicSpell),
            player->HasSpell(Plainsrunning::GreaterSpell), player->IsSpellFitByClassAndRace(Plainsrunning::GreaterSpell),
            present, present ? int32(it->Usable) : -1, present ? it->MoneyCost : -1);
    }

    bool OnPlayerCanResetLearnedSpell(Player const* player, uint32 spell) override
    {
        return !Plainsrunning::PreservePurchasedRankOnReset(spell, HasPermanentGreater(player));
    }

    void OnPlayerLogin(Player* player) override
    {
        Clear(player);
        // Clear any saved display aura before rebuilding movement momentum.
        SyncMomentumAura(player, 0);
    }
    void OnPlayerMapChanged(Player* player) override { Clear(player); }
    void OnPlayerBeforeLogout(Player* player) override { Clear(player); }

    bool OnPlayerBeforeTeleport(Player* player, uint32, float, float, float, float,
        uint32, Unit*) override
    {
        // Conservative reset at the pre-teleport hook; never veto a teleport.
        Clear(player);
        return true;
    }
};

class PlainsrunningWorldScript final : public WorldScript
{
public:
    PlainsrunningWorldScript() : WorldScript("NaxxramasPlainsrunningConfig", { WORLDHOOK_ON_STARTUP }) { }

    void OnStartup() override
    {
        DiagnosticCharacter = sConfigMgr->GetOption<std::string>("NaxxramasCore.Plainsrunning.DiagnosticCharacter", "");
        if (!DiagnosticCharacter.empty())
            LOG_INFO("server.worldserver", "Plainsrunning diagnostic startup: exact character filter configured");
    }
};

// The native AllSpellScript cast notification occurs after cast validation
// and execution. Failed cast attempts must not discard momentum.
class PlainsrunningSpellScript final : public AllSpellScript
{
public:
    PlainsrunningSpellScript() : AllSpellScript("NaxxramasPlainsrunningOffensiveCast", { ALLSPELLHOOK_ON_CAST }) { }

    void OnSpellCast(Spell* spell, Unit* caster, SpellInfo const* info, bool) override
    {
        if (!caster || !spell || !info || spell->IsTriggered() || info->IsPositive())
            return;
        if (Player* player = caster->ToPlayer())
            if (GetRank(player) == Plainsrunning::Rank::Greater)
                Clear(player);
    }
};

class PlainsrunningUnitScript final : public UnitScript
{
public:
    PlainsrunningUnitScript() : UnitScript("NaxxramasPlainsrunningReset", true,
        { UNITHOOK_ON_DAMAGE, UNITHOOK_ON_UNIT_DEATH, UNITHOOK_ON_AURA_APPLY }) { }

    void OnDamage(Unit* attacker, Unit* victim, uint32& damage) override
    {
        // No damage modification. This hook is before final damage resolution.
        if (!damage)
            return;
        if (attacker && attacker != victim)
            if (Player* player = attacker->ToPlayer())
                // Greater resets on active attacks or deliberate harmful casts,
                // not incidental reflected damage or existing periodic effects.
                if (GetRank(player) == Plainsrunning::Rank::Greater && player->GetVictim())
                    Clear(player);
    }

    void OnAuraApply(Unit* unit, Aura* aura) override
    {
        // Use the native Daze result; never roll our own Daze chance.
        if (unit && aura && aura->GetId() == 1604)
            if (Player* player = unit->ToPlayer())
                Clear(player);
    }

    void OnUnitDeath(Unit* unit, Unit*) override
    {
        if (unit)
            if (Player* player = unit->ToPlayer())
                Clear(player);
    }
};
}

void AddTaurenPlainsrunningScripts()
{
    new PlainsrunningWorldScript();
    new PlainsrunningPlayerScript();
    new PlainsrunningUnitScript();
    new PlainsrunningSpellScript();
}
