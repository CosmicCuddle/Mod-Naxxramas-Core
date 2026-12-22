// CosmicCuddle — Stage 3/6 candidate, not registered or bound yet.
#include "Player.h"
#include "Random.h"
#include "ScriptMgr.h"
#include "Spell.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include "SpellScript.h"
#include "Unit.h"

namespace
{
constexpr uint32 Infusion = 90116;
constexpr uint32 Fury = 90119;
constexpr uint32 Charge = 90120;
constexpr uint32 Fire = 90121;
constexpr uint32 Heal = 90122;
constexpr uint32 Mana = 90123;
constexpr uint32 Shield = 90124;
constexpr uint32 AttackPower = 90125;
constexpr uint32 CooldownMs = 45000;

enum class EventKind { None, Damage, Healing, Melee };

EventKind Classify(Player* player, ProcEventInfo& event, uint32 listener)
{
    Unit* target = event.GetActionTarget();
    if (!player || !player->IsAlive() || event.GetActor() != player ||
        !target || !target->IsAlive() ||
        event.GetTriggerAuraSpell())
        return EventKind::None;

    uint32 const hits = event.GetHitMask();
    constexpr uint32 failures = PROC_HIT_MISS | PROC_HIT_FULL_RESIST |
        PROC_HIT_DODGE | PROC_HIT_PARRY | PROC_HIT_EVADE |
        PROC_HIT_IMMUNE | PROC_HIT_DEFLECT | PROC_HIT_REFLECT | PROC_HIT_FULL_BLOCK;
    if (!(hits & (PROC_HIT_NORMAL | PROC_HIT_CRITICAL)) || (hits & failures))
        return EventKind::None;

    Spell const* cast = event.GetProcSpell();
    if (cast && (cast->GetCaster() != player ||
        (cast->GetOriginalCaster() && cast->GetOriginalCaster() != player) ||
        cast->GetTriggeredCastFlags() != TRIGGERED_NONE ||
        cast->m_CastItem || cast->GetTriggeredByAuraSpellInfo()))
        return EventKind::None;

    uint32 const types = event.GetTypeMask();
    // Native CalcDamageInfo auto-swing dispatch uses phase/type zero.
    if (cast ? event.GetSpellPhaseMask() != PROC_SPELL_PHASE_HIT :
        (listener != Fury || !(types & PROC_FLAG_DONE_MELEE_AUTO_ATTACK) || event.GetSpellInfo() ||
         (event.GetSpellPhaseMask() != PROC_SPELL_PHASE_NONE && event.GetSpellPhaseMask() != PROC_SPELL_PHASE_HIT)))
        return EventKind::None;
    if (types & PROC_FLAG_DONE_PERIODIC)
        return EventKind::None;

    DamageInfo const* damage = event.GetDamageInfo();
    bool const directDamage = damage && damage->GetAttacker() == player &&
        damage->GetVictim() == target && damage->GetDamage() > 0 &&
        (damage->GetDamageType() == SPELL_DIRECT_DAMAGE || damage->GetDamageType() == DIRECT_DAMAGE) &&
        target != player && player->IsValidAttackTarget(target) &&
        target->IsInCombatWith(player);

    if (listener == Fury)
    {
        if (!directDamage || (damage->GetAttackType() != BASE_ATTACK &&
            damage->GetAttackType() != OFF_ATTACK))
            return EventKind::None;
        if (cast)
            return (types & PROC_FLAG_DONE_SPELL_MELEE_DMG_CLASS) ? EventKind::Melee : EventKind::None;
        return (types & PROC_FLAG_DONE_MELEE_AUTO_ATTACK) && damage->GetDamageType() == DIRECT_DAMAGE ?
            EventKind::Melee : EventKind::None;
    }

    // Only genuine direct casts, not auto attacks, wand shots or periodic ticks.
    if (listener != Infusion || !cast || (types & (PROC_FLAG_DONE_MELEE_AUTO_ATTACK | PROC_FLAG_DONE_RANGED_AUTO_ATTACK)))
        return EventKind::None;
    if (HealInfo const* heal = event.GetHealInfo())
        return heal->GetTarget() == target && heal->GetHeal() > 0 &&
            player->IsValidAssistTarget(target) ? EventKind::Healing : EventKind::None;
    return directDamage && damage->GetDamageType() == SPELL_DIRECT_DAMAGE ?
        EventKind::Damage : EventKind::None;
}

class spell_naxx_rfc_set_listener : public AuraScript
{
    PrepareAuraScript(spell_naxx_rfc_set_listener);

