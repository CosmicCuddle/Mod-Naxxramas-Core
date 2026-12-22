// CosmicCuddle — hosted disposable native load fixture only; never a live audit.
#include "DBCStores.h"
#include "ItemTemplate.h"
#include "LootMgr.h"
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
        LOG_ERROR("server.loading", "RFC_STAGE3_NATIVE_FAIL {} {}", reason, id);
        std::abort();
    }
}

class RfcSetLoadedFixture final : public WorldScript
{
public:
    RfcSetLoadedFixture() : WorldScript("RfcSetLoadedFixture", {WORLDHOOK_ON_STARTUP}) {}

    void OnStartup() override
    {
        for (uint32 id = 102025; id <= 102034; ++id)
        {
            auto const* item = sObjectMgr->GetItemTemplate(id);
            auto const* dbc = sItemStore.LookupEntry(id);
            Check(item && dbc && item->ItemSet == (id < 102030 ? 910u : 911u) &&
                item->Class == dbc->ClassID && item->SubClass == dbc->SubclassID &&
                item->SoundOverrideSubclass == dbc->SoundOverrideSubclassID &&
                item->Material == dbc->Material && item->DisplayInfoID == dbc->DisplayInfoID &&
                item->InventoryType == dbc->InventoryType && item->Sheath == dbc->SheatheType &&
                item->Quality == ITEM_QUALITY_UNCOMMON && item->Bonding == BIND_WHEN_EQUIPPED &&
                item->GetMaxStackSize() == 1, "set item parity", id);
        }
        for (uint32 setId : {910u,911u})
        {
            auto const* set = sItemSetStore.LookupEntry(setId);
            Check(set && !set->required_skill_id && !set->required_skill_value, "set lookup or skill", setId);
            uint32 first = setId == 910 ? 102025 : 102030;
            uint32 spell = setId == 910 ? 90114 : 90117;
            for (unsigned i=0; i<MAX_ITEM_SET_ITEMS; ++i)
                Check(set->itemId[i] == (i<5 ? first+i : 0), "set membership", setId);
            for (unsigned i=0; i<MAX_ITEM_SET_SPELLS; ++i)
                Check(set->spells[i] == (i<3 ? spell+i : 0) &&
                    set->items_to_triggerspell[i] == (i==0 ? 2u : i==1 ? 3u : i==2 ? 5u : 0u),
                    "set threshold", setId);
        }
        struct Expected { uint32 id, index, effect, aura; int32 value, misc, duration; };
        for (auto const& e : {
            Expected{90114,0,6,29,4,3,-1}, Expected{90115,0,6,13,6,126,-1},
            Expected{90115,1,6,135,6,126,-1}, Expected{90116,0,6,4,1,0,-1},
            Expected{90117,0,6,29,4,2,-1}, Expected{90118,0,6,99,8,0,-1},
            Expected{90118,1,6,124,8,0,-1}, Expected{90118,2,6,22,5,4,-1},
            Expected{90119,0,6,4,1,0,-1}, Expected{90120,0,6,4,1,0,10000},
            Expected{90121,0,2,0,20,0,0}, Expected{90122,0,10,0,25,0,0},
            Expected{90123,0,30,0,30,0,0}, Expected{90124,0,6,69,30,127,10000},
            Expected{90125,0,6,99,20,0,10000}, Expected{90125,1,6,124,20,0,10000}})
        {
            auto const* spell = sSpellMgr->GetSpellInfo(e.id);
            Check(spell && spell->GetDuration() == e.duration, "set spell duration", e.id);
            auto const& eff = spell->GetEffect(SpellEffIndex(e.index));
            Check(eff.Effect == e.effect && eff.ApplyAuraName == e.aura &&
                eff.CalcValue() == e.value && eff.MiscValue == e.misc, "set effect values", e.id);
        }
        Check(sSpellMgr->GetSpellInfo(90122)->DmgClass == SPELL_DAMAGE_CLASS_NONE &&
            !sSpellMgr->GetSpellBonusData(90122), "healing coefficient override",90122);
        for (uint32 id : {90116u,90119u})
        {
            auto const* proc = sSpellMgr->GetSpellProcEntry(id);
            Check(proc && proc->ProcFlags == (id == 90116 ? 87312u : 20u) &&
                proc->SpellTypeMask == (id == 90116 ? 3u : 1u) && proc->SpellPhaseMask == 2 &&
                proc->HitMask == 3 && proc->Chance == 100.0f && proc->Cooldown.count() == 0 &&
                proc->Charges == 0, "loaded listener proc", id);
            auto bounds = sObjectMgr->GetSpellScriptsBounds(id);
            Check(bounds.first != bounds.second &&
                sObjectMgr->GetScriptName(bounds.first->second) == "spell_naxx_rfc_set_listener" &&
                std::next(bounds.first) == bounds.second, "validated listener binding", id);
        }
        using Rows = std::vector<Acore::LootPolicy::ExpectedPlainRow>;
        struct Source { uint32 entry; Rows rows; };
        unsigned count = 0;
        for (auto const& source : {Source{11318,{{102031,2},{102032,3}}},
            Source{11319,{{102033,3}}}, Source{11322,{{102026,2},{102028,3}}},
            Source{11323,{{102030,2},{102034,2}}}, Source{11324,{{102025,2},{102027,3},{102029,2}}}})
        {
            auto const* tab = LootTemplates_Creature.GetLootFor(source.entry);
            std::vector<LootStoreItem const*> matched;
            Check(tab && tab->FindFixedRateRows(LOOT_MODE_DEFAULT,source.rows,matched) &&
                matched.size() == source.rows.size(), "native loaded exact row/closure", source.entry);
            count += matched.size();
            for (auto const* row : matched)
            {
                Check(sScriptMgr->CanRollCreatureFixedRateItem(row->itemid,true) &&
                    !sScriptMgr->CanRollCreatureFixedRateItem(row->itemid,false), "reserved row veto",row->itemid);
            }
        }
        Check(count == 10 && sScriptMgr->CanRollCreatureFixedRateItem(102000,false) &&
            sScriptMgr->CanRollCreatureFixedRateItem(16746,false), "boss and quest unchanged",389);
        LOG_INFO("server.loading", "RFC_STAGE3_NATIVE_LOADED_PASS items=10 spells=12 sets=2 drops=10 bindings=2; no gameplay");
    }
};
}

void AddRfcSetLoadedFixture()
{
    new RfcSetLoadedFixture();
}
