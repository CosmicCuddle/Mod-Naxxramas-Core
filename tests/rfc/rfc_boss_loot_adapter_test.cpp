#include "RfcBossLootAdapter.h"
#include <cassert>
#include <iostream>
#include <map>

using namespace Naxxramas::Rfc;

int main()
{
    std::map<unsigned,unsigned> const quality = {
        {102000,3},{102001,3},{102002,3},{102003,2},{102004,2},{102005,2},
        {14145,2},{102006,3},{102007,3},{102008,3},{14148,3},{14149,2},{102009,3},{102010,2},{102011,2},
        {14150,2},{14147,2},{14151,2},{102012,3},{102013,3},{102014,2},{102015,2},
        {102016,3},{102017,3},{102018,3},{102019,2},{102020,2},{102021,2},{102022,3},{102023,3},{102024,3}
    };
    unsigned cases = 0;
    for (unsigned boss = 11517; boss <= 11520; ++boss)
    {
        for (unsigned mask = 0; mask < 32; ++mask)
        {
            unsigned calls = 0, draws = 0, groups = 0;
            auto item = [&](unsigned id, unsigned q) { ++calls; return quality.at(id) == q; };
            auto group = [&](unsigned g, auto const& rows) { ++groups; return g == 1 && rows.size() == 3; };
            auto draw = [&](unsigned max) { ++draws; assert(max == 100 || max == 4); return max == 4 ? 1u : 0u; };
            auto offer = BuildBossOffer({bool(mask&1),bool(mask&2)},
                {mask&4 ? 389u : 1u,boss,mask&8 ? boss : boss+1,static_cast<std::uint16_t>(mask&16 ? 1 : 2)}, item,group,draw);
            assert(bool(offer) == (mask == 31));
            if (offer)
            {
                assert(calls == BossPool(boss).size && draws == 2 && !offer->secondary);
                bool const replaces = boss == 11518 || boss == 11520;
                assert(offer->replacedGroup == unsigned(replaces) && groups == unsigned(replaces));
                if (replaces)
                {
                    auto const& r = offer->expectedGroup;
                    assert(r.size()==3);
                    if (boss==11518) assert(r[0].itemId==14147 && r[0].chance==40 && r[1].itemId==14150 && r[1].chance==40 && r[2].itemId==14151 && r[2].chance==20);
                    else assert(r[0].itemId==14145 && r[0].chance==20 && r[1].itemId==14148 && r[1].chance==40 && r[2].itemId==14149 && r[2].chance==40);
                }
            }
            else assert(!calls && !draws && !groups);
            ++cases;
        }
        auto pool = BossPool(boss);
        for (std::size_t i = 0; i < pool.size; ++i)
        {
            unsigned draws = 0;
            auto item = [&](unsigned id, unsigned q) { return id != pool.entries[i].item && quality.at(id)==q; };
            auto group = [](unsigned, auto const&) { return true; };
            auto draw = [&](unsigned) { ++draws; return 0u; };
            assert(!BuildBossOffer({true,true},{389,boss,boss,1},item,group,draw) && !draws);
            ++cases;
        }
        unsigned draws = 0;
        auto item = [&](unsigned id, unsigned q) { return quality.at(id)==q; };
        auto group = [](unsigned, auto const&) { return false; };
        auto draw = [&](unsigned) { ++draws; return 0u; };
        auto offer = BuildBossOffer({true,true},{389,boss,boss,1},item,group,draw);
        if (boss==11518 || boss==11520) assert(!offer && !draws);
        else assert(offer && draws==3 && offer->primary!=offer->secondary && offer->secondary && !offer->replacedGroup);
        ++cases;
    }
    auto neverItem = [](unsigned,unsigned) { assert(false); return false; };
    auto neverGroup = [](unsigned,auto const&) { assert(false); return false; };
    auto neverDraw = [](unsigned) { assert(false); return 0u; };
    assert(!BuildBossOffer({}, {389,11517,11517,1}, neverItem,neverGroup,neverDraw)); ++cases;
    assert(!BuildBossOffer({true,true},{389,11318,11318,1},neverItem,neverGroup,neverDraw)); ++cases;
    std::cout << "RFC_BOSS_ADAPTER_PASS cases=" << cases << '\n';
}