    bool Validate(SpellInfo const* info) override
    {
        return (info->Id == Infusion || info->Id == Fury) &&
            ValidateSpellInfo({Infusion, Fury, Charge, Fire, Heal, Mana, Shield, AttackPower});
    }

    bool Check(ProcEventInfo& event)
    {
        Player* player = GetTarget()->ToPlayer();
        return Classify(player, event, GetSpellInfo()->Id) != EventKind::None;
    }

    void Proc(AuraEffect const* effect, ProcEventInfo& event)
    {
        PreventDefaultAction();
        Player* player = GetTarget()->ToPlayer();
        uint32 const listener = GetSpellInfo()->Id;
        EventKind const kind = Classify(player, event, listener);
        if (kind == EventKind::None)
            return;

        // Claim BEFORE checking charge/cooldown and before the 10% roll.
        // A later target of the same cast must not consume its newly made charge,
        // re-roll a failure, or consume a charge twice.
        if (Spell const* cast = event.GetProcSpell())
            if (!cast->TryClaimProcScriptEvent(listener))
                return;

        if (listener == Infusion && player->HasAura(Charge))
        {
            Unit* target = event.GetActionTarget();
            player->RemoveAurasDueToSpell(Charge);
            player->CastSpell(target, kind == EventKind::Healing ? Heal : Fire, true, nullptr, effect);
            if (player->GetMaxPower(POWER_MANA) > 0)
                player->CastSpell(player, Mana, true, nullptr, effect);
            return;
        }

        // Character spell cooldown rather than disposable aura-instance ICD.
        // Native ordinary logout persistence is available; crash/arena/reset
        // behavior remains a separate validation gate.
        if (player->HasSpellCooldown(listener) || !roll_chance_i(10))
            return;
        // Player::_AddSpellCooldown adds the current game time internally.
        player->AddSpellCooldown(listener, 0, CooldownMs);
        if (listener == Infusion)
            player->CastSpell(player, Charge, true, nullptr, effect);
        else
        {
            player->CastSpell(player, Shield, true, nullptr, effect);
            player->CastSpell(player, AttackPower, true, nullptr, effect);
        }
    }

    void Removed(AuraEffect const*, AuraEffectHandleModes)
    {
        if (GetSpellInfo()->Id == Infusion)
            GetTarget()->RemoveAurasDueToSpell(Charge);
        else
        {
            GetTarget()->RemoveAurasDueToSpell(Shield);
            GetTarget()->RemoveAurasDueToSpell(AttackPower);
        }
        // Never clear the cooldown when the set aura is removed.
    }

    void Register() override
    {
        DoCheckProc += AuraCheckProcFn(spell_naxx_rfc_set_listener::Check);
        OnEffectProc += AuraEffectProcFn(spell_naxx_rfc_set_listener::Proc, EFFECT_0, SPELL_AURA_DUMMY);
        AfterEffectRemove += AuraEffectRemoveFn(spell_naxx_rfc_set_listener::Removed, EFFECT_0, SPELL_AURA_DUMMY, AURA_EFFECT_HANDLE_REAL);
    }
};
}

void AddRfcSetProcScripts()
{
    RegisterSpellScript(spell_naxx_rfc_set_listener);
}
