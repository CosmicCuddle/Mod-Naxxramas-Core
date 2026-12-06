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
    Store store;
    std::atomic<unsigned> checks{0}, destroyed{0};
    auto check = [&](bool yes) { if (!yes) std::abort(); ++checks; };
    // An early return from preparation may leave an empty owner slot.
    {
        auto lease = store.TryAcquire(1, true);
        check(bool(lease));
        check(!lease.Get());
    }
    {
        auto lease = store.TryAcquire(1, false);
        check(bool(lease));
        check(!lease.Get());
        check(lease.Retire());
    }
    check(!store.TryAcquire(1, false));
    std::vector<std::thread> threads;
    for (unsigned w = 0; w < 8; ++w)
        threads.emplace_back([&, w] {
            for (unsigned i = 0; i < 5000; ++i)
            {
                unsigned const id = 100 + w * 5000 + i;
                {
                    auto lease = store.TryAcquire(id, true);
                    check(bool(lease));
                    lease.GetOrCreate()->Value = i;
                    lease.Get()->OnDestroy = [&, id] {
                        ++destroyed;
                        check(!store.TryAcquire(id, true));
                        check(store.RequestRetire(id));
                    };
                    check(store.RequestRetire(id));
                    check(!store.TryAcquire(id, true));
                    check(lease.Get()->Value == i);
                }
                check(!store.TryAcquire(id, false));
            }
        });
    for (auto& thread : threads)
        thread.join();
    check(destroyed == 40000);

    // A different thread retires a busy slot; a replacement must remain
    // excluded throughout a deliberately stalled destructor.
    std::atomic<bool> entered{false}, proceed{false};
    auto lease = store.TryAcquire(2, true);
    check(bool(lease));
    lease.GetOrCreate()->OnDestroy = [&] {
        entered = true;
        while (!proceed.load())
            std::this_thread::yield();
    };
    std::thread retire([&] { check(store.RequestRetire(2)); });
    retire.join();
    check(!store.TryAcquire(2, true));
    std::thread release([held = std::move(lease)]() mutable { (void)held.Retire(); });
    while (!entered.load())
        std::this_thread::yield();
    check(!store.TryAcquire(2, true));
    check(store.RequestRetire(2));
    proceed = true;
    release.join();
    auto next = store.TryAcquire(2, true);
    check(bool(next));
    check(!next.Get());
    check(next.Retire());
    std::cout << checks << " checks passed\n";
}
