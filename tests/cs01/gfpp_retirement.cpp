// Standalone composition test: native command/aura callbacks are not executed.
#include "ConsumableOwnerTracker.h"
#include "ConsumableValueState.h"
#include "GreaterFireProtectionOneShot.h"
#include <cstdlib>
#include <iostream>
#include <vector>

struct Tracker
{
    std::vector<NaxxramasOneShotTimer> Timers;
};

int main()
{
    using Registry = NaxxramasConsumables::ConsumableOwnerTracker<unsigned, Tracker>;
    Registry registry;
    NaxxramasConsumables::ConsumableValueState<unsigned> cooldown;
    unsigned checks = 0, applications = 0;
    auto check = [&](bool ok) { if (!ok) std::abort(); ++checks; };
    auto tick = [&](Registry::Lease& lease, unsigned diff) {
        if (!lease.CanContinue() || !lease.Get())
            return;
        for (auto& timer : lease.Get()->Timers)
            if (timer.ConsumeIfDue(diff))
                ++applications;
    };
    // Ordinary preparation refreshes exactly once at 90 seconds.
    {
        auto lease = registry.TryAcquire(1, true);
        check(bool(lease));
        lease.GetOrCreate()->Timers.emplace_back(90000);
        tick(lease, 89999);
        check(applications == 0);
        tick(lease, 1);
        check(applications == 1);
        tick(lease, 90000);
        check(applications == 1);
        // Reprepare cancels the old pending sequence before scheduling a new one.
        lease.Get()->Timers.emplace_back(1);
        lease.Get()->Timers.clear();
        lease.Get()->Timers.emplace_back(90000);
        tick(lease, 1);
        check(applications == 1);
        tick(lease, 89999);
        check(applications == 2);
        lease.Get()->Timers.emplace_back(1);
        // Clear command retires its own lease; future ticks cannot acquire it.
        lease.Get()->Timers.clear();
        check(lease.Retire());
        check(!lease);
    }
    check(!registry.TryAcquire(1, false));
    {
        auto fresh = registry.TryAcquire(1, true);
        check(bool(fresh));
        check(!fresh.Get());
        check(fresh.GetOrCreate()->Timers.empty());
        fresh.Get()->Timers.emplace_back(1);
    }
    // Idle logout removes pending work, not the existing cooldown.
    cooldown.Start(1, 600);
    check(!cooldown.ObserveAlive(1, true));
    check(registry.RequestRetire(1));
    cooldown.ForgetAlive(1);
    check(!registry.TryAcquire(1, false));
    check(cooldown.Remaining(1, 30) == 570);
    check(!cooldown.ObserveAlive(1, true));
    // Logout while a lease exists: no new tick may start after retirement.
    {
        auto held = registry.TryAcquire(1, true);
        check(bool(held));
        held.GetOrCreate()->Timers.emplace_back(1);
        check(held.CanContinue());
        check(registry.RequestRetire(1));
        check(!held.CanContinue());
        check(held.Get()->Timers.front().Pending);
        check(!registry.TryAcquire(1, true));
        tick(held, 90000);
        check(applications == 2);
        check(held.Get()->Timers.front().Pending);
    }
    check(!registry.TryAcquire(1, false));
    {
        auto fresh = registry.TryAcquire(1, true);
        check(bool(fresh));
        check(!fresh.Get());
        check(fresh.GetOrCreate()->Timers.empty());
        tick(fresh, 90000);
        check(applications == 2);
        fresh.Get()->Timers.emplace_back(90000);
        tick(fresh, 90000);
        check(applications == 3);
    }
    check(cooldown.Remaining(1, 599) == 1);
    check(cooldown.Remaining(1, 600) == 0);
    std::cout << checks << " composition checks passed\n";
}
