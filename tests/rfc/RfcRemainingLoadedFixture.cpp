// CosmicCuddle — disposable startup validation only, never a live audit.
#include "DBCStores.h"
#include "ItemTemplate.h"
#include "LootMgr.h"
#include "Log.h"
#include "ObjectMgr.h"
#include "QuestDef.h"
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
        LOG_ERROR("server.loading", "RFC_REMAINING_NATIVE_FAIL {} {}", reason, id);
        std::abort();
    }
}

class RfcRemainingLoadedFixture final : public WorldScript
{
public:
    RfcRemainingLoadedFixture() : WorldScript("RfcRemainingLoadedFixture", {WORLDHOOK_ON_STARTUP}) {}

    void OnStartup() override
    {
        for (uint32 id = 102035; id <= 102049; ++id)
        {
            auto const* item = sObjectMgr->GetItemTemplate(id);
            auto const* dbc = sItemStore.LookupEntry(id);
            Check(item && dbc && item->ItemSet == 0 &&
                item->Class == dbc->ClassID && item->SubClass == dbc->SubclassID &&
                item->SoundOverrideSubclass == dbc->SoundOverrideSubclassID &&
                item->Material == dbc->Material && item->DisplayInfoID == dbc->DisplayInfoID &&
                item->InventoryType == dbc->InventoryType && item->Sheath == dbc->SheatheType &&
                item->Quality == (id >= 102040 && id <= 102042 ? ITEM_QUALITY_RARE : ITEM_QUALITY_UNCOMMON) &&
                item->Bonding == (id >= 102043 ? BIND_WHEN_PICKED_UP : BIND_WHEN_EQUIPPED) &&
                item->GetMaxStackSize() == 1, "remaining item parity", id);
        }
        for (uint32 id : {90107u,90108u})
        {
            auto const* spell = sSpellMgr->GetSpellInfo(id);
            Check(spell && spell->GetDuration() == (id == 90107 ? 5000 : 0) &&
                spell->SchoolMask == SPELL_SCHOOL_MASK_FIRE, "weapon spell duration/school", id);
            auto const& eff = spell->GetEffect(EFFECT_0);
            Check(eff.Effect == (id == 90107 ? 6u : 2u) &&
                eff.ApplyAuraName == (id == 90107 ? 3u : 0u) &&
                eff.CalcValue() == (id == 90107 ? 3 : 10) &&
                eff.Amplitude == (id == 90107 ? 1000u : 0u), "weapon spell values", id);
            Check(!sSpellMgr->GetSpellBonusData(id), "bonus override", id);
        }
        using Rows = std::vector<Acore::LootPolicy::ExpectedPlainRow>;
        struct Source { uint32 entry; Rows rows; };
        unsigned count = 0;
        for (auto const& source : {Source{11319,{{102038,2}}},Source{11320,{{102035,2},{102036,2}}},
            Source{11321,{{102037,2}}},Source{11322,{{102039,2}}}})
        {
            auto const* tab = LootTemplates_Creature.GetLootFor(source.entry);
            std::vector<LootStoreItem const*> matched;
            Check(tab && tab->FindFixedRateRows(LOOT_MODE_DEFAULT,source.rows,matched) &&
                matched.size() == source.rows.size(), "ordinary row closure",source.entry);
            count += matched.size();
            for (auto const* row : matched)
                Check(sScriptMgr->CanRollCreatureFixedRateItem(row->itemid,true) &&
                    !sScriptMgr->CanRollCreatureFixedRateItem(row->itemid,false), "ordinary reservation",row->itemid);
        }
        Check(count == 5,"ordinary count",389);
        for (uint32 entry = 11318; entry <= 11324; ++entry)
        {
            auto const* tab = LootTemplates_Creature.GetLootFor(entry);
            Check(tab && tab->HasDisjointLootClosure(LootIdSet{102040,102041,102042}),"rare closure",entry);
        }
        for (uint32 id = 102040; id <= 102042; ++id)
            Check(!sScriptMgr->CanRollCreatureFixedRateItem(id,true) &&
                !sScriptMgr->CanRollCreatureFixedRateItem(id,false),"rare generic roll veto",id);
        struct Choice { uint32 quest, slot, item; };
        for (auto const& choice : {Choice{5730,4,102043},Choice{5730,5,102044},
            Choice{5724,2,102045},Choice{5724,3,102046},Choice{5725,3,102047},
            Choice{14356,3,102047},Choice{5761,0,102048},Choice{5761,1,102049}})
        {
            auto const* q = sObjectMgr->GetQuestTemplate(choice.quest);
            Check(q && q->RewardChoiceItemId[choice.slot] == choice.item &&
                q->RewardChoiceItemCount[choice.slot] == 1,"loaded quest choice",choice.quest);
        }
        LOG_INFO("server.loading","RFC_REMAINING_NATIVE_LOADED_PASS items=15 spells=2 drops=5 quests=5 choices=8; no gameplay");
    }
};
}

void AddRfcRemainingLoadedFixture()
{
    new RfcRemainingLoadedFixture();
}
