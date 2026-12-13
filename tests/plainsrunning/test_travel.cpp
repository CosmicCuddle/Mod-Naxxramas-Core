#include "PlainsrunningTravel.h"
#include <iostream>
#include <stdexcept>
#include <limits>
using namespace Plainsrunning;
unsigned checks = 0;
void check(bool ok, char const* name) { if (!ok) throw std::runtime_error(name); ++checks; }
void tick(Travel& t, TravelSample& s, unsigned n, float distance = 0) { for (unsigned i=0; i<n; ++i) {s.x += distance; t.Advance(s,250);} }
int main() {
    Travel t; TravelSample s; s.rank=Rank::Basic; s.eligible=true; s.groundIntent=true;
    t.Advance(s,0); tick(t,s,16); check(t.BonusHalfPoints()==0,"running in place");
    tick(t,s,16,1); check(t.BonusHalfPoints()==1,"actual ground movement");
    tick(t,s,16*29,1); check(t.BonusHalfPoints()==30,"basic cap");
    s.airborne=true; tick(t,s,24,1); check(t.BonusHalfPoints()==30,"jump holds momentum");
    s.airborne=false; s.groundIntent=false; tick(t,s,20); check(t.BonusHalfPoints()==30,"stationary grace");
    tick(t,s,4); check(t.BonusHalfPoints()==28,"stationary decay");
    s.groundIntent=false; tick(t,s,4,1); check(t.BonusHalfPoints()==26,"external movement decays");
    s.groundIntent=true; tick(t,s,16,1); check(t.BonusHalfPoints()==27,"resume remaining");
    s.map=1; t.Advance(s,250); check(t.BonusHalfPoints()==0,"map reset");
    tick(t,s,16,1); check(t.BonusHalfPoints()==1,"regain");
    s.eligible=false; t.Advance(s,0); check(t.BonusHalfPoints()==0,"ineligible reset");
    s.eligible=true; t.Advance(s,0); tick(t,s,16,1); check(t.BonusHalfPoints()==1,"regain after reset");
    s.x+=1000; t.Advance(s,250); check(t.BonusHalfPoints()==0,"discontinuity reset");
    tick(t,s,16,1); check(t.BonusHalfPoints()==1,"regain after discontinuity");
    t.Advance(s,3000); check(t.BonusHalfPoints()==0,"stale update reset");
    t.Advance(s,0); tick(t,s,16,1); check(t.BonusHalfPoints()==1,"regain after stale");
    s.rank=Rank::Greater; t.Advance(s,0); check(t.BonusHalfPoints()==0,"rank reset");
    tick(t,s,20,1); check(t.BonusHalfPoints()==4,"greater step");
    s.x=std::numeric_limits<float>::quiet_NaN(); t.Advance(s,0); check(t.BonusHalfPoints()==0,"non-finite reset");
    // External displacement without active running cannot renew grace.
    Travel carrier; TravelSample a; a.rank=Rank::Greater; a.eligible=true; a.groundIntent=true;
    carrier.Advance(a,0); tick(carrier,a,600,1); check(carrier.BonusHalfPoints()==120,"greater cap before external movement");
    a.groundIntent=false; tick(carrier,a,40,5); check(carrier.BonusHalfPoints()==120,"stationary carrier 10s grace");
    tick(carrier,a,40,5); check(carrier.BonusHalfPoints()==100,"stationary carrier 20s 50 percent");
    tick(carrier,a,20,5); check(carrier.BonusHalfPoints()==80,"stationary carrier 25s 40 percent");
    tick(carrier,a,20,5); check(carrier.BonusHalfPoints()==0,"stationary carrier 30s zero");
    a.groundIntent=true; a.x+=100; carrier.Advance(a,250); check(carrier.BonusHalfPoints()==0,"discontinuous running sample gives no gain");
    tick(carrier,a,19,1); check(carrier.BonusHalfPoints()==0,"no premature gain after exit");
    tick(carrier,a,1,1); check(carrier.BonusHalfPoints()==4,"normal gain after exit");
    Travel shortStop; a.groundIntent=true; shortStop.Advance(a,0); tick(shortStop,a,19,1);
    a.groundIntent=false; a.x+=1; shortStop.Advance(a,100);
    a.groundIntent=true; a.x+=1; shortStop.Advance(a,150);
    check(shortStop.BonusHalfPoints()==0,"subsample stop cannot complete running interval");
    tick(shortStop,a,20,1); check(shortStop.BonusHalfPoints()==4,"gain resumes after short stop");
    Travel sparse; TravelSample b; b.rank=Rank::Basic; b.eligible=true; b.groundIntent=true;
    sparse.Advance(b,0);
    // Alternating empty 250 ms windows and 500 ms position packet updates.
    for (unsigned i=0;i<8;++i) { tick(sparse,b,1); tick(sparse,b,1,3.5f); }
    check(sparse.BonusHalfPoints()==1,"sparse position updates accumulate");
    tick(sparse,b,40);
    check(sparse.BonusHalfPoints()==0,"stale forward intent cannot grant momentum");
    for (unsigned i=0;i<8;++i) { tick(sparse,b,1); tick(sparse,b,1,3.5f); }
    check(sparse.BonusHalfPoints()==1,"sparse movement resumes");
    tick(sparse,b,1); b.groundIntent=false; tick(sparse,b,1);
    b.groundIntent=true;
    for (unsigned i=0;i<7;++i) { tick(sparse,b,1); tick(sparse,b,1,3.5f); }
    check(sparse.BonusHalfPoints()==1,"explicit stop resets partial gain");
    tick(sparse,b,1); tick(sparse,b,1,3.5f);
    check(sparse.BonusHalfPoints()==2,"full interval after stop");
    Travel swift; TravelSample d; d.rank=Rank::Greater; d.eligible=true;
    d.groundIntent=true; d.swiftTravel=true; swift.Advance(d,0);
    tick(swift,d,11,1); check(swift.BonusHalfPoints()==0,"swift first interval not premature");
    tick(swift,d,1,1); check(swift.BonusHalfPoints()==8,"swift three seconds");
    for (unsigned i=2;i<=5;++i) {
        tick(swift,d,12,1);
        check(swift.BonusHalfPoints()==8*i,"swift four percentage points per three seconds");
    }
    tick(swift,d,60,1); check(swift.BonusHalfPoints()==40,"swift cap holds");
    d.groundIntent=false; tick(swift,d,40); check(swift.BonusHalfPoints()==40,"swift ten second grace");
    tick(swift,d,4); check(swift.BonusHalfPoints()==38,"swift one percentage point decay");
    tick(swift,d,56); check(swift.BonusHalfPoints()==0,"swift decays to native floor");
    d.groundIntent=true; tick(swift,d,60,1); check(swift.BonusHalfPoints()==40,"swift regain");
    d.swiftTravel=false; swift.Advance(d,0); check(swift.BonusHalfPoints()==0,"leaving travel resets special momentum");
    tick(swift,d,20,1); check(swift.BonusHalfPoints()==4,"normal greater unchanged");
    d.swiftTravel=true; swift.Advance(d,0); check(swift.BonusHalfPoints()==0,"entering travel resets ordinary momentum");
    tick(swift,d,60,1); check(swift.BonusHalfPoints()==40,"swift rebuild");
    d.rank=Rank::Basic; swift.Advance(d,0); check(swift.BonusHalfPoints()==0 && !swift.SwiftTravel(),"cat or basic cannot retain swift momentum");
    tick(swift,d,16,1); check(swift.BonusHalfPoints()==1,"basic timing unchanged");
    Travel fleeing; TravelSample f; f.rank=Rank::Greater; f.eligible=true; f.groundIntent=true;
    fleeing.Advance(f,0); tick(fleeing,f,400,1); check(fleeing.BonusHalfPoints()==80,"40 percent before combat");
    f.inCombat=true; tick(fleeing,f,240,1); check(fleeing.BonusHalfPoints()==80,"combat running retains");
    f.groundIntent=false; tick(fleeing,f,44); check(fleeing.BonusHalfPoints()==78,"combat stationary decay");
    f.groundIntent=true; tick(fleeing,f,40,1); check(fleeing.BonusHalfPoints()==78,"no combat gain");
    f.inCombat=false; tick(fleeing,f,20,1); check(fleeing.BonusHalfPoints()==82,"resume gain after combat");
    f.rank=Rank::Basic; fleeing.Advance(f,0); tick(fleeing,f,16,1);
    tick(fleeing,f,16*29,1); check(fleeing.BonusHalfPoints()==30,"basic cap before combat");
    f.inCombat=true; tick(fleeing,f,4,1); check(fleeing.BonusHalfPoints()==28,"basic combat decays");
    f.groundIntent=false; tick(fleeing,f,36); check(fleeing.BonusHalfPoints()==10,"basic combat decay while stationary");
    f.groundIntent=true; tick(fleeing,f,10,1); check(fleeing.BonusHalfPoints()==0,"basic combat zero");
    tick(fleeing,f,80,1); check(fleeing.BonusHalfPoints()==0,"no basic combat gain");
    f.inCombat=false; tick(fleeing,f,16,1); check(fleeing.BonusHalfPoints()==1,"basic resumes after combat");
    Travel bear; TravelSample g; g.rank=Rank::Greater; g.eligible=true; g.groundIntent=true;
    bear.Advance(g,0); tick(bear,g,600,1);
    g.restrictedForm=5; g.rank=SelectFormRank(Rank::Greater,5);
    bear.Advance(g,0); check(bear.BonusHalfPoints()==0,"bear entry resets greater");
    tick(bear,g,480,1); check(bear.BonusHalfPoints()==30,"bear basic cap");
    g.inCombat=true; tick(bear,g,4,1); check(bear.BonusHalfPoints()==28,"bear combat decay");
    g.inCombat=false; g.restrictedForm=8; bear.Advance(g,0); check(bear.BonusHalfPoints()==0,"dire bear profile reset");
    tick(bear,g,480,1); check(bear.BonusHalfPoints()==30,"dire bear basic cap");
    g.restrictedForm=0; g.rank=Rank::Greater; bear.Advance(g,0); check(bear.BonusHalfPoints()==0,"bear exit resets");
    tick(bear,g,20,1); check(bear.BonusHalfPoints()==4,"greater returns after bear exit");
    std::cout << checks << " checks passed\n";
}
