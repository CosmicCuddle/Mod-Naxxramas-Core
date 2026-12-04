#include "../../src/Systems/WorldBossConsumableProfiles.h"
#include <cassert>
#include <iostream>
using namespace NaxxramasWorldBossConsumables;
int main()
{
    assert(Find("mc") == nullptr && Find("onyxia") == nullptr && Find("unknown") == nullptr);
    assert(Find("kazzak") && Find("azuregos"));
    assert(Find("kazzak")->Preparation.ProtectionItem == 13459);
    assert(Find("azuregos")->Preparation.ProtectionItem == 13456);
    unsigned cases = 0, admitted = 0;
    for (auto const& profile : Profiles)
        for (unsigned map : {0u, 1u, 249u, 409u})
        for (unsigned zone : {4u, 16u, 12u})
        for (unsigned entry : {12397u, 6109u, 0u})
        for (unsigned level : {0u, 49u, 50u, 60u, 61u, 80u})
        for (unsigned flags = 0; flags < 128; ++flags)
        {
            Scope scope{map, zone, level, entry, bool(flags & 1), bool(flags & 2),
                bool(flags & 4), bool(flags & 8), bool(flags & 16), bool(flags & 32), bool(flags & 64)};
            bool expected = flags == 127 && (level == 50 || level == 60) &&
                ((profile.Preparation.Command == "kazzak" && map == 0 && zone == 4 && entry == 12397) ||
                 (profile.Preparation.Command == "azuregos" && map == 1 && zone == 16 && entry == 6109));
            bool actual = CanPrepare(profile, scope);
            assert(actual == expected);
            ++cases;
            admitted += actual;
        }
    assert(admitted == 4);
    std::cout << cases << " scope cases passed; " << admitted << " admitted\n";
}
