#include "../../src/Systems/ConsumableOwnerTracker.h"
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
    auto check = [&](bool yes) { if (!yes) std::abort(); ++checks; };
    Store::Lease empty;
    check(!empty.CanContinue());
    {
        auto lease = store.TryAcquire(1, true);
        check(lease.CanContinue());
        lease.GetOrCreate()->Value = 42;
        auto moved = std::move(lease);
        check(!lease.CanContinue());
        check(moved.CanContinue());
        // A reentrant callback requests retirement without destroying storage.
        check(store.RequestRetire(1));
        check(!moved.CanContinue());
        check(moved.Get()->Value == 42);
        check(!store.TryAcquire(1, true));
    }
    check(!store.TryAcquire(1, false));
    {
        auto replacement = store.TryAcquire(1, true);
        check(replacement.CanContinue());
        check(!replacement.Get());
        check(replacement.Retire());
        check(!replacement.CanContinue());
    }
    constexpr unsigned workers = 8, cycles = 500;
    std::vector<std::thread> threads;
    for (unsigned w = 0; w < workers; ++w)
        threads.emplace_back([&, w] {
            for (unsigned i = 0; i < cycles; ++i)
            {
                unsigned const id = 100 + w * cycles + i;
                auto lease = store.TryAcquire(id, true);
                check(lease.CanContinue());
                lease.GetOrCreate()->Value = i;
                std::thread retire([&] { check(store.RequestRetire(id)); });
                retire.join();
                check(!lease.CanContinue());
                check(lease.Get()->Value == i);
                check(!store.TryAcquire(id, false));
            }
        });
    for (auto& thread : threads) thread.join();
    check(store.SnapshotKeys().empty());
    std::cout << checks << " retirement-boundary checks passed\n";
}
