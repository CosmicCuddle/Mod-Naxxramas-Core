#include "PlainsrunningMomentum.h"
#include <iostream>
#include <limits>
#include <stdexcept>
using namespace Plainsrunning;
unsigned checks = 0;
void expect(Momentum const& m, unsigned value, char const* name)
{
    if (m.BonusHalfPoints() != value) throw std::runtime_error(name);
    ++checks;
}
void test(Rank rank)
{
    auto r=GetRules(rank); Momentum m;
    m.Advance(rank, Activity::Running, r.interval-1); expect(m,0,"before first step");
    m.Advance(rank, Activity::Running,1); expect(m,r.gain,"first step");
    m.Advance(rank, Activity::Running,(r.cap/r.gain-2)*r.interval); expect(m,r.cap-r.gain,"before cap");
    m.Advance(rank, Activity::Running,r.interval); expect(m,r.cap,"cap");
    m.Advance(rank, Activity::Running,UINT32_MAX); expect(m,r.cap,"saturation");
    m.Advance(rank, Activity::Stationary,r.grace); expect(m,r.cap,"grace");
    m.Advance(rank, Activity::Stationary,999); expect(m,r.cap-1,"before decay");
    m.Advance(rank, Activity::Stationary,1); expect(m,r.cap-r.decay,"first decay");
    m.Advance(rank, Activity::Stationary,(r.cap/r.decay-1)*1000); expect(m,0,"zero");
    m.Advance(rank, Activity::Stationary,UINT32_MAX); expect(m,0,"long stop");
    m.Advance(rank, Activity::Running,r.interval); expect(m,r.gain,"resume");
    m.Advance(rank, Activity::Reset,0); expect(m,0,"hard reset even zero elapsed");
    m.Advance(rank, Activity::Running,r.cap/r.gain*r.interval); expect(m,r.cap,"regain");
    m.Advance(rank, Activity::Stationary,r.grace+1000); expect(m,r.cap-r.decay,"partial decay");
    m.Advance(rank, Activity::Running,r.interval); expect(m,std::min(r.cap,r.cap-r.decay+r.gain),"resume remaining");
    m.Advance(rank, Activity::Stationary,r.grace); expect(m,std::min(r.cap,r.cap-r.decay+r.gain),"renew grace");
    m.Advance(rank, Activity::Running,1); expect(m,std::min(r.cap,r.cap-r.decay+r.gain),"tap no gain");
    m.Advance(rank, Activity::Stationary,1000); expect(m,(rank==Rank::Greater ? r.cap : r.cap-2*r.decay+r.gain),"rank-specific grace reset");
    m.Advance(rank, Activity::Running,r.interval-1); m.Advance(rank, Activity::Stationary,1);
    m.Advance(rank, Activity::Running,1); expect(m,(rank==Rank::Greater ? r.cap : r.cap-2*r.decay+r.gain),"no partial gain across stops");
    Momentum a,b; a.Advance(rank,Activity::Running,123456);
    for(unsigned i=0;i<123456;++i) b.Advance(rank,Activity::Running,1);
    expect(b,a.BonusHalfPoints(),"partitioned running");
    a.Advance(rank,Activity::Stationary,r.grace+3456);
    for(unsigned i=0;i<r.grace+3456;++i) b.Advance(rank,Activity::Stationary,1);
    expect(b,a.BonusHalfPoints(),"partitioned decay");
    m.Advance(Rank::None,Activity::Running,UINT32_MAX); expect(m,0,"ineligible rank");
}
int main()
{
    test(Rank::Basic); test(Rank::Greater);
    Momentum m; m.Advance(Rank::Basic,Activity::Running,120000); expect(m,30,"basic cap");
    m.Advance(Rank::Greater,Activity::Running,5000); expect(m,4,"upgrade clears momentum");
    m.Advance(Rank::Basic,Activity::Running,0); expect(m,0,"downgrade clears momentum");
    Momentum flee; flee.Advance(Rank::Greater,Activity::Running,100000);
    expect(flee,80,"greater before combat");
    flee.Advance(Rank::Greater,Activity::RunningInCombat,60000);
    expect(flee,80,"greater fleeing holds speed");
    flee.Advance(Rank::Greater,Activity::Stationary,11000);
    expect(flee,78,"combat stationary decay");
    flee.Advance(Rank::Greater,Activity::RunningInCombat,5000);
    expect(flee,78,"no combat acceleration");
    flee.Advance(Rank::Greater,Activity::Running,4999);
    expect(flee,78,"no banked gain");
    flee.Advance(Rank::Greater,Activity::Running,1);
    expect(flee,82,"resume acceleration");
    Momentum bands; bands.Advance(Rank::Greater,Activity::Running,150000);
    bands.Advance(Rank::Greater,Activity::Stationary,20000); expect(bands,100,"first band");
    bands.Advance(Rank::Greater,Activity::Stationary,5000); expect(bands,80,"second band");
    bands.Advance(Rank::Greater,Activity::Stationary,2500); expect(bands,60,"third band");
    bands.Advance(Rank::Greater,Activity::Stationary,2188); expect(bands,0,"progressive zero");
    Momentum basic; basic.Advance(Rank::Basic,Activity::Running,120000);
    basic.Advance(Rank::Basic,Activity::RunningInCombat,1000); expect(basic,28,"basic combat immediate decay");
    basic.Advance(Rank::Basic,Activity::RunningInCombat,9000); expect(basic,10,"basic combat first band");
    basic.Advance(Rank::Basic,Activity::RunningInCombat,2500); expect(basic,0,"basic combat zero");
    basic.Advance(Rank::Basic,Activity::RunningInCombat,120000); expect(basic,0,"basic cannot build in combat");
    basic.Advance(Rank::Basic,Activity::Running,120000);
    basic.Advance(Rank::Basic,Activity::Stationary,5000); expect(basic,30,"basic stationary grace");
    basic.Advance(Rank::Basic,Activity::Stationary,10000); expect(basic,10,"basic stationary first band");
    basic.Advance(Rank::Basic,Activity::Stationary,2500); expect(basic,0,"basic stationary zero");
    std::cout << checks << " checks passed\n";
}
