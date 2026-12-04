#include "../../src/Systems/HunterAmmoSelection.h"
#include <cassert>
#include <iostream>
using namespace NaxxramasHunterAmmo;

int main()
{
    constexpr std::string_view profiles[] = {"mc","onyxia","bwl","zg","aq20","aq40","naxx","kazzak","azuregos"};
    constexpr unsigned maps[] = {409,249,469,309,509,531,533,0,1};
    unsigned checks = 0;
    for (unsigned i = 0; i < 9; ++i)
        for (unsigned j = 0; j < 9; ++j)
        {
            assert(IsVanillaRaidAmmoProfile(profiles[i], maps[j]) == (i == j));
            ++checks;
        }
    assert(!IsVanillaRaidAmmoProfile("dungeon",409));
    assert(!IsVanillaRaidAmmoProfile("",0));
    checks += 2;
    assert(RaidPremiumTarget == 600 && RaidStandardTarget == 2200);
    ++checks;
    for (unsigned weapon = 0; weapon < 32; ++weapon)
    {
        auto a = VanillaRaidAmmo(weapon);
        bool arrow = weapon == 2 || weapon == 18;
        bool bullet = weapon == 3;
        assert(a.premiumItem == (arrow ? 12654u : bullet ? 13377u : 0u));
        assert(a.standardItem == (arrow ? 11285u : bullet ? 11284u : 0u));
        assert(a.premiumItemLevel == (arrow ? 59u : bullet ? 61u : 0u));
        checks += 3;
        for (unsigned level = 0; level <= 80; ++level)
            for (unsigned selected : {0u,12654u,13377u,11285u,11284u})
                for (unsigned owned : {0u,1u,599u,600u,601u})
                    for (bool opt : {false,true})
                    {
                        bool expected = opt && owned && level <= 60 &&
                            ((arrow && selected == 12654 && level >= 54) ||
                             (bullet && selected == 13377 && level >= 56));
                        assert(PremiumEligible(a,selected,owned,level,opt) == expected);
                        ++checks;
                    }
    }
    for (unsigned target : {RaidPremiumTarget,RaidStandardTarget})
        for (unsigned owned = 0; owned <= target + 5; ++owned)
            for (unsigned slot : {0u,1u,99u,199u,200u,201u,1000u})
                for (unsigned limit : {0u,100u,200u})
                {
                    unsigned expected = 0;
                    while (owned + expected < target && slot + expected < limit)
                        ++expected;
                    assert(RaidSlotShortfall(owned,target,slot,limit) == expected);
                    ++checks;
                }
    unsigned premium=0, standard=0, slots=0;
    while (premium < RaidPremiumTarget)
    {
        premium += RaidSlotShortfall(premium,RaidPremiumTarget,0,200);
        ++slots;
    }
    while (standard < RaidStandardTarget)
    {
        standard += RaidSlotShortfall(standard,RaidStandardTarget,0,200);
        ++slots;
    }
    assert(premium == 600 && standard == 2200 && slots == 14);
    ++checks;
    std::cout << checks << " raid ammo policy checks passed\n";
}
