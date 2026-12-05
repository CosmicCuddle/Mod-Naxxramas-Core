/*
 * Naxxramas Core / Bot Consumables - Hunter ammunition top-up
 *
 * Off by default. Inventory only; does NOT equip, SetAmmo, change weapons,
 * use mail, grant arbitrary rare/quest/PvP ammo, or bypass the command cooldown.
 * A separate default-OFF owner option permits <=200 Doomshot per eligible bot.
 * Caller is an already-scoped, human-master-invoked dungeon/raid preparation.
 */
#include "HunterAmmoProvision.h"
#include "HunterAmmoSelection.h"
#include "WorldBossIpGate.h"

#include "Bag.h"
#include "Config.h"
#include "Group.h"
#include "Map.h"
#include "WorldSession.h"
#include "Item.h"
#include "ItemTemplate.h"
#include "ObjectMgr.h"
#include "Player.h"
#include "PlayerbotAI.h"
#include "PlayerbotMgr.h"
#include "PlayerbotIdentityGeneration.h"

#include <algorithm>
#include <cstdint>

namespace NaxxramasHunterAmmo
{
    // Place projectiles in the explicitly selected equipped quiver slot.
    // This is NOT a generic bag insertion and never moves existing items.
    static uint32_t StoreAmmoInQuiverSlot(Player* bot, uint8 bagSlot,
                                          uint8 itemSlot, uint32_t itemId,
                                          uint32_t count)
    {
        if (!count)
            return 0;

        ItemPosCountVec dest;
        uint32 noSpace = 0;
        if (bot->CanStoreNewItem(bagSlot, itemSlot, dest, itemId,
                                count, &noSpace) != EQUIP_ERR_OK ||
            noSpace || dest.size() != 1 ||
            dest.front().pos != ((static_cast<uint16>(bagSlot) << 8) | itemSlot) ||
            dest.front().count != count)
            return 0;

        uint32 const before = bot->GetItemCount(itemId, false);
        Item* addedItem = bot->StoreNewItem(dest, itemId, true);
        if (!addedItem)
            return 0;

        uint32 const after = bot->GetItemCount(itemId, false);
        uint32 const added = ObservedAdded(before, after, count);
        if (added)
            bot->SendNewItem(addedItem, added, true, false);
        return added;
    }

    // Native item-template validation. The only item-level-61 exception
    // is the explicitly identified Vanilla premium bullet, not a wider era cap.
    static bool RaidAmmoUsable(Player* bot, uint32_t id, RaidAmmo policy,
                              bool premium, uint32_t level)
    {
        if (!id || id != (premium ? policy.premiumItem : policy.standardItem))
            return false;
        ItemTemplate const* item = sObjectMgr->GetItemTemplate(id);
        return item && item->Class == ITEM_CLASS_PROJECTILE &&
            item->SubClass == policy.subclass && item->InventoryType == INVTYPE_AMMO &&
            item->RequiredLevel <= level && item->Stackable > 0 &&
            (premium ? (item->Quality == ITEM_QUALITY_RARE &&
                        item->ItemLevel == policy.premiumItemLevel &&
                        level >= policy.premiumMinLevel)
                     : (item->Quality <= ITEM_QUALITY_UNCOMMON && item->ItemLevel <= 60)) &&
            (item->BagFamily & (policy.subclass == 2 ? BAG_FAMILY_MASK_ARROWS : BAG_FAMILY_MASK_BULLETS)) &&
            bot->CheckAmmoCompatibility(item) && bot->CanUseAmmo(id) == EQUIP_ERR_OK;
    }

