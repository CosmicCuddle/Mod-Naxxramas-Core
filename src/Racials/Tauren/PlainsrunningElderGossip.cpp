// The Rite of the Eternal Plains — CosmicCuddle.
// Final selections only; standard DB gossip handles all earlier stages.
#include "AllCreatureScript.h"
#include "Creature.h"
#include "GossipDef.h"
#include "Player.h"
#include "ScriptedGossip.h"
#include <array>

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
};
constexpr std::array<FinalChoice, 5> Choices{{
    {7875,31011,91003,91002,31012,0},
    {11823,31021,91003,91003,31022,0},
    {10428,31031,91003,91004,31032,0},
    {5769,31044,91007,91005,31045,0},
    {3057,31054,91007,91006,31055,91005}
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
            player->KilledMonsterCredit(choice.credit);
            // Rebuild the quest list AFTER credit, so the newly enabled regional quest
            // (or completed Q4/Q8) can be offered immediately with the final response.
            player->PrepareGossipMenu(creature, choice.finalMenu, true);
            player->SendPreparedGossip(creature);
            return true;
        }
        return false; // preserve all unrelated NPC selections
    }
};
}

void AddTaurenPlainsrunningElderGossipScripts()
{
    new RiteElderGossip();
}
