#include "PlainsrunningTrainerPolicy.h"
#include <cstdlib>
#include <iostream>
using namespace Plainsrunning;
int main()
{
    unsigned count = 0;
    auto check = [&](bool ok) { ++count; if (!ok) { std::cerr << "Failed check " << count << '\n'; std::exit(1); } };
    check(!DefaultEnabled);
    check(PreservePurchasedRankOnReset(BasicSpell,true));
    check(PreservePurchasedRankOnReset(GreaterSpell,true));
    check(!PreservePurchasedRankOnReset(BasicSpell,false));
    check(!PreservePurchasedRankOnReset(GreaterSpell,false));
    check(!PreservePurchasedRankOnReset(90069,true));
    check(!PreservePurchasedRankOnReset(33388,true));
    check(!PreservePurchasedRankOnReset(33391,true));
    check(!PreservePurchasedRankOnReset(20550,true));
    check(CanListTraining(GreaterSpell,3690,true,true));
    check(!CanListTraining(GreaterSpell,3690,true,false));
    check(!CanListTraining(GreaterSpell,3690,false,true));
    for (auto npc : {4732u,4752u,4773u,7953u})
        check(!CanListTraining(GreaterSpell,npc,true,true));
    check(CanListTraining(33388,4732,false,false));
    check(CanListTraining(33391,3690,false,false));
    check(CanBuyTraining(GreaterSpell,3690,true,true,40,true,false));
    check(CanBuyTraining(GreaterSpell,3690,true,true,60,true,false));
    check(!CanBuyTraining(GreaterSpell,3690,true,true,39,true,false));
    check(!CanBuyTraining(GreaterSpell,3690,true,true,40,false,false));
    check(!CanBuyTraining(GreaterSpell,3690,true,true,40,true,true));
    check(!CanBuyTraining(GreaterSpell,3690,true,false,40,true,false));
    check(!CanBuyTraining(GreaterSpell,3690,false,true,40,true,false));
    check(!CanBuyTraining(GreaterSpell,4732,true,true,40,true,false));
    check(CanBuyTraining(33388,4732,false,false,1,false,true)); // native checks still apply
    for (float discount : {1.0f,0.95f,0.9f,0.85f,0.8f})
        check(TrainingCost(GreaterSpell,1000000,discount)==1000000);
    check(TrainingCost(33388,800000,0.8f)==640000);
    check(TrainingCost(33391,10000000,0.8f)==8000000);
    check(TrainingCost(33388,800000,1.0f)==800000);
    check(TrainingCost(GreaterSpell,12345,0.8f)==12345);
    std::cout << count << " checks passed\n";
}
