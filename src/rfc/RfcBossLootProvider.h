#pragma once

// Integration candidate. Deliberately not registered with the module loader.
// Requires the matching isolated core death-loot interface and a verified
// startup asset/loot preflight before constructing an enabled provider.
#include "RfcBossLootAdapter.h"
#include "Creature.h"
#include "DBCStores.h"
#include "DisableMgr.h"
#include "LootMgr.h"
#include "ObjectMgr.h"
#include "Random.h"
#include "ScriptMgr.h"

namespace Naxxramas::Rfc
{
class BossLootProvider final : public MiscScript
{
public:
    // Read-only loaded-server-data preflight. Call only after item, creature,
    // loot/reference and condition loading. This is NOT client/effect readiness.
    static bool CheckLoadedBossData()
    {
        for (uint32 boss : {11517u, 11518u, 11519u, 11520u})
        {
            CreatureTemplate const* creature = sObjectMgr->GetCreatureTemplate(boss);
            if (!creature || creature->lootid != boss || !CheckLootTable(boss))
                return false;
            for (auto const& pair : *sObjectMgr->GetCreatureTemplates())
                if (pair.first != boss && pair.second.lootid == boss)
                    return false;
            Pool const pool = BossPool(boss);
            for (std::size_t i = 0; i < pool.size; ++i)
                if (!CheckItem(pool.entries[i].item, ExpectedQuality(pool.entries[i])))
                    return false;
        }
        return true;
    }

    explicit BossLootProvider(Activation activation = {})
        : MiscScript("Naxxramas_RfcBossLootProvider", {MISCHOOK_BUILD_CREATURE_DEATH_LOOT_PLANS}),
          _activation(activation) { }

    void BuildCreatureDeathLootPlans(Creature const* source, Player const* owner,
        uint32 lootId, uint16 lootMode,
        std::vector<Acore::LootPolicy::CreatureDeathLootPlan>& offers) override
    {
        if (!_activation.requested || !_activation.assetsValidated || !source || !owner ||
            source->GetMapId() != 389 || !source->GetInstanceId() || !source->GetSpawnId() ||
            source->IsSummon() || source->IsPet() || source->GetCreatureTemplate()->lootid != lootId ||
            source->GetLootMode() != lootMode || lootMode != LOOT_MODE_DEFAULT ||
            source->GetEntry() != lootId || !BossPool(source->GetEntry()).size)
            return;

        LootTemplate const* tab = LootTemplates_Creature.GetLootFor(lootId);
        if (!tab || !CheckLootTable(source->GetEntry()))
            return;

        auto checkGroup = [tab, lootMode](uint8 group,
            std::vector<Acore::LootPolicy::ExpectedPlainRow> const& expected)
        {
            return tab->MatchesExactPlainGroup(group, lootMode, expected);
        };
        auto draw = [](unsigned exclusiveMax) { return urand(0, exclusiveMax - 1); };
        auto offer = BuildBossOffer(_activation, {source->GetMapId(), source->GetEntry(), lootId, lootMode},
            CheckItem, checkGroup, draw);
        if (offer)
            offers.push_back(*offer);
    }

private:
    static bool CheckLootTable(uint32 boss)
    {
        LootTemplate const* tab = LootTemplates_Creature.GetLootFor(boss);
        if (!tab || !BossPool(boss).size)
            return false;
        auto const expected = LegacyGroup(boss);
        uint8 const group = expected.empty() ? 0 : 1;
        if (group && !tab->MatchesExactPlainGroup(group, LOOT_MODE_DEFAULT, expected))
            return false;

        // Check the entire 31-item catalogue, not merely the selected reward.
        LootIdSet forbidden;
        for (uint32 entry : {11517u, 11518u, 11519u, 11520u})
        {
            Pool const pool = BossPool(entry);
            for (std::size_t i = 0; i < pool.size; ++i)
                forbidden.insert(pool.entries[i].item);
        }
        return forbidden.size() == 31 && tab->HasDisjointLootClosure(forbidden, group);
    }

    static bool CheckItem(uint32 id, unsigned quality)
    {
        ItemTemplate const* proto = sObjectMgr->GetItemTemplate(id);
        ItemEntry const* dbc = sItemStore.LookupEntry(id);
        return proto && dbc && proto->Quality == quality &&
            (proto->Class == ITEM_CLASS_WEAPON || proto->Class == ITEM_CLASS_ARMOR) &&
            proto->Bonding == BIND_WHEN_PICKED_UP && proto->GetMaxStackSize() == 1 &&
            !proto->StartQuest && !proto->RandomProperty && !proto->RandomSuffix &&
            !proto->HasFlag(ITEM_FLAG_MULTI_DROP) &&
            !sDisableMgr->IsDisabledFor(DISABLE_TYPE_LOOT, id, nullptr) &&
            proto->Class == dbc->ClassID && proto->SubClass == dbc->SubclassID &&
            proto->SoundOverrideSubclass == dbc->SoundOverrideSubclassID &&
            proto->Material == dbc->Material && proto->DisplayInfoID == dbc->DisplayInfoID &&
            proto->InventoryType == dbc->InventoryType && proto->Sheath == dbc->SheatheType &&
            sItemDisplayInfoStore.LookupEntry(dbc->DisplayInfoID);
    }

    Activation const _activation;
};
}
