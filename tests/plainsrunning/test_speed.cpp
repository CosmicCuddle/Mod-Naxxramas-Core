#include "PlainsrunningSpeed.h"
#include <cmath>
#include <iostream>
#include <stdexcept>
using namespace Plainsrunning;
unsigned checks=0;
void check(bool good, char const* message) { if (!good) throw std::runtime_error(message); ++checks; }
void rate(float actual, float expected, char const* message) { check(std::fabs(actual-expected)<0.00001f,message); }
int main()
{
    check(SelectRank(false,true,true,true)==Rank::None,"disabled");
    check(SelectRank(true,false,true,true)==Rank::None,"other race");
    check(SelectRank(true,true,false,false)==Rank::None,"unknown");
    check(SelectRank(true,true,true,false)==Rank::Basic,"basic");
    check(SelectRank(true,true,true,true)==Rank::Greater,"higher only");
    check(SelectRank(true,true,false,true)==Rank::Greater,"greater alone");
    for (uint32_t form : {0u,3u,17u,18u,19u})
    {
        check(SelectFormRank(Rank::Basic,form)==Rank::Basic,"basic permitted form");
        check(SelectFormRank(Rank::Greater,form)==Rank::Greater,"greater permitted form");
        check(SelectFormRank(Rank::None,form)==Rank::None,"no learned rank");
    }
    check(SelectFormRank(Rank::Greater,1)==Rank::Basic,"cat greater downgrades");
    check(SelectFormRank(Rank::Basic,1)==Rank::Basic,"cat basic");
    check(SelectFormRank(Rank::None,1)==Rank::None,"cat unlearned");
    for (uint32_t form : {2u,4u,27u,29u,31u,99u})
        check(SelectFormRank(Rank::Greater,form)==Rank::None,"blocked form");
    rate(ComposeRunRate(1.4f,SelectFormRank(Rank::Basic,3),true,30),1.4f,"travel basic native floor");
    check(SelectFormRank(Rank::Greater,16)==Rank::Basic,"wolf restricted");
    rate(ComposeRunRate(1.4f,Rank::Basic,true,30,false,16),1.55f,"wolf additive");
    rate(ComposeRunRate(1.3f,Rank::Basic,true,30,false,1),1.45f,"cat additive");
    for (uint32_t form : {5u,8u})
    {
        check(IsBasicOnlyForm(form),"bear restricted profile");
        check(SelectFormRank(Rank::None,form)==Rank::None,"bear unlearned");
        check(SelectFormRank(Rank::Basic,form)==Rank::Basic,"bear basic");
        check(SelectFormRank(Rank::Greater,form)==Rank::Basic,"bear greater downgrades");
        rate(ComposeRunRate(1.0f,SelectFormRank(Rank::Greater,form),true,120,false,form),1.15f,"bear basic cap");
        rate(ComposeRunRate(1.25f,Rank::Basic,true,30,false,form),1.25f,"bear stronger native speed preserved");
        check(DisplayStacks(SelectFormRank(Rank::Greater,form),30)==5,"bear basic display");
    }
    check(IsSwiftTravel(Rank::Greater,3),"swift travel profile");
    check(!IsSwiftTravel(Rank::Basic,3),"basic travel ordinary profile");
    check(!IsSwiftTravel(Rank::Greater,0),"normal greater ordinary profile");
    rate(ComposeRunRate(1.4f,Rank::Greater,true,0,true),1.4f,"travel greater starts native");
    rate(ComposeRunRate(1.4f,Rank::Greater,true,8,true),1.44f,"travel greater first step");
    rate(ComposeRunRate(1.4f,Rank::Greater,true,40,true),1.6f,"travel greater nonstacked cap");
    rate(ComposeRunRate(1.4f,Rank::Greater,true,120,true),1.6f,"travel clamps excess momentum");
    rate(ComposeRunRate(1.7f,Rank::Greater,true,40,true),1.7f,"independent stronger native speed");
    rate(ComposeRunRate(1.4f,Rank::Greater,false,40,true),1.4f,"travel ineligible native only");
    rate(ComposeRunRate(1.4f,Rank::Basic,true,30,true),1.4f,"basic cannot use swift profile");
    rate(ComposeRunRate(1.0f,SelectFormRank(Rank::Greater,1),true,120),1.15f,"cat effective basic cap");
    rate(ComposeRunRate(1.3f,SelectFormRank(Rank::Greater,1),true,120),1.3f,"cat native talent preserved");
    rate(ComposeRunRate(1.0f,Rank::Basic,true,1),1.005f,"fractional");
    rate(ComposeRunRate(1.0f,Rank::Basic,true,30),1.15f,"basic cap");
    rate(ComposeRunRate(1.0f,Rank::Greater,true,120),1.6f,"greater cap");
    rate(ComposeRunRate(1.25f,Rank::Basic,true,30),1.25f,"larger native preserved");
    rate(ComposeRunRate(1.25f,Rank::Greater,true,120),1.6f,"not additive or multiplicative");
    rate(ComposeRunRate(1.7f,Rank::Greater,true,120),1.7f,"sprint preserved");
    rate(ComposeRunRate(1.0f,Rank::Basic,true,UINT32_MAX),1.15f,"cap invalid amount");
    rate(ComposeRunRate(1.0f,Rank::Greater,true,UINT32_MAX),1.6f,"greater cap invalid amount");
    rate(ComposeRunRate(1.2f,Rank::Greater,false,120),1.2f,"disallowed state");
    rate(ComposeRunRate(1.2f,Rank::None,true,120),1.2f,"no rank");
    rate(ComposeRunRate(0.8f,Rank::Basic,true,0),0.8f,"zero bonus unchanged");
    // Illustrative native downstream 50% slow applied after composition.
    rate(ComposeRunRate(1.0f,Rank::Greater,true,120)*0.5f,0.8f,"downstream slow");
    Momentum m;
    m.Advance(Rank::Basic,Activity::Running,4000);
    rate(ComposeRunRate(1.0f,Rank::Basic,true,m.BonusHalfPoints()),1.005f,"model connection");
    m.Advance(Rank::Basic,Activity::Reset,0);
    rate(ComposeRunRate(1.0f,Rank::Basic,true,m.BonusHalfPoints()),1.0f,"model reset");
    // Exhaustive display boundaries for every reachable half-point value.
    for (Rank rank : {Rank::Basic, Rank::Greater, Rank::None})
        for (bool swift : {false, true})
        {
            uint32_t cap = rank == Rank::Basic ? 30u : rank == Rank::Greater ? (swift ? 40u : 120u) : 0u;
            uint32_t maxStacks = rank == Rank::Basic ? 5u : rank == Rank::Greater ? (swift ? 5u : 15u) : 0u;
            uint32_t prev = 0;
            for (uint32_t p = 0; p <= cap; ++p)
            {
                auto stacks = DisplayStacks(rank, p, swift);
                check(stacks >= prev && stacks <= maxStacks, "display monotonic and bounded");
                check((stacks == 0) == (p == 0), "display active iff momentum");
                check((stacks == maxStacks) == (p == cap), "final stack only at cap");
                if (p && rank != Rank::None)
                    check(stacks == std::max(1u, p / (rank == Rank::Basic ? 6u : 8u)), "display threshold");
                prev = stacks;
            }
            check(DisplayStacks(rank, UINT32_MAX, swift) == maxStacks, "display clamps excessive points");
        }
    check(DisplayStacks(SelectFormRank(Rank::Greater, 1), 30)==5, "cat uses basic display");
    std::cout << checks << " checks passed\n";
}
