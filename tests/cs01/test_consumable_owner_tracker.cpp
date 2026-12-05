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
    check(!store.TryAcquire(1, false));
    {
        auto a = store.TryAcquire(1, true);
        check(bool(a));
        check(!a.Get());
        check(a.GetOrCreate() != nullptr);
        a.Get()->Value = 73;
        check(!store.TryAcquire(1, true));
        auto b = store.TryAcquire(2, true);
        check(bool(b));
        check(b.GetOrCreate() != a.Get());
        check(b.Retire());
        check(!b && !b.Get() && !b.GetOrCreate());
        check(!b.Retire());
    }
    {
        auto a = store.TryAcquire(1, false);
        check(a && a.Get() && a.Get()->Value == 73);
        auto moved = std::move(a);
        check(!a && !a.Get() && !a.GetOrCreate());
        check(moved && moved.Get()->Value == 73);
        moved.Get()->OnDestroy = [&] {
            // Destruction must not run under registry lock, and a same-owner
            // reentrant acquisition must refuse until cleanup finishes.
            check(!store.TryAcquire(1, true));
            auto unrelated = store.TryAcquire(3, true);
            check(bool(unrelated));
            check(unrelated.Retire());
        };
        check(moved.Retire());
        check(!moved);
    }
    check(!store.TryAcquire(1, false));
    {
        auto a = store.TryAcquire(1, true);
        check(a && !a.Get());
        check(a.GetOrCreate()->Value == 0);
        a.Clear();
        check(!a.Get());
        check(!store.TryAcquire(1, true));
        check(a.Retire());
    }
    constexpr unsigned workers = 8, iterations = 10000;
    std::atomic<unsigned> ready{0};
    std::atomic<bool> go{false};
    std::vector<std::thread> threads;
    for (unsigned w=0; w<workers; ++w)
        threads.emplace_back([&,w] {
            ++ready;
            while (!go.load()) std::this_thread::yield();
            for (unsigned i=0; i<iterations; ++i)
            {
                unsigned const id=100+w*iterations+i;
                auto lease=store.TryAcquire(id,true);
                check(bool(lease));
                check(!lease.Get());
                lease.GetOrCreate()->Value=i;
                check(lease.Get()->Value==i);
                check(!store.TryAcquire(id,true));
                lease.Clear();
                check(!lease.Get());
                check(lease.Retire());
                check(!lease);
                check(!store.TryAcquire(id,false));
            }
        });
    while (ready.load()!=workers) std::this_thread::yield();
    go=true;
    for (auto& t:threads) t.join();
    threads.clear();
    constexpr unsigned shared=999999;
    std::atomic<unsigned> inOwner{0};
    for(unsigned w=0; w<workers; ++w)
        threads.emplace_back([&] {
            for(unsigned i=0;i<iterations;++i)
            {
                for(;;)
                {
                    auto lease=store.TryAcquire(shared,true);
                    if(!lease) { std::this_thread::yield(); continue; }
                    check(inOwner.fetch_add(1)==0);
                    ++lease.GetOrCreate()->Value;
                    check(inOwner.fetch_sub(1)==1);
                    break;
                }
            }
        });
    for(auto& t:threads)t.join();
    auto last=store.TryAcquire(shared,false);
    check(last && last.Get()->Value==workers*iterations);
    check(last.Retire());
    std::cout<<checks<<" owner-tracker checks passed with eight workers\n";
}
