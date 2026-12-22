// CosmicCuddle — RFC Stage 3. Exact-row rate offers only; no reward insertion.
#include "Creature.h"
#include "DBCStores.h"
#include "DisableMgr.h"
#include "LootMgr.h"
#include "ObjectMgr.h"
#include "ScriptMgr.h"

namespace
{
using Acore::LootPolicy::ExpectedPlainRow;

std::vector<ExpectedPlainRow> SetRows(uint32 entry)
{
    switch (entry)
    {
        case 11318: return {{102031,2},{102032,3}};
        case 11319: return {{102033,3}};
        case 11322: return {{102026,2},{102028,3}};
        case 11323: return {{102030,2},{102034,2}};
        case 11324: return {{102025,2},{102027,3},{102029,2}};
        default: return {};
    }
}

bool CheckItem(uint32 id)
{
    ItemTemplate const* proto = sObjectMgr->GetItemTemplate(id);
    ItemEntry const* dbc = sItemStore.LookupEntry(id);
    uint32 const setId = id < 102030 ? 910 : 911;
    return id >= 102025 && id <= 102034 && proto && dbc &&
        sItemSetStore.LookupEntry(setId) && proto->ItemSet == setId &&
        proto->Class == ITEM_CLASS_ARMOR && proto->Quality == ITEM_QUALITY_UNCOMMON &&
        proto->Bonding == BIND_WHEN_EQUIPPED && proto->GetMaxStackSize() == 1 &&
        !proto->StartQuest && !proto->RandomProperty && !proto->RandomSuffix &&
        !proto->HasFlag(ITEM_FLAG_MULTI_DROP) &&
        !sDisableMgr->IsDisabledFor(DISABLE_TYPE_LOOT, id, nullptr) &&
        proto->Class == dbc->ClassID && proto->SubClass == dbc->SubclassID &&
        proto->SoundOverrideSubclass == dbc->SoundOverrideSubclassID &&
        proto->Material == dbc->Material && proto->DisplayInfoID == dbc->DisplayInfoID &&
        proto->InventoryType == dbc->InventoryType && proto->Sheath == dbc->SheatheType &&
        sItemDisplayInfoStore.LookupEntry(dbc->DisplayInfoID);
}

class RfcSetLootProvider final : public MiscScript
{
public:
    explicit RfcSetLootProvider(bool enabled)
        : MiscScript("Naxxramas_RfcSetLootProvider", {MISCHOOK_BUILD_CREATURE_DEATH_LOOT_PLANS, MISCHOOK_CAN_ROLL_CREATURE_FIXED_RATE_ITEM}),
          _enabled(enabled) { }

    bool CanRollCreatureFixedRateItem(uint32 itemId, bool authorizedRow) override
    {
        // Reserved Stage 3 IDs cannot fall back to generic creature loot.
        // No changes to unrelated items or non-creature stores.
        return itemId < 102025 || itemId > 102034 || (_enabled && authorizedRow);
    }

    void BuildCreatureDeathLootPlans(Creature const* source, Player const* owner,
        uint32 lootId, uint16 lootMode,
        std::vector<Acore::LootPolicy::CreatureDeathLootPlan>& offers) override
    {
        if (!_enabled || !source || !owner || source->GetMapId() != 389 ||
            !source->GetInstanceId() || !source->GetSpawnId() ||
            source->IsSummon() || source->IsPet() || source->GetEntry() != lootId ||
            source->GetCreatureTemplate()->lootid != lootId ||
            lootMode != LOOT_MODE_DEFAULT || source->GetLootMode() != lootMode)
            return;
        auto rows = SetRows(source->GetEntry());
        if (rows.empty())
            return;
        for (auto const& row : rows)
            if (!CheckItem(row.itemId))
                return;

        Acore::LootPolicy::CreatureDeathLootPlan plan;
        plan.fixedRateRows = std::move(rows);
        offers.push_back(std::move(plan));
    }

private:
    bool const _enabled;
};
}

void AddRfcSetLootScripts(bool enabled)
{
    new RfcSetLootProvider(enabled);
}
