// Focused Package B tests: pure era resolution and bounded AP reconciliation.
// This models the policy, not native Player or live Individual Progression.
#include "../src/Systems/FeralWeaponScalingRefreshPolicy.h"
#include <cstdlib>
#include <iostream>
#include <limits>

namespace Fap = NaxxramasFeralWeaponScaling;
using Fap::Era;
unsigned checks = 0;
void Check(bool ok, int line)
{
    ++checks;
    if (!ok)
    {
        std::cerr << "Failed at line " << line << "\n";
        std::exit(EXIT_FAILURE);
    }
}
#define CHECK(...) Check(static_cast<bool>((__VA_ARGS__)), __LINE__)

int main()
{
    CHECK(Fap::ResolveLimitedEra(std::nullopt, 0) == Era::Unknown);
    CHECK(Fap::ResolveLimitedEra(19, 7) == Era::Unknown);
    CHECK(Fap::ResolveLimitedEra(0, -1) == Era::Unknown);
    for (unsigned stage = 0; stage <= 18; ++stage)
        for (int limit = 0; limit <= 18; ++limit)
        {
            unsigned expected = limit > 0 && static_cast<unsigned>(limit) < stage ? static_cast<unsigned>(limit) : stage;
            CHECK(Fap::ResolveLimitedEra(stage, limit) == (expected < 8 ? Era::Vanilla : expected < 13 ? Era::TBC : Era::WotLK));
        }
    CHECK(Fap::ResolveLimitedEra(7, 0) == Era::Vanilla);
    CHECK(Fap::ResolveLimitedEra(8, 0) == Era::TBC);
    CHECK(Fap::ResolveLimitedEra(12, 0) == Era::TBC); // effective unpaid Wrath
    CHECK(Fap::ResolveLimitedEra(13, 0) == Era::WotLK);
    CHECK(Fap::ResolveLimitedEra(13, 7) == Era::Vanilla);
    CHECK(Fap::ResolveLimitedEra(18, 12) == Era::TBC);

    Fap::RefreshClock timer;
    CHECK(timer.Due(0));
    CHECK(!timer.Due(249));
    CHECK(!timer.Due(0));
    CHECK(timer.Due(1));
    CHECK(timer.Due(std::numeric_limits<std::uint32_t>::max()));
    CHECK(!timer.Due(249));
    CHECK(timer.Due(1));
    Fap::RefreshClock other;
    CHECK(other.Due(1));
    CHECK(!timer.Due(1));

    Fap::Profiles const profiles{0.5, 0.75, 1.0};
    auto bonus = [&](std::optional<unsigned> stage, int limit, float appliedDps)
    {
        return Fap::AdditionalFap(appliedDps, Fap::CoefficientFor(profiles, Fap::ResolveLimitedEra(stage, limit)));
    };
    std::uint32_t published = 0;
    unsigned refreshes = 0;
    auto reconcile = [&](std::uint32_t desired)
    {
        if (Fap::NeedsRefresh(published, desired))
        {
            published = desired;
            ++refreshes;
        }
    };
    reconcile(bonus(7, 0, 29.0f));
    CHECK(published == 203 && refreshes == 1);
    for (unsigned i = 0; i < 100; ++i)
        reconcile(bonus(7, 0, 29.0f));
    CHECK(published == 203 && refreshes == 1);
    reconcile(bonus(8, 0, 29.0f));
    CHECK(published == 304 && refreshes == 2);
    reconcile(bonus(12, 0, 29.0f));
    CHECK(published == 304 && refreshes == 2);
    reconcile(bonus(13, 0, 29.0f));
    CHECK(published == 406 && refreshes == 3);
    reconcile(bonus(13, 7, 29.0f));
    CHECK(published == 203 && refreshes == 4);
    reconcile(bonus(13, 0, 0.0f)); // no applied weapon
    CHECK(published == 0 && refreshes == 5);
    reconcile(bonus(13, 0, 0.0f));
    CHECK(published == 0 && refreshes == 5);
    reconcile(bonus(std::nullopt, 0, 29.0f));
    CHECK(published == 0 && refreshes == 5);
    reconcile(bonus(13, 0, 95.2632f));
    CHECK(published == 767 && refreshes == 6);
    reconcile(0); // native form gate selects no custom bonus
    CHECK(published == 0 && refreshes == 7);
    // Model a level change with the weapon still equipped. Runtime and
    // prospective item scoring both dispatch through the same coefficient hook.
    Fap::Profiles const trial{0.5, 0.5, 0.5};
    auto curveBonus = [&](unsigned level, bool enabled)
    {
        return Fap::AdditionalFap(6.5f,
            Fap::EffectiveCoefficient(trial, Era::Vanilla, level, enabled));
    };
    std::uint32_t current = curveBonus(11, true);
    CHECK(current == 23);
    CHECK(!Fap::NeedsRefresh(current, curveBonus(11, true)));
    CHECK(Fap::NeedsRefresh(current, curveBonus(13, true)));
    current = curveBonus(13, true);
    CHECK(current == 24);
    CHECK(!Fap::NeedsRefresh(current, curveBonus(13, true)));
    CHECK(curveBonus(60, true) == curveBonus(60, false));
    CHECK(curveBonus(11, false) == 45);
    CHECK(curveBonus(11, true) < curveBonus(11, false));
    CHECK(curveBonus(60, true) == 45);
    std::cout << checks << " checks passed\n";
}