    // Fill existing matching stacks first, then empty slots. Count the
    // character's entire accessible inventory before every grant. Never
    // move items or spill a slot-targeted grant into another bag.
    static uint32_t FillRaidAmmoSlots(Player* bot, Bag* quiver, uint8 bagSlot,
                                    uint32_t id, uint32_t target)
    {
        ItemTemplate const* item = sObjectMgr->GetItemTemplate(id);
        if (!item || !target)
            return 0;
        uint32_t const limit = QuiverSlotTarget(item->Stackable);
        if (item->MaxCount > 0)
            target = std::min<uint32_t>(target, static_cast<uint32_t>(item->MaxCount));

        uint32_t added = 0;
        for (bool emptyPass : {false, true})
        {
            for (uint8 slot = 0; slot < quiver->GetBagSize(); ++slot)
            {
                Item* existing = bot->GetItemByPos(bagSlot, slot);
                if ((existing == nullptr) != emptyPass ||
                    (existing && existing->GetEntry() != id))
                    continue;
                uint32_t const count = RaidSlotShortfall(
                    bot->GetItemCount(id, false), target,
                    existing ? existing->GetCount() : 0u, limit);
                if (count)
                    added += StoreAmmoInQuiverSlot(bot, bagSlot, slot, id, count);
            }
        }
        return added;
    }

    static Result FillVanillaRaidQuiver(Player* bot, uint32_t level,
                                       uint32_t selected, uint32_t weaponSubclass)
    {
        RaidAmmo const policy = VanillaRaidAmmo(weaponSubclass);
        if (!policy.standardItem)
            return {0, 0, Status::NoCompatibleRangedWeapon};
        if (!RaidAmmoUsable(bot, policy.standardItem, policy, false, level))
            return {0, policy.standardItem, Status::ItemRejected};

        Bag* quiver = nullptr;
        uint8 bagSlot = NULL_BAG;
        for (uint8 slot = INVENTORY_SLOT_BAG_START; slot < INVENTORY_SLOT_BAG_END; ++slot)
        {
            Bag* candidate = bot->GetBagByPos(slot);
            ItemTemplate const* item = candidate ? candidate->GetTemplate() : nullptr;
            if (!item || item->Class != ITEM_CLASS_QUIVER ||
                item->SubClass != (policy.subclass == 2 ? ITEM_SUBCLASS_QUIVER : ITEM_SUBCLASS_AMMO_POUCH) ||
                !candidate->GetBagSize())
                continue;
            if (!quiver || candidate->GetBagSize() > quiver->GetBagSize())
            {
                quiver = candidate;
                bagSlot = slot;
            }
        }
        if (!quiver)
            return {0, policy.standardItem, Status::NoMatchingQuiver};

        bool const permitPremium = sConfigMgr->GetOption<bool>(
            "NaxxramasCore.BotConsumables.HunterAmmo.Raid.AllowPremium", false);
        bool const eligible = PremiumEligible(policy, selected,
            bot->GetItemCount(policy.premiumItem, false), level, permitPremium) &&
            RaidAmmoUsable(bot, policy.premiumItem, policy, true, level);
        uint32_t const premiumAdded = eligible ?
            FillRaidAmmoSlots(bot, quiver, bagSlot, policy.premiumItem, RaidPremiumTarget) : 0u;
        uint32_t const standardAdded =
            FillRaidAmmoSlots(bot, quiver, bagSlot, policy.standardItem, RaidStandardTarget);

        uint32_t const standardStock = bot->GetItemCount(policy.standardItem, false);
        uint32_t const standardMissing = Shortfall(standardStock, RaidStandardTarget);
        uint32_t const premiumMissing = eligible ?
            Shortfall(bot->GetItemCount(policy.premiumItem, false), RaidPremiumTarget) : 0u;
        bool const needsSelection = selected != policy.standardItem &&
            bot->GetItemCount(policy.standardItem, false) > 0;
        uint32_t const added = premiumAdded + standardAdded;
        return {added, policy.standardItem,
                added ? (needsSelection ? Status::AddedVendorAmmoNeedsSelection : Status::AddedSelectedAmmo)
                      : (standardMissing || premiumMissing ? Status::NoBagSpace : Status::AlreadySupplied),
                premiumAdded, standardMissing, premiumMissing, needsSelection, standardStock};
    }

