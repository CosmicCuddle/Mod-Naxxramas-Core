#include "PlainsrunningCeremony.h"
#include <cassert>
#include <iostream>
#include <limits>
#include <vector>
using namespace Plainsrunning;

int main()
{
    unsigned n = 0;
    auto check = [&](bool v) { ++n; assert(v); };
    Ceremony a,b;
    std::vector<std::size_t> av,bv;
    auto ae = [&](std::size_t i) { av.push_back(i); };
    auto be = [&](std::size_t i) { bv.push_back(i); };
    check(CeremonyTimes == std::array<uint32_t,5>{0,5000,10000,18000,22000});
    check(!a.Start(false,ae));
    check(av.empty());
    check(a.Start(true,ae));
    check(!a.Start(true,ae));
    check(av == std::vector<std::size_t>{0});
    check(!a.Advance(4999,true,ae));
    check(av.size()==1);
    check(!a.Advance(1,true,ae));
    check(av.size()==2);
    check(b.Start(true,be));
    check(!a.Advance(12999,true,ae));
    check(av.size()==3);
    check(!b.Advance(10000,true,be));
    check(bv.size()==3);
    check(!a.Advance(1,true,ae));
    check(av.size()==4);
    check(!a.Advance(3999,true,ae));
    check(a.Advance(1,true,ae));
    check(av.size()==5);
    check(!a.Active());
    check(!a.Advance(22000,true,ae));
    check(av.size()==5);
    check(b.Active());
    check(!b.Advance(12000,false,be));
    check(bv.size()==3);
    check(!b.Active());
    check(b.Start(true,be));
    check(b.Advance(std::numeric_limits<uint32_t>::max(),true,be));
    check(bv.size()==8);
    for (std::size_t i=0;i<CeremonyTimes.size();++i)
        check(bv[3+i]==i);
    // Cancellation immediately before each possible stage never grants credit.
    for (auto time : CeremonyTimes)
    {
        Ceremony c;
        std::vector<std::size_t> v;
        auto emit = [&](std::size_t i) { v.push_back(i); };
        check(c.Start(true,emit));
        if (time)
            check(!c.Advance(time-1,true,emit));
        auto const before=v.size();
        check(!c.Advance(1,false,emit));
        check(v.size()==before);
        check(!c.Active());
        check(c.Start(true,emit));
        c.Cancel();
        check(!c.Advance(22000,true,emit));
    }
    std::cout << n << " checks passed\n";
}
