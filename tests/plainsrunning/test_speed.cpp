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
    std::cout << checks << " checks passed\n";
}
