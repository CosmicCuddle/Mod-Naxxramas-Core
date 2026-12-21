// CosmicCuddle — RFC area-proc candidate. Requires the matching three
// Spell.dbc definitions and reviewed spell_script_names bindings.
// Deliberately not registered in the module loader yet.
#include "Item.h"
#include "Player.h"
#include "ScriptMgr.h"
#include "SpellInfo.h"
#include "SpellScript.h"
#include "Unit.h"
#include <list>

namespace
{
constexpr float SecondaryRange = 5.0f; // candidate radius for cleave/splinter; approved nova radius

class spell_naxx_rfc_boss_area_proc : public SpellScript
{
    PrepareSpellScript(spell_naxx_rfc_boss_area_proc);

    bool CorrectWeapon() 
    {
        Item const* item = GetCastItem();
        if (!item || !GetCaster() || !GetCaster()->IsPlayer())
            return false;
        switch (GetSpellInfo()->Id)
        {
            case 90100: return item->GetEntry() == 102000;
            case 90101: return item->GetEntry() == 102002;
            case 90104: return item->GetEntry() == 102008;
            default: return false;
        }
    }

    bool Eligible(Unit* target, Unit* primary)
    {
        Unit* caster = GetCaster();
        if (!CorrectWeapon() || !primary || !target || !target->IsAlive() ||
            target == caster || !caster->IsValidAttackTarget(target, GetSpellInfo()))
            return false;
        bool const nova = GetSpellInfo()->Id == 90104;
        if (target == primary)
            return nova;
        // Conservative: require actual combat relationship to the wielder,
        // not merely combat with some unrelated player or NPC.
        return target->IsInCombatWith(caster) && target->IsEngagedBy(caster) &&
            primary->IsWithinDistInMap(target, SecondaryRange, true, false, false) &&
            primary->IsWithinLOSInMap(target) && caster->IsWithinLOSInMap(target) &&
            !target->HasBreakableByDamageCrowdControlAura() &&
            !target->HasFearAura() && !target->HasConfuseAura() &&
            !target->HasStunAura() && !target->HasRootAura() && !target->IsCharmed();
    }

    void FilterTargets(std::list<WorldObject*>& targets)
    {
        Unit* primary = GetExplTargetUnit();
        targets.remove_if([&](WorldObject* object)
        {
            return !object || !Eligible(object->ToUnit(), primary);
        });
        if (!primary)
            return;

        // Preserve the primary for Fire Nova, then nearest eligible enemies.
        targets.sort([&](WorldObject const* left, WorldObject const* right)
        {
            if ((left == primary) != (right == primary))
                return left == primary;
            float const ld = primary->GetDistance(left);
            float const rd = primary->GetDistance(right);
            return ld != rd ? ld < rd : left->GetGUID() < right->GetGUID();
        });
        targets.unique([](WorldObject const* left, WorldObject const* right)
        {
            return left->GetGUID() == right->GetGUID();
        });
        bool const nova = GetSpellInfo()->Id == 90104;
        // Never replace an absent primary with a third secondary.
        std::size_t const cap = nova ? (!targets.empty() && targets.front() == primary ? 3 : 2) : 1;
        while (targets.size() > cap)
            targets.pop_back();
    }

    void RecheckHit()
    {
        if (!Eligible(GetHitUnit(), GetExplTargetUnit()))
            PreventHitDamage();
    }

    void Register() override
    {
        OnObjectAreaTargetSelect += SpellObjectAreaTargetSelectFn(spell_naxx_rfc_boss_area_proc::FilterTargets, EFFECT_0, TARGET_UNIT_DEST_AREA_ENEMY);
        OnHit += SpellHitFn(spell_naxx_rfc_boss_area_proc::RecheckHit);
    }
};
}

void AddRfcBossAreaSpellScripts()
{
    RegisterSpellScript(spell_naxx_rfc_boss_area_proc);
}
