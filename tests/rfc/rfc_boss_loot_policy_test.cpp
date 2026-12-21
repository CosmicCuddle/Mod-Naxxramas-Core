#include "RfcBossLootPolicy.h"
#include <cassert>
#include <iostream>
#include <map>
#include <vector>

using namespace Naxxramas::Rfc;

struct Draws
{
    std::vector<unsigned> values;
    std::vector<unsigned> bounds;
    std::size_t pos = 0;
    unsigned operator()(unsigned max)
    {
        assert(pos < values.size());
        assert(max == bounds[pos]);
        return values[pos++];
    }
};

int main()
{
    // Independent approved primary and secondary membership expectations.
    using Weights = std::map<std::uint32_t,unsigned>;
    struct Expected { std::uint32_t boss; Weights primary; Weights secondary; };
    std::vector<Expected> const expected = {
        {11517,{{102000,15},{102001,15},{102002,15},{102003,20},{102004,15},{102005,20}},{{102003,20},{102004,15},{102005,20}}},
        {11518,{{14150,18},{14147,17},{14151,12},{102012,13},{102013,14},{102014,14},{102015,12}},{{102014,14},{102015,12}}},
        {11519,{{102016,10},{102017,10},{102018,20},{102019,18},{102020,17},{102021,19},{102022,2},{102023,2},{102024,2}},{{102019,18},{102020,17},{102021,19}}},
        {11520,{{14145,10},{102006,8},{102007,8},{102008,8},{14148,12},{14149,12},{102009,12},{102010,15},{102011,15}},{{102010,15},{102011,15}}}
    };
    unsigned primaryCases = 0, secondaryCases = 0, failureCases = 0;
    for (auto const& e : expected)
    {
        Weights observed;
        for (unsigned p = 0; p < 100; ++p)
        {
            std::uint32_t primary = 0;
            for (unsigned g = 1; g < 4; ++g)
            {
                Draws d{{p,g},{100,4}};
                auto plan = SelectBossLoot(e.boss,d);
                assert(plan && !plan->secondary && d.pos == 2);
                if (g == 1) { primary = plan->primary; ++observed[primary]; }
                assert(plan->primary == primary);
                ++primaryCases;
            }
            Weights wanted = e.secondary;
            wanted.erase(primary);
            unsigned total = 0;
            for (auto const& entry : wanted) total += entry.second;
            Weights actual;
            for (unsigned t = 0; t < total; ++t)
            {
                Draws d{{p,0,t},{100,4,total}};
                auto plan = SelectBossLoot(e.boss,d);
                assert(plan && plan->primary == primary && plan->secondary != primary && d.pos == 3);
                ++actual[plan->secondary];
                ++secondaryCases;
            }
            assert(actual == wanted);
            Draws invalid{{p,0,total},{100,4,total}};
            assert(!SelectBossLoot(e.boss,invalid));
            ++failureCases;
        }
        assert(observed == e.primary);
        Draws badPrimary{{100},{100}};
        assert(!SelectBossLoot(e.boss,badPrimary) && badPrimary.pos == 1);
        Draws badGate{{0,4},{100,4}};
        assert(!SelectBossLoot(e.boss,badGate) && badGate.pos == 2);
        failureCases += 2;
    }
    Draws unexpected{{},{}};
    assert(!SelectBossLoot(0,unexpected) && unexpected.pos == 0);
    assert(!SelectBossLoot(11318,unexpected) && unexpected.pos == 0);
    failureCases += 2;
    std::cout << "RFC_BOSS_POLICY_PASS primary_gate_cases=" << primaryCases
              << " secondary_ticket_cases=" << secondaryCases
              << " rejected_cases=" << failureCases << '\n';
}
