#include "../../src/Systems/ConsumableValueState.h"
#include <atomic>
#include <cstdlib>
#include <iostream>
#include <thread>

using State = NaxxramasConsumables::ConsumableValueState<unsigned>;
int main()
{
    std::atomic<unsigned> checks{0};
    auto check = [&](bool yes) { if (!yes) std::abort(); ++checks; };
    State state;
    check(state.Remaining(1, 10) == 0);
    state.Start(1, 610);
    check(state.Remaining(1, 10) == 600);
    check(state.Remaining(1, 609) == 1);
    check(state.Remaining(1, 610) == 0);
    check(state.Remaining(1, 0) == 0);
    check(!state.ObserveAlive(1, false));
    check(!state.ObserveAlive(1, true));
    check(state.ObserveAlive(1, false));
    check(!state.ObserveAlive(1, false));
    state.Start(1, 610);
    state.ForgetAlive(1);
    check(state.Remaining(1, 10) == 600);
    check(!state.ObserveAlive(1, false));
    state.Start(2, 610);
    state.Reset({1, 2, 1, 999});
    check(state.Remaining(1, 10) == 0);
    check(state.Remaining(2, 10) == 0);

    constexpr unsigned workers = 8;
    constexpr unsigned iterations = 10000;
    std::atomic<unsigned> ready{0};
    std::atomic<bool> go{false};
    std::vector<std::thread> threads;
    for (unsigned worker = 0; worker < workers; ++worker)
        threads.emplace_back([&, worker] {
            ++ready;
            while (!go.load()) std::this_thread::yield();
            for (unsigned i = 0; i < iterations; ++i)
            {
                unsigned const guid = 100 + worker * iterations + i;
                state.Start(guid, 610);
                check(state.Remaining(guid, 10) == 600);
                check(!state.ObserveAlive(guid, true));
                check(state.ObserveAlive(guid, false));
                check(!state.ObserveAlive(guid, false));
                state.ForgetAlive(guid);
                check(state.Remaining(guid, 10) == 600);
                check(!state.ObserveAlive(guid, false));
                state.ForgetAlive(guid);
                state.Reset({guid});
                check(state.Remaining(guid, 10) == 0);
            }
        });
    while (ready.load() != workers) std::this_thread::yield();
    go = true;
    for (auto& thread : threads) thread.join();

    // Multiple updates to the same identity must observe only one death.
    constexpr unsigned shared = 999999;
    state.ObserveAlive(shared, true);
    std::atomic<unsigned> deaths{0};
    threads.clear();
    for (unsigned worker = 0; worker < workers; ++worker)
        threads.emplace_back([&] {
            for (unsigned i = 0; i < iterations; ++i)
            {
                if (state.ObserveAlive(shared, false)) ++deaths;
                state.Start(shared, 610);
                auto const remaining = state.Remaining(shared, 10);
                check(remaining == 0 || remaining == 600);
                state.Reset({shared});
            }
        });
    for (auto& thread : threads) thread.join();
    check(deaths == 1);
    check(state.Remaining(shared, 10) == 0);
    std::cout << checks << " value-state checks passed with eight workers\n";
}
