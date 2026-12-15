// The Rite of the Eternal Plains — CosmicCuddle.
// Final selections only; standard DB gossip handles all earlier stages.
#include "AllCreatureScript.h"
#include "Creature.h"
#include "GossipDef.h"
#include "Player.h"
#include "PlayerScript.h"
#include "QuestDef.h"
#include "ScriptedGossip.h"
#include <array>
#include <utility>

namespace
{
constexpr uint32 RiteOption = 90;
struct FinalChoice
{
    uint32 npc;
    uint32 menu;
    uint32 quest;
    uint32 credit;
    uint32 finalMenu;
    uint32 requiredCredit;
    uint32 trial;
};
constexpr std::array<FinalChoice, 5> Choices{{
    {7875,31011,91003,91002,31012,0,91004},
    {11823,31021,91003,91003,31022,0,91005},
    {10428,31031,91003,91004,31032,0,91006},
    {5769,31044,91007,91005,31045,0,0},
    {3057,31054,91007,91006,31055,91005,0}
}};

bool Eligible(Player* player, Creature* creature, FinalChoice const& choice)
{
    return player->IsInWorld() && player->IsAlive() &&
        !player->IsBeingTeleported() &&
        player->getRace(true) == RACE_TAUREN && player->GetLevel() >= 40 &&
        creature->IsInWorld() && creature->IsAlive() &&
        player->GetQuestStatus(choice.quest) == QUEST_STATUS_INCOMPLETE &&
        !player->GetQuestRewardStatus(choice.quest) &&
        player->GetReqKillOrCastCurrentCount(choice.quest, choice.credit) == 0 &&
        (!choice.requiredCredit || player->GetReqKillOrCastCurrentCount(choice.quest, choice.requiredCredit) == 1);
}

class RiteElderGossip final : public AllCreatureScript
{
public:
    RiteElderGossip() : AllCreatureScript("NaxxramasRiteElderGossip") {}

    bool CanCreatureGossipSelect(Player* player, Creature* creature, uint32 sender, uint32 action) override
    {
        if (sender != 0 || action != GOSSIP_OPTION_GOSSIP)
            return false;
        auto const& menu = player->PlayerTalkClass->GetGossipMenu();
        for (auto const& choice : Choices)
        {
            if (creature->GetEntry() != choice.npc || menu.GetMenuId() != choice.menu)
                continue;
            // Reserved final-stage menus must have exactly one option and the expected destination.
            // The ordinary native handler has already checked NPC interaction range and sender GUID.
            auto const* item = menu.GetItem(RiteOption);
            auto const* data = menu.GetItemData(RiteOption);
            if (menu.GetSenderGUID() != creature->GetGUID() || menu.GetMenuItemCount() != 1 ||
                !item || !data || menu.GetMenuItemSender(RiteOption) != sender ||
                menu.GetMenuItemAction(RiteOption) != action || data->GossipActionMenuId != choice.finalMenu ||
                !Eligible(player, creature, choice))
            {
                CloseGossipMenuFor(player);
                return true;
            }
            // Regional dialogue unlocks the trial, never the parent blessing.
            if (choice.quest == 91003)
            {
                if (!player->RecordPlrTrialDialogue(choice.trial))
                {
                    CloseGossipMenuFor(player);
                    player->SendSystemMessage("Your pilgrimage dialogue could not be saved. Please contact a game master.");
                    return true;
                }
                player->RefreshPlrQuestGiverStatus();
            }
            else
                player->KilledMonsterCredit(choice.credit);
            // Refresh the native quest list in the same conversation, with final NPC text.
            player->PrepareGossipMenu(creature, choice.finalMenu, true);
            player->SendPreparedGossip(creature);
            return true;
        }
        return false; // preserve all unrelated NPC selections
    }
};
constexpr std::array<std::pair<uint32, uint32>, 3> Blessings{{
    {91004,91002}, {91005,91003}, {91006,91004}
}};

void ReconcileBlessings(Player* player)
{
    if (!player->IsInWorld() || player->getRace(true) != RACE_TAUREN ||
        player->GetLevel() < 40 || player->GetQuestStatus(91003) != QUEST_STATUS_INCOMPLETE ||
        player->GetQuestRewardStatus(91003))
        return;
    for (auto const& [trial, credit] : Blessings)
        if (player->GetQuestRewardStatus(trial) &&
            player->GetReqKillOrCastCurrentCount(91003, credit) == 0)
            player->KilledMonsterCredit(credit);
}

class RiteBlessingRewards final : public PlayerScript
{
public:
    RiteBlessingRewards() : PlayerScript("NaxxramasRiteBlessingRewards", {
        PLAYERHOOK_ON_PLAYER_COMPLETE_QUEST, PLAYERHOOK_ON_PLAYER_QUEST_ACCEPT,
        PLAYERHOOK_ON_LOGIN }) {}

    void OnPlayerCompleteQuest(Player* player, Quest const* quest) override
    {
        if (quest && quest->GetQuestId() >= 91004 && quest->GetQuestId() <= 91006)
            ReconcileBlessings(player);
    }

    void OnPlayerQuestAccept(Player* player, Quest const* quest) override
    {
        if (quest && quest->GetQuestId() == 91003)
            ReconcileBlessings(player);
    }

    void OnPlayerLogin(Player* player) override { ReconcileBlessings(player); }
};
}

void AddTaurenPlainsrunningElderGossipScripts()
{
    new RiteElderGossip();
    new RiteBlessingRewards();
}