    bool RaidAmmoOwnerMatches(Player* owner, Player* bot, ObjectGuid const& preparedWeapon,
                             ObjectGuid const& preparedGroup, uint32_t preparedInstance)
    {
        if (!owner || !bot || owner == bot || !IsRealPlayer(owner) ||
            !owner->IsInWorld() || !owner->IsAlive() || owner->IsBeingTeleported() ||
            owner->IsDuringRemoveFromWorld() || !owner->GetSession() ||
            owner->GetSession()->IsLoggingOut() || owner->GetSession()->GetPlayer() != owner ||
            !bot->IsInWorld() || !bot->IsAlive() || bot->IsBeingTeleported() ||
            bot->IsDuringRemoveFromWorld() || !bot->GetSession() ||
            bot->GetSession()->IsLoggingOut() || bot->GetSession()->GetPlayer() != bot ||
            !owner->GetMap() || bot->GetMap() != owner->GetMap() ||
            owner->GetMap()->GetInstanceId() != preparedInstance || preparedWeapon.IsEmpty())
            return false;
        Group* group = owner->GetGroup();
        if (bot->GetGroup() != group || (group ? group->GetGUID() : ObjectGuid::Empty) != preparedGroup)
            return false;
        PlayerbotAI* ai = PlayerbotsMgr::instance().GetPlayerbotAI(bot);
        PlayerbotMgr* manager = PlayerbotsMgr::instance().GetPlayerbotMgr(owner);
        if (!ai || !ai->IsAltBot() || ai->GetMaster() != owner || !manager ||
            manager->GetMaster() != owner || manager->GetPlayerBot(bot->GetGUID()) != bot)
            return false;
        Item* weapon = bot->GetWeaponForAttack(RANGED_ATTACK, true);
        return weapon && !weapon->IsBroken() && weapon->GetGUID() == preparedWeapon;
    }

    bool TrySelectRaidBackupAmmo(Player* owner, Player* bot, std::string_view raidProfile,
                                 uint32_t preparedStandardId, ObjectGuid const& preparedWeapon,
                                 ObjectGuid const& preparedGroup, uint32_t preparedInstance,
                                 RaidAmmoLoginBinding preparedLogin, bool currentScopeValidated)
    {
        // A fresh, authenticated preparation scope is supplied by the future caller.
        // Never run this as a global login, inventory or per-player refill hook.
        if (!currentScopeValidated || !preparedStandardId ||
            !sConfigMgr->GetOption<bool>("NaxxramasCore.BotConsumables.HunterAmmo.Enabled", false) ||
            !sConfigMgr->GetOption<bool>("NaxxramasCore.BotConsumables.HunterAmmo.Raid.AutoSelectBackup.Enabled", false))
            return false;
        bool const raidMode = sConfigMgr->GetOption<bool>(
            "NaxxramasCore.BotConsumables.HunterAmmo.Raid.FillQuiver.Enabled", false) ||
            (raidProfile == "mc" && sConfigMgr->GetOption<bool>(
                "NaxxramasCore.BotConsumables.HunterAmmo.MoltenCore.FillQuiver.Enabled", false));
        if (!raidMode || !RaidAmmoOwnerMatches(owner, bot, preparedWeapon, preparedGroup, preparedInstance) ||
            !preparedLogin.Matches(PlayerbotIdentityGeneration::Instance().CurrentLogin(owner->GetGUID()),
                PlayerbotIdentityGeneration::Instance().CurrentLogin(bot->GetGUID())) ||
            !preparedLogin.MatchesScope(PlayerbotIdentityGeneration::Instance().CurrentAmmoScope(owner->GetGUID()),
                PlayerbotIdentityGeneration::Instance().CurrentAmmoScope(bot->GetGUID())) ||
            bot->getClass() != CLASS_HUNTER || bot->GetLevel() != 60 ||
            !IsVanillaRaidAmmoProfile(raidProfile, bot->GetMapId()) ||
            !NaxxramasWorldBossConsumables::WorldBossProgressionAllowed(bot))
            return false;
        PlayerbotAI* ai = PlayerbotsMgr::instance().GetPlayerbotAI(bot);
        if (!ai || !ai->IsAltBot())
            return false;
        Item* weapon = bot->GetWeaponForAttack(RANGED_ATTACK, true);
        ItemTemplate const* proto = weapon ? weapon->GetTemplate() : nullptr;
        if (!weapon || weapon->IsBroken() || !proto || proto->Class != ITEM_CLASS_WEAPON)
            return false;
        RaidAmmo const policy = VanillaRaidAmmo(proto->SubClass);
        if (!policy.standardItem || policy.standardItem != preparedStandardId)
            return false;
        uint32_t const selected = bot->GetUInt32Value(PLAYER_AMMO_ID);
        if ((selected && selected != policy.premiumItem) ||
            (selected && bot->GetItemCount(selected, false)) ||
            !bot->GetItemCount(policy.standardItem, false) ||
            !RaidAmmoUsable(bot, policy.standardItem, policy, false, 60))
            return false;
        // SetAmmo alone does not establish ownership or weapon compatibility.
        // The scoped caller must serialize this read/selection with inventory changes.
        bot->SetAmmo(policy.standardItem);
        return bot->GetUInt32Value(PLAYER_AMMO_ID) == policy.standardItem;
    }

