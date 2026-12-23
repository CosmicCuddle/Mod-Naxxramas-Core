// CosmicCuddle — disposable native integration test only.
// Outside src; copied and registered solely by the hosted test workflow.
// Not a production readiness audit, not an activation switch.
#include "DBCStores.h"
#include "ItemTemplate.h"
#include "LootMgr.h"
#include "RfcBossLootAdapter.h"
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

// Exercise native storage and native template guards only. No synthetic Player,
// no death dispatch, no loot rolls against a real creature, and no item awards.
void RunNativeLootStorageCases()
{
    using namespace Naxxramas::Rfc;
    constexpr uint32 incidental = 2589; // Linen Cloth, a native ordinary drop.
    constexpr uint32 heart = 14540;      // Taragaman's quest item.
    Check(sObjectMgr->GetItemTemplate(incidental) && sObjectMgr->GetItemTemplate(heart),
        "missing native fixture items", 389);
    unsigned storageCases = 0;
    LootIdSet forbidden;
    for (uint32 boss : {11517u, 11518u, 11519u, 11520u})
    {
        Pool const pool = BossPool(boss);
        for (std::size_t i = 0; i < pool.size; ++i)
            forbidden.insert(pool.entries[i].item);
        auto run = [&](uint32 primary, uint32 secondary)
        {
            Loot loot;
            auto add = [&](uint32 item, bool quest = false)
            {
                loot.AddItem(LootStoreItem(item, 0, 100.0f, quest, LOOT_MODE_DEFAULT, 0, 1, 1));
            };
            add(primary);
            if (secondary)
                add(secondary);
            unsigned const dedicated = secondary ? 2 : 1;
            Check(loot.items.size() == dedicated && loot.items[0].itemid == primary &&
                loot.items[0].count == 1 && (!secondary ||
                (loot.items[1].itemid == secondary && loot.items[1].count == 1)),
                "dedicated native insertion", boss);
            // Each add is one ordinary stack. Force the cap deterministically.
            for (unsigned n = 0; n < MAX_NR_LOOT_ITEMS + 2; ++n)
                add(incidental);
            Check(loot.items.size() == MAX_NR_LOOT_ITEMS &&
                loot.items[0].itemid == primary &&
                (!secondary || loot.items[1].itemid == secondary),
                "ordinary cap or dedicated preservation", boss);
            for (unsigned n = dedicated; n < loot.items.size(); ++n)
                Check(loot.items[n].itemid == incidental && loot.items[n].count == 1 &&
                    loot.items[n].itemIndex == n, "ordinary stack or index", boss);
            if (boss == 11520)
            {
                add(heart, true);
                Check(loot.quest_items.size() == 1 && loot.quest_items[0].itemid == heart &&
                    loot.quest_items[0].count == 1 && loot.quest_items[0].needs_quest &&
                    loot.items.size() == MAX_NR_LOOT_ITEMS, "separate heart storage", boss);
            }
            else
                Check(loot.quest_items.empty(), "unexpected quest item", boss);
            loot.clear();
            Check(loot.items.empty() && loot.quest_items.empty() && loot.unlootedCount == 0,
                "native clear", boss);
            ++storageCases;
        };
        for (std::size_t i = 0; i < pool.size; ++i)
        {
            run(pool.entries[i].item, 0);
            for (std::size_t j = 0; j < pool.size; ++j)
                if (pool.entries[j].secondary && i != j)
                    run(pool.entries[i].item, pool.entries[j].item);
        }
    }
    Check(storageCases == 98 && forbidden.size() == 31, "fixture coverage", 389);

    // Construct reviewed legacy groups in memory; do not replace any loaded
    // realm loot table. The actual owner-loaded reference graph is a later gate.
    unsigned groupCases = 0;
    for (uint32 boss : {11518u, 11520u})
    {
        auto const expected = LegacyGroup(boss);
        auto seed = [&](LootTemplate& table, bool drift)
        {
            for (auto const& e : expected)
                table.AddEntry(new LootStoreItem(e.itemId, 0, e.chance + (drift ? 1.0f : 0.0f),
                    false, LOOT_MODE_DEFAULT, 1, 1, 1));
            table.AddEntry(new LootStoreItem(incidental, 0, 100.0f, false, LOOT_MODE_DEFAULT, 0, 1, 1));
            if (boss == 11520)
                table.AddEntry(new LootStoreItem(heart, 0, 100.0f, true, LOOT_MODE_DEFAULT, 0, 1, 1));
        };
        LootTemplate valid;
        seed(valid, false);
        Check(valid.MatchesExactPlainGroup(1, LOOT_MODE_DEFAULT, expected) &&
            valid.HasDisjointLootClosure(forbidden, 1) &&
            !valid.HasDisjointLootClosure(forbidden, 0), "exact native group and closure", boss);
        ++groupCases;
        LootTemplate drift;
        seed(drift, true);
        Check(!drift.MatchesExactPlainGroup(1, LOOT_MODE_DEFAULT, expected),
            "reject native group drift", boss);
        ++groupCases;
        valid.AddEntry(new LootStoreItem(expected.front().itemId, 0, 100.0f,
            false, LOOT_MODE_DEFAULT, 0, 1, 1));
        Check(!valid.HasDisjointLootClosure(forbidden, 1), "reject outside-group overlap", boss);
        ++groupCases;
    }
    LOG_INFO("server.loading", "RFC_NATIVE_LOOT_STORAGE_FIXTURE_PASS storage_cases={} group_cases={}; no death or award",
        storageCases, groupCases);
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
        RunNativeLootStorageCases();
        LOG_INFO("server.loading", "RFC_NATIVE_LOADED_FIXTURE_PASS items=25 spells=12 bindings=3; no gameplay");
    }
};
}

void AddRfcBossLoadedFixture()
{
    new RfcBossLoadedFixture();
}
