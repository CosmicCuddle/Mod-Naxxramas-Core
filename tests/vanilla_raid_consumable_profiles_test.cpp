#include "VanillaRaidConsumableProfiles.h"
#include <cassert>
#include <iostream>

using namespace NaxxramasRaidConsumables;

int main()
{
    unsigned checks = 0;
    auto check = [&](bool result) { assert(result); ++checks; };
    constexpr std::uint32_t maps[] = {409, 249, 469, 309, 509, 531, 533};
    constexpr std::uint32_t items[] = {13457, 13457, 13457, 13458, 13458, 13458, 13456};
    for (unsigned i = 0; i < 7; ++i)
    {
        auto const& p = Profiles[i];
        check(Find(p.Command) == &p);
        check(FindByMap(maps[i]) == &p);
        check(p.MapId == maps[i]);
        check(p.ProtectionItem == items[i]);
        for (unsigned j = 0; j < 7; ++j)
            check(LocationAllowed(p, maps[j], true, 60, true) == (i == j));
        check(!LocationAllowed(p, 0, true, 60, true));
        if (i != 0)
        {
            check(LocationAllowed(p, maps[i], true, 50, true));
            check(!LocationAllowed(p, maps[i], false, 60, true));
            check(!LocationAllowed(p, maps[i], true, 49, true));
            check(!LocationAllowed(p, maps[i], true, 61, true));
            check(!LocationAllowed(p, maps[i], true, 80, true));
            check(LocationAllowed(p, maps[i], true, 60, false) == (i != 1 && i != 6));
        }
    }
    check(Find("ony") == Find("onyxia"));
    check(Find("onyxia40") == Find("onyxia"));
    check(Find("naxx40") == Find("naxx"));
    check(!Find("mara"));
    check(!Find("status"));
    check(!Find("icc"));
    check(!Find(""));
    check(!FindByMap(0));
    check(LocationAllowed(*Find("mc"), 409, false, 80, false));
    std::cout << checks << '/' << checks << " raid profile checks passed\n";
}
