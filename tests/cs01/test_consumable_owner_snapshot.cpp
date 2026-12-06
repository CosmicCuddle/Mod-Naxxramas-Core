#include "../../src/Systems/ConsumableOwnerTracker.h"
#include <algorithm>
#include <atomic>
#include <cstdlib>
#include <iostream>
#include <thread>
#include <vector>

struct Tracker { unsigned Value = 0; };
using Store = NaxxramasConsumables::ConsumableOwnerTracker<unsigned, Tracker>;

int main()
{
    Store store;
    std::atomic<unsigned> checks{0};
    auto check = [&](bool result) { if (!result) std::abort(); ++checks; };
    check(store.SnapshotKeys().empty());
    {
        auto lease = store.TryAcquire(1, true);
        check(bool(lease));
        check(store.SnapshotKeys() == std::vector<unsigned>{1});
    }
    check(!store.TryAcquire(1, false));
    check(store.SnapshotKeys().empty());
    {
        auto lease = store.TryAcquire(2, true);
        lease.GetOrCreate()->Value = 37;
    }
    auto prior = store.SnapshotKeys();
    check(prior == std::vector<unsigned>{2});
    {
        auto lease = store.TryAcquire(2, false);
        check(lease && lease.Get()->Value == 37);
        lease.Clear();
        check(!store.TryAcquire(2, true));
    }
    check(store.SnapshotKeys().empty());
    check(!store.TryAcquire(prior.front(), false));
    constexpr unsigned workers = 8, count = 5000;
    std::atomic<unsigned> ready{0}, completed{0};
    std::atomic<bool> start{false};
    std::vector<std::thread> threads;
    for (unsigned w = 0; w < workers; ++w)
        threads.emplace_back([&, w] {
            ++ready;
            while (!start.load()) std::this_thread::yield();
            for (unsigned i = 0; i < count; ++i)
            {
                unsigned const id = 100 + w * count + i;
                {
                    auto lease = store.TryAcquire(id, true);
                    check(bool(lease));
                    auto keys = store.SnapshotKeys();
                    check(std::find(keys.begin(), keys.end(), id) != keys.end());
                    std::sort(keys.begin(), keys.end());
                    check(std::adjacent_find(keys.begin(), keys.end()) == keys.end());
                    if (i % 2)
                        lease.GetOrCreate()->Value = i;
                }
                if (i % 2)
                {
                    auto lease = store.TryAcquire(id, false);
                    check(lease && lease.Get() && lease.Get()->Value == i);
                    check(lease.Retire());
                }
                else
                    check(!store.TryAcquire(id, false));
                check(!store.RequestRetire(id));
            }
            ++completed;
        });
    while (ready.load() != workers) std::this_thread::yield();
    start = true;
    for (auto& thread : threads) thread.join();
    check(completed == workers);
    check(store.SnapshotKeys().empty());
    std::cout << checks << " registry checks passed\n";
}
