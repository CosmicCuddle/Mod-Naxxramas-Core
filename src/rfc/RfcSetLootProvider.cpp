// CosmicCuddle — RFC Stage 3. Exact-row rate offers only; no reward insertion.
#include "Creature.h"
#include "DBCStores.h"
#include "DisableMgr.h"
#include "LootMgr.h"
#include "ObjectMgr.h"
#include "ScriptMgr.h"
#include "Random.h"
#include "RfcOrdinaryRarePolicy.h"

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

std::vector<ExpectedPlainRow> OrdinaryRows(uint32 entry)
{
    switch (entry)
    {
        case 11319: return {{102038,2}};
        case 11320: return {{102035,2},{102036,2}};
        case 11321: return {{102037,2}};
        case 11322: return {{102039,2}};
        default: return {};
    }
}

bool CheckItem(uint32 id)
{
    ItemTemplate const* proto = sObjectMgr->GetItemTemplate(id);
    ItemEntry const* dbc = sItemStore.LookupEntry(id);
    uint32 const setId = id < 102030 ? 910 : 911;
    bool const isSet = id >= 102025 && id <= 102034;
    bool const isOrdinary = id >= 102035 && id <= 102039;
    bool const isRare = id >= 102040 && id <= 102042;
    return (isSet || isOrdinary || isRare) && proto && dbc &&
        (isSet ? sItemSetStore.LookupEntry(setId) && proto->ItemSet == setId : proto->ItemSet == 0) &&
        (proto->Class == ITEM_CLASS_ARMOR || (isRare && proto->Class == ITEM_CLASS_WEAPON)) &&
        proto->Quality == (isRare ? ITEM_QUALITY_RARE : ITEM_QUALITY_UNCOMMON) &&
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
    explicit RfcSetLootProvider(bool enabled, bool remainingEnabled)
        : MiscScript("Naxxramas_RfcSetLootProvider", {MISCHOOK_BUILD_CREATURE_DEATH_LOOT_PLANS, MISCHOOK_CAN_ROLL_CREATURE_FIXED_RATE_ITEM}),
          _enabled(enabled), _remainingEnabled(remainingEnabled) { }

    bool CanRollCreatureFixedRateItem(uint32 itemId, bool authorizedRow) override
    {
        // Reserved Stage 3 IDs cannot fall back to generic creature loot.
        // No changes to unrelated items or non-creature stores.
        if (itemId >= 102025 && itemId <= 102034)
            return _enabled && authorizedRow;
        if (itemId >= 102035 && itemId <= 102039)
            return _enabled && _remainingEnabled && authorizedRow;
        // Rare items are awarded only by the single native death proposal.
        if (itemId >= 102040 && itemId <= 102042)
            return false;
        return true;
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
        if (_remainingEnabled)
        {
            auto ordinary = OrdinaryRows(source->GetEntry());
            // Leave already working set rows intact if the new batch is unavailable.
            if (!ordinary.empty())
            {
                auto const* tab = LootTemplates_Creature.GetLootFor(lootId);
                std::vector<LootStoreItem const*> matched;
                bool valid = tab != nullptr;
                for (auto const& row : ordinary)
                    valid = valid && CheckItem(row.itemId);
                if (valid && tab->FindFixedRateRows(lootMode, ordinary, matched))
                    rows.insert(rows.end(), ordinary.begin(), ordinary.end());
            }
        }
        if (rows.empty())
            return;
        for (auto const& row : rows)
            if (!CheckItem(row.itemId))
                return;

        Acore::LootPolicy::CreatureDeathLootPlan plan;
        plan.fixedRateRows = std::move(rows);
        if (_remainingEnabled && Naxxramas::Rfc::IsOrdinaryRfcEntry(source->GetEntry()))
        {
            auto const* tab = LootTemplates_Creature.GetLootFor(lootId);
            LootIdSet const forbidden(Naxxramas::Rfc::OrdinaryRareItems.begin(), Naxxramas::Rfc::OrdinaryRareItems.end());
            bool valid = tab != nullptr;
            for (uint32 id : forbidden)
                valid = valid && CheckItem(id);
            // Do not consume RNG for missing or conflicting assets. The core
            // separately validates the selected rare and the entire row offer.
            if (valid && tab->HasDisjointLootClosure(forbidden))
                plan.ordinaryRare = Naxxramas::Rfc::SelectOrdinaryRare(urand(0,999));
        }
        offers.push_back(std::move(plan));
    }

private:
    bool const _enabled;
    bool const _remainingEnabled;
};
}

void AddRfcSetLootScripts(bool enabled, bool remainingEnabled)
{
    new RfcSetLootProvider(enabled, remainingEnabled);
}
