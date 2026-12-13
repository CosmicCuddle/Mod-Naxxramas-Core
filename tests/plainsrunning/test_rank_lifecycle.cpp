// Isolated policy model: not a character server or a native database test.
#include "PlainsrunningSpeed.h"
#include "PlainsrunningTrainerPolicy.h"
#include <iostream>
#include <map>
#include <stdexcept>

using namespace Plainsrunning;
struct Learned { bool temporary; unsigned specMask; };
struct CharacterModel
{
    bool tauren = true;
    bool enabled = true;
    std::map<unsigned, Learned> spells;

    bool Has(unsigned spell) const
    {
        auto it = spells.find(spell);
        return it != spells.end() && (it->second.specMask & 1u);
    }
    bool HasPermanentGreater() const
    {
        auto it = spells.find(GreaterSpell);
        return it != spells.end() && !it->second.temporary && it->second.specMask;
    }
    Rank CurrentRank() const
    {
        return SelectRank(enabled, tauren, Has(BasicSpell), Has(GreaterSpell));
    }
    // Models the verified reset loop + proposed hook, including native removal
    // of higher rank when Basic is removed. Defaults restore Basic for Tauren.
    void ResetSpells()
    {
        auto original = spells;
        for (auto const& [spell, ignored] : original)
        {
            (void)ignored;
            auto current = spells.find(spell);
            if (current == spells.end()) continue;
            if (!current->second.temporary && PreservePurchasedRankOnReset(spell, HasPermanentGreater())) continue;
            if (spell == BasicSpell) spells.erase(GreaterSpell);
            spells.erase(spell);
        }
        if (tauren) spells.try_emplace(BasicSpell, Learned{false, 255});
    }
    // Models only the verified ordinary persistence path: no faction mapping
    // or skill restriction for these candidate IDs. Not a DB execution.
    void RelogAs(bool newRaceTauren)
    {
        tauren = newRaceTauren;
        for (auto it = spells.begin(); it != spells.end();)
            if (it->second.temporary) it = spells.erase(it); else ++it;
        if (tauren) spells.try_emplace(BasicSpell, Learned{false, 255});
    }
};

int main()
{
    unsigned n = 0;
    auto check = [&](bool ok, const char* message) {
        if (!ok) throw std::runtime_error(message);
        ++n;
    };
    CharacterModel buyer;
    buyer.spells = {{BasicSpell,{false,255}}, {GreaterSpell,{false,255}}, {20550,{false,255}}};
    check(buyer.CurrentRank()==Rank::Greater,"paid rank selected");
    buyer.RelogAs(false);
    check(buyer.HasPermanentGreater(),"learned row retained after race change");
    check(buyer.CurrentRank()==Rank::None,"non-Tauren receives no bonus");
    check(ComposeRunRate(1.0f,buyer.CurrentRank(),true,120)==1.0f,"no other-race speed");
    check(!CanListTraining(GreaterSpell,RidingTrainer,buyer.tauren,buyer.enabled),"non-Tauren cannot see offer");
    buyer.ResetSpells();
    check(buyer.Has(BasicSpell)&&buyer.HasPermanentGreater(),"reset preserves both paid ranks on other race");
    check(!buyer.Has(20550),"unrelated spell follows normal reset model");
    buyer.enabled=false;
    buyer.RelogAs(true);
    check(buyer.CurrentRank()==Rank::None,"return while disabled gives no benefit");
    buyer.ResetSpells();
    check(buyer.HasPermanentGreater(),"reset while disabled preserves purchase");
    buyer.enabled=true;
    check(buyer.CurrentRank()==Rank::Greater,"return and enable restores paid rank eligibility");
    check(!CanBuyTraining(GreaterSpell,RidingTrainer,true,true,60,buyer.Has(BasicSpell),buyer.Has(GreaterSpell)),"already purchased cannot buy again");
    check(buyer.spells.at(GreaterSpell).specMask==255,"spec mask retained");
    CharacterModel free;
    free.spells={{BasicSpell,{false,255}}};
    free.RelogAs(false);
    check(free.CurrentRank()==Rank::None,"free rank gives no other-race benefit");
    free.ResetSpells();
    check(!free.Has(GreaterSpell),"reset never creates purchase");
    free.RelogAs(true);
    check(free.CurrentRank()==Rank::Basic,"free rank restored on return");
    CharacterModel temporary;
    temporary.spells={{BasicSpell,{false,255}},{GreaterSpell,{true,255}}};
    check(!temporary.HasPermanentGreater(),"temporary rank not permanent");
    temporary.ResetSpells();
    check(temporary.CurrentRank()==Rank::Basic,"temporary rank not protected by reset");
    temporary.spells[GreaterSpell]={true,255};
    temporary.RelogAs(true);
    check(!temporary.Has(GreaterSpell),"temporary not persisted on relog");
    std::cout << n << " checks passed\n";
}
