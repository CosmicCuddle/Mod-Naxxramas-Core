// Characterization of outstanding #257/#368 defects, NOT a passing release gate.
// Uses exact production value helpers; callback ordering and reset orchestration
// are modeled explicitly. Does not establish native scheduling reachability.
#include "GroupReferenceSnapshot.h"
#include "ConsumableValueState.h"
#include <cstdlib>
#include <iostream>

int main()
{
    using Guid = std::uint64_t;
    unsigned checks = 0;
    auto check = [&](bool ok) { if (!ok) std::abort(); ++checks; };
    GroupReferenceSnapshot index;
    NaxxramasConsumables::ConsumableValueState<Guid> values;
    int subject = 0, solo = 0, peer = 0, nextPeer = 0, a = 0, b = 0, invalid = 0;
    auto reset = [&]() {
        auto snapshot = index.Capture(&subject);
        if (!snapshot) return false;
        values.Reset(snapshot->empty() ? std::vector<Guid>{10} : *snapshot);
        return true;
    };
    index.Publish(&subject, &a, 10);
    index.Publish(&peer, &a, 20);
    index.Publish(&nextPeer, &b, 30);
    check(index.Capture(&subject) == std::optional<std::vector<Guid>>({{10, 20}}));
    // Model the interval between Reference::unlink and the next build callback.
    index.Withdraw(&subject);
    check(index.Capture(&subject) == index.Capture(&solo));
    check(index.Capture(&subject)->empty());
    index.Publish(&subject, &b, 10);
    check(index.Capture(&subject) == std::optional<std::vector<Guid>>({{10, 30}}));
    // Refusal consumes the only automatic death transition in the model.
    index.Publish(&invalid, &b, 0);
    for (Guid guid : {10, 20, 30}) values.Start(guid, 600);
    check(!values.ObserveAlive(10, true));
    check(values.ObserveAlive(10, false));
    check(!reset());
    check(values.Remaining(10, 0) == 600);
    check(values.Remaining(30, 0) == 600);
    index.Withdraw(&invalid);
    check(!values.ObserveAlive(10, false));
    check(values.Remaining(10, 0) == 600);
    // A subsequent real death in a valid group still clears only that group.
    check(!values.ObserveAlive(10, true));
    check(values.ObserveAlive(10, false));
    check(reset());
    check(values.Remaining(10, 0) == 0);
    check(values.Remaining(30, 0) == 0);
    check(values.Remaining(20, 0) == 600);
    std::cout << checks << " characterization assertions passed; both gaps reproduced in model\n";
}
