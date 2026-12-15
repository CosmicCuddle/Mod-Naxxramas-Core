#include "PlrDialogueGate.h"
#include <algorithm>
#include <array>
#include <cassert>
int main()
{
    using namespace PlrDialogueGate;
    std::array<std::uint32_t,3> order{91004,91005,91006};
    unsigned permutations=0;
    do {
        std::uint32_t mask=0;
        for (auto id: order) {
            assert(!IsUnlocked(mask,id));
            mask |= TrialBit(id);
            assert(IsUnlocked(mask,id));
            assert((mask | TrialBit(id)) == mask);
            for (auto other: order)
                assert(IsUnlocked(mask,other) == ((mask & TrialBit(other)) != 0));
        }
        assert(mask==7);
        ++permutations;
    } while(std::next_permutation(order.begin(),order.end()));
    assert(permutations==6);
    assert(!TrialBit(91003) && !TrialBit(91007) && !IsUnlocked(7,0));
}