    Result TopUpHunterAmmo(Player* bot, uint32_t effectiveLevel,
                           std::string_view raidProfile)
    {
        // The user must explicitly enable this separately from ordinary
        // consumable auras; never grant on module install or login.
        if (!sConfigMgr->GetOption<bool>(
                "NaxxramasCore.BotConsumables.HunterAmmo.Enabled", false))
            return {0, 0, Status::Disabled};

        if (!bot || !bot->IsInWorld() || !bot->IsAlive() ||
            bot->getClass() != CLASS_HUNTER)
            return {0, 0, Status::SkippedNotEligible};

        PlayerbotAI* ai = PlayerbotsMgr::instance().GetPlayerbotAI(bot);
        // The first rollout is intentionally confined to controlled Altbots:
        // NEVER give free ammo to human characters or global Random Bots.
        if (!ai || !ai->IsAltBot())
            return {0, 0, Status::SkippedNotEligible};

        Item* weapon = bot->GetWeaponForAttack(RANGED_ATTACK);
        if (!weapon || weapon->IsBroken())
            return {0, 0, Status::NoCompatibleRangedWeapon};

        ItemTemplate const* weaponTemplate = weapon->GetTemplate();
        if (!weaponTemplate ||
            weaponTemplate->Class != ITEM_CLASS_WEAPON)
            return {0, 0, Status::NoCompatibleRangedWeapon};

        // Use both the owner's actual level and the selected dungeon/IP
        // preparation cap; never grant out-of-era ammo to a higher-level bot.
        uint32_t const level = std::min<uint32_t>(
            std::min<uint32_t>(bot->GetLevel(), effectiveLevel), 60);

        uint32_t const selected = bot->GetUInt32Value(PLAYER_AMMO_ID);

        // Tier-wide quantities are opt-in and only reached by the existing
        // scoped raid command. Do not silently downgrade to the dungeon
        // grant path when a raid profile is invalid or IP cannot be verified.
        bool const raidMode = !raidProfile.empty() &&
            (sConfigMgr->GetOption<bool>(
                "NaxxramasCore.BotConsumables.HunterAmmo.Raid.FillQuiver.Enabled", false) ||
             (raidProfile == "mc" && sConfigMgr->GetOption<bool>(
                "NaxxramasCore.BotConsumables.HunterAmmo.MoltenCore.FillQuiver.Enabled", false)));
        if (raidMode)
        {
            if (!IsVanillaRaidAmmoProfile(raidProfile, bot->GetMapId()) ||
                level != 60 || bot->GetLevel() != 60 ||
                !NaxxramasWorldBossConsumables::WorldBossProgressionAllowed(bot))
                return {0, 0, Status::SkippedNotEligible};
            return FillVanillaRaidQuiver(bot, level, selected, weaponTemplate->SubClass);
        }

        // Non-vendor selected ammo can represent earned quest or crafted
        // supplies. Selected status alone does NOT grant infinite free ammo.
        // This second explicit opt-in is independent from overall enablement.
        bool const allowSelectedNonVendor = sConfigMgr->GetOption<bool>(
            "NaxxramasCore.BotConsumables.HunterAmmo.AllowSelectedNonVendor", false);
        Selection const chosen = ChooseAmmo(
            weaponTemplate->SubClass, selected, level,
            allowSelectedNonVendor);

        if (!chosen.itemId)
        {
            return {0, 0, chosen.decision == Decision::UnsupportedWeapon
                ? Status::NoCompatibleRangedWeapon : Status::UnsupportedSelection};
        }

        ItemTemplate const* ammo = sObjectMgr->GetItemTemplate(chosen.itemId);
        if (!ammo ||
            ammo->Class != ITEM_CLASS_PROJECTILE ||
            ammo->SubClass != chosen.projectileSubclass ||
            ammo->InventoryType != INVTYPE_AMMO ||
            ammo->RequiredLevel > level ||
            ammo->ItemLevel > 60 ||
            ammo->Quality > ITEM_QUALITY_UNCOMMON ||
            ammo->Stackable <= 0 ||
            !bot->CheckAmmoCompatibility(ammo) ||
            bot->CanUseAmmo(chosen.itemId) != EQUIP_ERR_OK)
        {
            return {0, chosen.itemId, Status::ItemRejected};
        }

        uint32_t const totalTarget = TargetCount(
            sConfigMgr->GetOption<int32>(
                "NaxxramasCore.BotConsumables.HunterAmmo.TargetCount", 600), 0);
        uint32_t rareAdded = 0;
        uint32_t rareInBags = 0;

        // Explicitly owner-authorized Doomshot exception only. Require
        // pre-existing legitimately selected Doomshot in the bot's bags:
        // never invent this rare ammunition for a Hunter who had none.
        // Separate from the existing Thorium selection opt-in.
        uint32_t const beforeRare = bot->GetItemCount(DoomshotItemId, false);
        bool const allowDoomshot = sConfigMgr->GetOption<bool>(
            "NaxxramasCore.BotConsumables.HunterAmmo.AllowOneDoomshotAllocation", false);
        uint32_t rareTarget = DoomshotAllocationTarget(
            totalTarget, selected, weaponTemplate->SubClass,
            level, beforeRare, allowDoomshot);

        if (rareTarget && chosen.decision == Decision::VendorFallback)
        {
            ItemTemplate const* rareTemplate =
                sObjectMgr->GetItemTemplate(DoomshotItemId);

            // The separate owner setting explicitly permits this one item.
            // Doomshot itself is RARE; do not weaken the ordinary
            // uncommon-or-below vendor catalogue validation above.
            if (!rareTemplate ||
                rareTemplate->Class != ITEM_CLASS_PROJECTILE ||
                rareTemplate->SubClass != 2 ||
                rareTemplate->InventoryType != INVTYPE_AMMO ||
                rareTemplate->RequiredLevel > level ||
                rareTemplate->ItemLevel > 60 ||
                rareTemplate->Quality != ITEM_QUALITY_RARE ||
                rareTemplate->Stackable <= 0 ||
                !bot->CheckAmmoCompatibility(rareTemplate) ||
                bot->CanUseAmmo(DoomshotItemId) != EQUIP_ERR_OK)
            {
                rareTarget = 0;
            }
            else
            {
                // Respect actual server stack and maximum owned count.
                rareTarget = std::min<uint32_t>(
                    rareTarget, static_cast<uint32_t>(rareTemplate->Stackable));
                if (rareTemplate->MaxCount > 0)
                    rareTarget = std::min<uint32_t>(
                        rareTarget, static_cast<uint32_t>(rareTemplate->MaxCount));

                uint32_t const rareNeeded = Shortfall(beforeRare, rareTarget);
                if (rareNeeded)
                {
                    ItemPosCountVec rareDestination;
                    uint32 rareNoSpace = 0;
                    InventoryResult const rareCapacity = bot->CanStoreNewItem(
                        NULL_BAG, NULL_SLOT, rareDestination,
                        DoomshotItemId, rareNeeded, &rareNoSpace);

                    if (rareCapacity == EQUIP_ERR_OK && !rareNoSpace &&
                        !rareDestination.empty())
                    {
                        bot->AddItem(DoomshotItemId, rareNeeded);
                        uint32_t const afterRare =
                            bot->GetItemCount(DoomshotItemId, false);
                        rareAdded = ObservedAdded(
                            beforeRare, afterRare, rareNeeded);
                    }
                }
                rareInBags = std::min<uint32_t>(
                    bot->GetItemCount(DoomshotItemId, false), rareTarget);
            }
        }

        // Keep the total prepared supply within TargetCount, counting the
        // bot's existing permitted rare allocation against the allowance.
        // Vendor ammo still respects the normal item MaxCount.
        uint32_t target = TargetCount(
            sConfigMgr->GetOption<int32>(
                "NaxxramasCore.BotConsumables.HunterAmmo.TargetCount", 600),
            ammo->MaxCount);
        if (chosen.decision == Decision::VendorFallback && rareInBags)
            target = std::min<uint32_t>(
                target, totalTarget - rareInBags);

        uint32_t const before = bot->GetItemCount(chosen.itemId, false);
        uint32_t const needed = Shortfall(before, target);
        if (!needed)
            return rareAdded
                ? Result{rareAdded, DoomshotItemId, Status::AddedSelectedAmmo, rareAdded}
                : Result{0, chosen.itemId, Status::AlreadySupplied};

        // Unlike the general TopUpToCount helper, do not risk a partial
        // bag-space grant. Native AddItem may add only SOME requested ammo;
        // always count the actual before/after delta as well.
        ItemPosCountVec destination;
        uint32 noSpace = 0;
        InventoryResult const capacity = bot->CanStoreNewItem(
            NULL_BAG, NULL_SLOT, destination, chosen.itemId, needed, &noSpace);

        if (capacity != EQUIP_ERR_OK || noSpace || destination.empty())
            return rareAdded
                ? Result{rareAdded, DoomshotItemId, Status::AddedSelectedAmmo, rareAdded}
                : Result{0, chosen.itemId, Status::NoBagSpace};

        // Only the command explicitly grants items; no timers or per-tick
        // restock. Do not change PLAYER_AMMO_ID or ammo bag/equipment.
        bot->AddItem(chosen.itemId, needed);
        uint32_t const after = bot->GetItemCount(chosen.itemId, false);
        uint32_t const added = ObservedAdded(before, after, needed);

        if (!added)
            return rareAdded
                ? Result{rareAdded, DoomshotItemId, Status::AddedSelectedAmmo, rareAdded}
                : Result{0, chosen.itemId, Status::NoBagSpace};

        // A legal vendor fallback is NOT the selected ammo when a rare
        // projectile (e.g. Doomshot) is still selected. Report it as
        // needing manual selection when the preferred stock runs out.
        return {added + rareAdded, chosen.itemId,
                chosen.decision == Decision::VendorFallback
                    ? Status::AddedVendorAmmoNeedsSelection
                    : Status::AddedSelectedAmmo,
                rareAdded};
    }
}
