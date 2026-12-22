#include "RfcOrdinaryRarePolicy.h"
#include "CreatureDeathLootPlan.h"
#include <cassert>
#include <iostream>
#include <limits>

int main()
{
    using namespace Naxxramas::Rfc;
    using namespace Acore::LootPolicy;
    unsigned counts[4]{};
    for (unsigned ticket = 0; ticket < 1000; ++ticket)
    {
        auto id = SelectOrdinaryRare(ticket);
        assert(id == 0 || (id >= 102040 && id <= 102042));
        ++counts[id ? id - 102040 : 3];
    }
    assert(counts[0] == 1 && counts[1] == 1 && counts[2] == 1 && counts[3] == 997);
    assert(SelectOrdinaryRare(1000) == 0);
    assert(SelectOrdinaryRare(std::numeric_limits<unsigned>::max()) == 0);
    for (unsigned id = 0; id <= 12000; ++id)
        assert(IsOrdinaryRfcEntry(id) == (id >= 11318 && id <= 11324));

    auto item = [](std::uint32_t) { return true; };
    auto group = [](auto, auto const&) { return true; };
    auto rows = [](auto const&) { return true; };
    CreatureDeathLootPlan ordinary;
    ordinary.fixedRateRows = {{102035,2}};
    ordinary.ordinaryRare = 102040;
    assert(ValidateCreatureDeathFixedRates({ordinary},item,rows));
    assert(!ValidateCreatureDeathLootPlan({ordinary},item,group));
    ordinary.fixedRateRows.clear();
    assert(!ValidateCreatureDeathFixedRates({ordinary},item,rows));
    CreatureDeathLootPlan boss{102000,0,0,{}};
    assert(ValidateCreatureDeathLootPlan({boss},item,group));
    boss.ordinaryRare = 102040;
    assert(!ValidateCreatureDeathLootPlan({boss},item,group));
    assert(!ValidateCreatureDeathFixedRates({boss},item,rows));
    std::cout << "RFC_ORDINARY_RARE_POLICY_PASS tickets=1000 winners=3 empty=997 entry_cases=12001; native delivery not tested\n";
}
