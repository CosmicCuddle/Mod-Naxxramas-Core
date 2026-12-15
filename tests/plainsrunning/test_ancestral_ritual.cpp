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
    check(Events.size()==24 && Events.front().stage==Stage::Preparation && Events.back().stage==Stage::Complete);
    check(Events[7].stage==Stage::TurnToAncestors && Events[8].stage==Stage::Beseech);
    check(Events[9].stage==Stage::SummonTahok && Events[10].stage==Stage::SummonKahan && Events[11].stage==Stage::SummonMahala);
    check(Events[15].stage==Stage::BlessingTahok && Events[16].stage==Stage::BlessingKahan && Events[17].stage==Stage::BlessingMahala);
    check(Events[18].stage==Stage::Farewell && Events[19].stage==Stage::DepartTahok && Events[20].stage==Stage::DepartKahan && Events[21].stage==Stage::DepartMahala);
    check(SpeechGapMs==500 && ArrivalMs==3000 && DepartureMs==2000);
    check(EstimatedBubbleMs("short")==6000);
    check(EstimatedBubbleMs(std::string(200,'x'))>EstimatedBubbleMs("short"));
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
            bool silent=event.stage==Stage::Complete || event.stage==Stage::TurnToAncestors ||
                (event.stage>=Stage::SummonTahok && event.stage<=Stage::SummonMahala) ||
                (event.stage>=Stage::DepartTahok && event.stage<=Stage::DepartMahala);
            check(s.empty()==silent);
            if (!s.empty()) check(DelayAfter(event.stage,c,"Test")==EstimatedBubbleMs(s)+500);
            if (event.stage>=Stage::SummonTahok && event.stage<=Stage::SummonMahala) check(DelayAfter(event.stage,c,"Test")==3000);
            if (event.stage>=Stage::DepartTahok && event.stage<=Stage::DepartMahala) check(DelayAfter(event.stage,c,"Test")==2000);
            check(s.find("hooves")==std::string::npos && s.find("wisdom")==std::string::npos);
            check(s.find("$C")==std::string::npos && s.find("$N")==std::string::npos);
        }
    }
    auto delayAfter=[](std::size_t i){ return DelayAfter(Events[i].stage,Calling::Warrior,"Test"); };
    Timeline t;
    std::vector<Stage> emitted;
    auto emit=[&](Stage s){ emitted.push_back(s); return true; };
    check(!t.Start(false,Calling::Warrior,"Test",emit));
    check(emitted.empty());
    check(t.Start(true,Calling::Warrior,"Test",emit));
    check(!t.Start(true,Calling::Warrior,"Test",emit));
    for (std::size_t i=1;i<Events.size();++i)
    {
        auto delay=delayAfter(i-1);
        check(!t.Advance(delay-1,true,emit));
        check(emitted.size()==i);
        check(t.Advance(1,true,emit)==(i==Events.size()-1));
        check(emitted.back()==Events[i].stage);
    }
    check(!t.Active());
    check(!t.Advance(90000,true,emit));
    // No catch-up or early completion under a long world-update delay.
    emitted.clear();
    check(t.Start(true,Calling::Warrior,"Test",emit));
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
        check(a.Start(true,Calling::Warrior,"Test",fail)==(stop!=0));
        check(b.Start(true,Calling::Warrior,"Test",good));
        for (std::size_t i=1;i<stop;++i)
        {
            auto d=delayAfter(i-1);
            check(!a.Advance(d,true,fail));
            check(!b.Advance(d,true,good));
        }
        if (stop)
        {
            auto d=delayAfter(stop-1);
            check(!a.Advance(d,true,fail));
            check(!b.Advance(d,false,good));
        }
        else check(!b.Advance(0,false,good));
        check(!a.Active() && !b.Active());
        check(!a.Advance(90000,true,good) && !b.Advance(90000,true,good));
        check(a.Start(true,Calling::Warrior,"Test",good) && b.Start(true,Calling::Warrior,"Test",good));
        a.Cancel();
        check(!a.Active() && b.Active());
    }
    std::cout<<count<<" checks passed\n";
}
