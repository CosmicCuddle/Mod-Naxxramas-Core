#include "../../src/Systems/ConsumableOwnerInbox.h"
#include "../../src/Systems/ConsumableOwnerTracker.h"
#include <atomic>
#include <cstdlib>
#include <iostream>
#include <thread>
#include <vector>

using Inbox = NaxxramasConsumables::ConsumableOwnerInbox<4>;
using Result = Inbox::Result;
struct Tracker { Inbox Pending; };
using Store = NaxxramasConsumables::ConsumableOwnerTracker<unsigned, Tracker>;
int main()
{
    std::atomic<unsigned> checks{0};
    auto check = [&](bool yes) { if (!yes) std::abort(); ++checks; };
    Inbox a, b;
    check(a.Take().Count == 0);
    for (unsigned i = 0; i < 4; ++i) check(a.Push(i) == Result::Queued);
    auto batch = a.Take();
    check(batch.Count == 4 && !batch.Fault);
    for (unsigned i = 0; i < 4; ++i) check(batch.Ticks[i] == i);
    for (unsigned i = 0; i < 4; ++i) check(a.Push(i) == Result::Queued);
    check(b.Push(87) == Result::Queued);
    check(a.Push(5) == Result::Overflowed);
    check(a.Suspended());
    check(a.Push(6) == Result::Suspended);
    batch = a.Take();
    check(batch.Count == 0 && batch.Fault);
    batch = a.Take();
    check(batch.Count == 0 && !batch.Fault);
    batch = b.Take();
    check(batch.Count == 1 && batch.Ticks[0] == 87 && !batch.Fault);
    a.Reset();
    check(!a.Suspended());
    check(a.Push(100) == Result::Queued);
    batch = a.Take();
    check(batch.Count == 1 && batch.Ticks[0] == 100 && !batch.Fault);
    check(a.Push(5) == Result::Queued);
    a.Reset();
    check(a.Take().Count == 0);
    Store store;
    constexpr unsigned workers = 8, cycles = 200;
    for (unsigned w = 1; w <= workers; ++w)
    {
        auto lease = store.TryAcquire(w, true);
        check(lease.GetOrCreate() != nullptr);
    }
    for (unsigned cycle = 0; cycle < cycles; ++cycle)
    {
        std::vector<std::thread> threads;
        for (unsigned w = 1; w <= workers; ++w)
            threads.emplace_back([&, w] {
                auto lease = store.TryAcquire(w, false);
                check(bool(lease));
                auto& inbox = lease.Get()->Pending;
                for (unsigned i = 0; i < 4; ++i) check(inbox.Push(i + w) == Result::Queued);
                if (w == 1) check(inbox.Push(99) == Result::Overflowed);
            });
        for (auto& thread : threads) thread.join();
        for (auto key : store.SnapshotKeys())
        {
            auto lease = store.TryAcquire(key, false);
            check(bool(lease));
            auto& inbox = lease.Get()->Pending;
            auto events = inbox.Take();
            if (key == 1)
            {
                check(events.Fault && events.Count == 0 && inbox.Suspended());
                check(inbox.Push(10) == Result::Suspended);
                inbox.Reset();
            }
            else
            {
                check(!events.Fault && events.Count == 4 && !inbox.Suspended());
                for (unsigned i = 0; i < 4; ++i) check(events.Ticks[i] == i + key);
            }
            check(inbox.Take().Count == 0);
        }
    }
    for (auto key : store.SnapshotKeys()) check(store.RequestRetire(key));
    check(store.SnapshotKeys().empty());
    std::cout << checks << " checks passed\n";
}
