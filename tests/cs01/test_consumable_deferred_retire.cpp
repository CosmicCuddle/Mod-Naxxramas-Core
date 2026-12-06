#include "../../src/Systems/ConsumableOwnerTracker.h"
#include <atomic>
#include <cstdlib>
#include <functional>
#include <iostream>
#include <thread>
#include <vector>

struct Tracker
{
    unsigned Value = 0;
    std::function<void()> OnDestroy;
    ~Tracker() { if (OnDestroy) OnDestroy(); }
};
using Store = NaxxramasConsumables::ConsumableOwnerTracker<unsigned, Tracker>;
int main()
{
    std::atomic<unsigned> checks{0};
    auto check = [&](bool yes) { if (!yes) std::abort(); ++checks; };
    Store store;
    check(!store.RequestRetire(1));
    std::atomic<unsigned> destroyed{0};
    {
        auto lease = store.TryAcquire(1, true);
        check(bool(lease));
        lease.GetOrCreate()->Value = 42;
        lease.Get()->OnDestroy = [&] {
            ++destroyed;
            check(!store.TryAcquire(1, true));
            check(store.RequestRetire(1));
            auto other = store.TryAcquire(2, true);
            check(bool(other));
            check(other.Retire());
        };
        std::thread logout([&] {
            check(store.RequestRetire(1));
            check(!store.TryAcquire(1, true));
        });
        logout.join();
        check(destroyed == 0);
        check(lease.Get()->Value == 42);
    }
    check(destroyed == 1);
    check(!store.TryAcquire(1, false));
    {
        auto next = store.TryAcquire(1, true);
        check(next && !next.Get());
        next.GetOrCreate()->OnDestroy = [&] { ++destroyed; };
    }
    check(store.RequestRetire(1));
    check(destroyed == 2);
    check(!store.RequestRetire(1));
    constexpr unsigned workers = 8, iterations = 10000;
    std::vector<std::thread> threads;
    for (unsigned w = 0; w < workers; ++w)
        threads.emplace_back([&, w] {
            for (unsigned i = 0; i < iterations; ++i)
            {
                unsigned id = 100 + w * iterations + i;
                {
                    auto lease = store.TryAcquire(id, true);
                    check(bool(lease));
                    lease.GetOrCreate()->OnDestroy = [&] { ++destroyed; };
                    check(store.RequestRetire(id));
                    check(!store.TryAcquire(id, true));
                    check(lease.Get() != nullptr);
                }
                check(!store.TryAcquire(id, false));
            }
        });
    for (auto& t : threads) t.join();
    check(destroyed == 2 + workers * iterations);
    std::cout << checks << " deferred retirement checks passed\n";
}
