#include "../../src/Racials/Tauren/PlainsrunningAncestralRitual.h"
#include <cassert>
#include <iostream>
#include <limits>
#include <vector>
using namespace Plainsrunning::AncestralRitual;

int main()
{
    unsigned count=0;
    auto check=[&](bool ok){ ++count; assert(ok); };
    check(Events.front().time==0 && Events.back().time==102000);
    for (std::size_t i=1;i<Events.size();++i)
        check(Events[i].time>Events[i-1].time);
    check(Events[11].stage==Stage::BlessingTahok && Events[11].time==75000);
    check(Events[12].stage==Stage::BlessingKahan && Events[12].time==79000);
    check(Events[13].stage==Stage::BlessingMahala && Events[13].time==83000);
    check(Events[14].stage==Stage::Farewell && Events[14].time==87000);
    for (auto c : {Calling::Warrior,Calling::Hunter,Calling::Shaman,Calling::Druid})
    {
        auto name=std::string(ClassName(c));
        check(!name.empty());
        check(Speech(Stage::Beseech,c,"Test")=="I beseech your guidance and blessing, for this young "+name+".");
        check(Speech(Stage::Kahan,c,"Test").find("Ah, a young "+name+".")==0);
        check(Speech(Stage::Kahan,c,"Test").find(Advice(c))!=std::string::npos);
        check(Speech(Stage::BlessingTahok,c,"Test")=="Take my blessing for your journey.");
        check(Speech(Stage::BlessingKahan,c,"Test")=="You have my blessing for this rite.");
        check(Speech(Stage::BlessingMahala,c,"Test")=="May the path of the Shu'halo prove you worthy.");
        check(Speech(Stage::Conclusion,c,"Test").find("complete, Test.")!=std::string::npos);
        check(Speech(Stage::Conclusion,c,"Test").find("May the Earth Mother guide your path.")!=std::string::npos);
        for (auto event:Events)
        {
            auto s=Speech(event.stage,c,"Test");
            check(s.empty()==(event.stage==Stage::Complete));
            check(s.find("hooves")==std::string::npos && s.find("wisdom")==std::string::npos);
            check(s.find("$C")==std::string::npos && s.find("$N")==std::string::npos);
        }
    }
    Timeline t;
    std::vector<Stage> emitted;
    auto emit=[&](Stage s){ emitted.push_back(s); return true; };
    check(!t.Start(false,emit));
    check(emitted.empty());
    check(t.Start(true,emit));
    check(!t.Start(true,emit));
    for (std::size_t i=1;i<Events.size();++i)
    {
        auto delay=Events[i].time-Events[i-1].time;
        check(!t.Advance(delay-1,true,emit));
        check(emitted.size()==i);
        check(t.Advance(1,true,emit)==(i==Events.size()-1));
        check(emitted.back()==Events[i].stage);
    }
    check(!t.Active());
    check(!t.Advance(90000,true,emit));
    // No catch-up or early completion under a long world-update delay.
    emitted.clear();
    check(t.Start(true,emit));
    check(!t.Advance(std::numeric_limits<uint32_t>::max(),true,emit));
    check(emitted.size()==2 && t.Active());
    t.Cancel();
    check(!t.Active());
    // Eligibility loss and failed adapter operations at every event boundary.
    for (std::size_t stop=0;stop<Events.size();++stop)
    {
        Timeline a,b;
        auto good=[](Stage){ return true; };
        auto fail=[&](Stage s){ return s!=Events[stop].stage; };
        check(a.Start(true,fail)==(stop!=0));
        check(b.Start(true,good));
        for (std::size_t i=1;i<stop;++i)
        {
            auto d=Events[i].time-Events[i-1].time;
            check(!a.Advance(d,true,fail));
            check(!b.Advance(d,true,good));
        }
        if (stop)
        {
            auto d=Events[stop].time-Events[stop-1].time;
            check(!a.Advance(d,true,fail));
            check(!b.Advance(d,false,good));
        }
        else check(!b.Advance(0,false,good));
        check(!a.Active() && !b.Active());
        check(!a.Advance(90000,true,good) && !b.Advance(90000,true,good));
        check(a.Start(true,good) && b.Start(true,good));
        a.Cancel();
        check(!a.Active() && b.Active());
    }
    std::cout<<count<<" checks passed\n";
}
