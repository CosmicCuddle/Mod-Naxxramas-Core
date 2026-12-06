#include "../../src/Systems/ConsumablePhaseIdentity.h"
#include <algorithm>
#include <array>
#include <cstdlib>
#include <iostream>
#include <thread>
#include <vector>

using namespace NaxxramasConsumables;
int main()
{
    unsigned checks = 0;
    auto check = [&](bool result) { if (!result) std::abort(); ++checks; };
    PreparationRevisions revisions;
    constexpr unsigned workers = 8, count = 10000;
    std::array<std::vector<std::uint64_t>, workers> results;
    std::vector<std::thread> threads;
    for (unsigned w = 0; w < workers; ++w)
        threads.emplace_back([&, w] {
            for (unsigned i = 0; i < count; ++i)
                results[w].push_back(revisions.Issue());
        });
    for (auto& thread : threads) thread.join();
    std::vector<std::uint64_t> all;
    for (auto const& worker : results)
        all.insert(all.end(), worker.begin(), worker.end());
    std::sort(all.begin(), all.end());
    check(all.size() == workers * count);
    for (unsigned i = 0; i < all.size(); ++i)
    {
        check(all[i] == i + 1);
        PreparationIdentity queued{42, 17, all[i]};
        check(queued.Matches(queued));
        check(!queued.Matches({42, 18, all[i]}));
        check(!queued.Matches({42, 17, all[i] + 1}));
        check(!queued.Matches({43, 17, all[i]}));
        check(!queued.Matches({42, 17, 0}));
    }
    check(!PreparationIdentity{}.Matches({}));
    check(!PreparationIdentity{0, 1, 1}.Valid());
    check(!PreparationIdentity{1, 0, 1}.Valid());
    check(!PreparationIdentity{1, 1, 0}.Valid());
    PreparationRevisions nearEnd(std::numeric_limits<std::uint64_t>::max() - 1);
    check(nearEnd.Issue() == std::numeric_limits<std::uint64_t>::max() - 1);
    check(nearEnd.Issue() == 0);
    check(nearEnd.Issue() == 0);
    PreparationRevisions invalid(0);
    check(invalid.Issue() == 0);
    std::cout << checks << " preparation identity checks passed\n";
}
