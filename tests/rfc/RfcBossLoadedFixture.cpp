// CosmicCuddle — disposable native integration test only.
// Outside src; copied and registered solely by the hosted test workflow.
// Not a production readiness audit, not an activation switch.
#include "DBCStores.h"
#include "ItemTemplate.h"
#include "Log.h"
#include "ObjectMgr.h"
#include "ScriptMgr.h"
#include "ScriptDefines/WorldScript.h"
#include "SpellInfo.h"
#include "SpellMgr.h"
#include <cstdlib>

namespace
{
void Check(bool ok, char const* reason, uint32 id)
{
    if (!ok)
    {
        LOG_ERROR("server.loading", "RFC_NATIVE_FIXTURE_FAIL {} {}", reason, id);
        std::abort();
    }
}

class RfcBossLoadedFixture final : public WorldScript
{
public:
    RfcBossLoadedFixture() : WorldScript("RfcBossLoadedFixture", {WORLDHOOK_ON_STARTUP}) {}

    void OnStartup() override
    {
        for (uint32 id = 102000; id <= 102024; ++id)
        {
            ItemTemplate const* item = sObjectMgr->GetItemTemplate(id);
            ItemEntry const* dbc = sItemStore.LookupEntry(id);
            Check(item && dbc, "missing item", id);
            Check(item->Class == dbc->ClassID && item->SubClass == dbc->SubclassID &&
                item->SoundOverrideSubclass == dbc->SoundOverrideSubclassID &&
                item->Material == dbc->Material && item->DisplayInfoID == dbc->DisplayInfoID &&
                item->InventoryType == dbc->InventoryType && item->Sheath == dbc->SheatheType,
                "item DBC mismatch", id);
            Check(item->Bonding == BIND_WHEN_PICKED_UP && item->GetMaxStackSize() == 1,
                "bonding or stack mismatch", id);
        }

        struct Expected { uint32 item, spell; int32 amount, duration; uint32 effect, aura, amplitude; };
        for (Expected const& e : {
            Expected{102000,90100,10,0,2,0,0}, Expected{102002,90101,8,0,2,0,0},
            Expected{102006,90102,6,6000,6,3,2000}, Expected{102007,90103,12,0,9,0,0},
            Expected{102008,90104,12,0,2,0,0}, Expected{102016,90105,6,9000,6,3,3000},
            Expected{102017,90106,10,0,2,0,0}, Expected{102011,90109,6,-1,6,13,0},
            Expected{102014,90110,5,-1,6,13,0}, Expected{102022,90111,10,15000,6,99,0},
            Expected{102023,90112,8,15000,6,13,0}, Expected{102024,90113,100,15000,6,22,0}})
        {
            ItemTemplate const* item = sObjectMgr->GetItemTemplate(e.item);
            SpellInfo const* spell = sSpellMgr->GetSpellInfo(e.spell);
            Check(item && spell && uint32(item->Spells[0].SpellId) == e.spell, "missing item spell", e.spell);
            auto const& effect = spell->GetEffect(EFFECT_0);
            Check(effect.Effect == e.effect && effect.ApplyAuraName == e.aura &&
                effect.CalcValue() == e.amount && effect.Amplitude == e.amplitude &&
                spell->GetDuration() == e.duration, "spell effect mismatch", e.spell);
            if (e.spell == 90100 || e.spell == 90101 || e.spell == 90104)
            {
                Check(effect.TargetA.GetTarget() == TARGET_DEST_TARGET_ENEMY &&
                    effect.TargetB.GetTarget() == TARGET_UNIT_DEST_AREA_ENEMY &&
                    effect.CalcRadius() == 5.0f, "area spell shape mismatch", e.spell);
                auto bounds = sObjectMgr->GetSpellScriptsBounds(e.spell);
                Check(bounds.first != bounds.second &&
                    sObjectMgr->GetScriptName(bounds.first->second) == "spell_naxx_rfc_boss_area_proc" &&
                    std::next(bounds.first) == bounds.second, "validated script binding missing", e.spell);
            }
            if (e.spell >= 90111)
                Check(spell->GetCategory() == 65000 && spell->RecoveryTime == 300000 &&
                    spell->CategoryRecoveryTime == 300000 && item->ItemLimitCategory == 90 &&
                    item->Spells[0].SpellCategory == 65000 && item->Spells[0].SpellCategoryCooldown == 300000,
                    "horn category mismatch", e.spell);
        }
        ItemTemplate const* cuffs = sObjectMgr->GetItemTemplate(14148);
        Check(cuffs && cuffs->Quality == 3 && cuffs->ItemLevel == 19 &&
            cuffs->RequiredLevel == 14 && cuffs->Armor == 16, "Cuffs mismatch", 14148);
        LOG_INFO("server.loading", "RFC_NATIVE_LOADED_FIXTURE_PASS items=25 spells=12 bindings=3; no gameplay");
    }
};
}

void AddRfcBossLoadedFixture()
{
    new RfcBossLoadedFixture();
}
