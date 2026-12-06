#include "../../src/Systems/ConsumablePhaseQueue.h"
#include <array>
#include <atomic>
#include <cstdlib>
#include <iostream>
#include <thread>
#include <vector>

using namespace NaxxramasConsumables;
int main()
{
    unsigned checks = 0;
    auto check = [&](bool yes) { if (!yes) std::abort(); ++checks; };
    using Result = ConsumablePhaseQueue::Result;
    constexpr unsigned workers = 8, iterations = 5000;
    ConsumablePhaseQueue queue(workers * iterations);
    check(queue.Push({0, 1, 1, PhaseEventKind::Tick, 1}) == Result::Invalid);
    check(queue.Push({1, 0, 1, PhaseEventKind::Tick, 1}) == Result::Invalid);
    check(queue.Push({1, 1, 1, PhaseEventKind::Tick, 0}) == Result::Invalid);
    check(queue.Push({1, 1, 1, PhaseEventKind::Death}) == Result::Invalid);
    check(queue.Push({1, 1, 0, PhaseEventKind::Death, 1}) == Result::Invalid);
    check(queue.Push({1, 1, 0, static_cast<PhaseEventKind>(99)}) == Result::Invalid);
    check(queue.Take().Events.empty());
    std::atomic<unsigned> failures{0};
    std::vector<std::thread> threads;
    for (unsigned w = 0; w < workers; ++w)
        threads.emplace_back([&, w] {
            for (unsigned i = 0; i < iterations; ++i)
                if (queue.Push({w + 1, 100 + w, i, PhaseEventKind::Tick, 500 + w}) != Result::Queued)
                    ++failures;
        });
    for (auto& thread : threads) thread.join();
    check(failures == 0);
    auto batch = queue.Take();
    check(!batch.Overflowed && batch.Events.size() == workers * iterations);
    std::array<unsigned, workers> next{};
    for (auto const& event : batch.Events)
    {
        check(event.Guid > 0 && event.Guid <= workers);
        auto const worker = event.Guid - 1;
        check(event.Matches(event.Guid, 100 + worker));
        check(!event.Matches(event.Guid, 200 + worker));
        check(!event.Matches(event.Guid + 1, event.Login));
        check(!event.Matches(event.Guid, 0));
        check(event.MatchesPreparation({event.Guid, event.Login, 500 + worker}));
        check(!event.MatchesPreparation({event.Guid, event.Login, 600 + worker}));
        check(!event.MatchesPreparation({event.Guid, event.Login + 1, 500 + worker}));
        check(!event.MatchesPreparation({event.Guid + 1, event.Login, 500 + worker}));
        check(!event.MatchesPreparation({event.Guid, event.Login, 0}));
        check(event.Diff == next[worker]++);
    }
    for (auto count : next) check(count == iterations);
    check(queue.Take().Events.empty());
    check(queue.Push({1, 100, 0, PhaseEventKind::Death}) == Result::Queued);
    check(queue.Push({1, 100, 25, PhaseEventKind::Tick, 10}) == Result::Queued);
    auto events = queue.Take();
    check(events.Events.size() == 2 && !events.Overflowed);
    check(events.Events[0].Kind == PhaseEventKind::Death);
    check(!events.Events[0].MatchesPreparation({1, 100, 10}));
    check(events.Events[1].Kind == PhaseEventKind::Tick);
    // Work from the old login or preparation cannot run against replacements.
    for (auto const& event : events.Events) check(!event.Matches(1, 101));
    check(!events.Events[1].MatchesPreparation({1, 100, 11}));
    check(queue.Push({1, 101, 50, PhaseEventKind::Tick, 12}) == Result::Queued);
    auto replacement = queue.Take();
    check(replacement.Events.size() == 1 && replacement.Events[0].MatchesPreparation({1, 101, 12}));
    ConsumablePhaseQueue small(1);
    check(small.Push({1, 1, 1, PhaseEventKind::Tick, 1}) == Result::Queued);
    check(small.Push({2, 2, 2, PhaseEventKind::Tick, 2}) == Result::Overflow);
    check(small.Push({3, 3, 3, PhaseEventKind::Tick, 3}) == Result::Overflow);
    auto overflow = small.Take();
    check(overflow.Overflowed && overflow.Events.empty());
    check(small.Push({2, 2, 2, PhaseEventKind::Tick, 2}) == Result::Queued);
    auto fresh = small.Take();
    check(!fresh.Overflowed && fresh.Events.size() == 1 && fresh.Events[0].Guid == 2);
    ConsumablePhaseQueue zero(0);
    check(zero.Push({1, 1, 0, PhaseEventKind::Tick, 1}) == Result::Overflow);
    check(zero.Take().Overflowed);
    std::cout << checks << " phase queue checks passed\n";
}
