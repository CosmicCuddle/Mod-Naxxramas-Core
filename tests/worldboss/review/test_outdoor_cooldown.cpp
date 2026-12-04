#include "OutdoorCooldownPolicy.h"
#include <array>
#include <cstdlib>
#include <iostream>
#include <limits>
using namespace CS01OutdoorReview;

int main()
{
    unsigned checks = 0, eligible = 0, previews = 0, refused = 0;
    auto check = [&](bool condition) { ++checks; if (!condition) std::abort(); };
    auto max = std::numeric_limits<std::uint64_t>::max();
    for (auto now : std::array<std::uint64_t, 6>{0, 1, 600, 123456, max - 600, max - 599})
    {
        std::array<Deadline, 5> deadlines{{{0, true}, {now, true},
            {now + 1, true}, {0, false}, {now, false}}};
        for (unsigned flags = 0; flags < 16; ++flags)
        for (auto leader : deadlines)
        for (auto group : deadlines)
        for (auto recipient : deadlines)
        {
            Admission in{bool(flags & 1), bool(flags & 2), bool(flags & 4),
                bool(flags & 8), leader, group, recipient};
            auto actual = Evaluate(in, now);
            Decision expected = Decision::Refuse;
            if (in.validatedScope && in.preview)
                expected = Decision::Preview;
            else if (in.validatedScope && in.enabled && in.legacyReady &&
                leader.known && group.known && recipient.known &&
                leader.until <= now && group.until <= now && recipient.until <= now &&
                max - now >= 600)
                expected = Decision::Eligible;
            check(actual == expected);
            if (actual == Decision::Eligible)
            {
                ++eligible;
                auto end = NewDeadline(now);
                check(end.known && end.until - now == 600);
                // A retained recipient record blocks new leader AND new group.
                Admission retry{true, true, false, true, {}, {}, end};
                check(Evaluate(retry, now) == Decision::Refuse);
                check(Evaluate(retry, now + 599) == Decision::Refuse);
                check(Evaluate(retry, now + 600) ==
                    (now + 600 > max - 600 ? Decision::Refuse : Decision::Eligible));
                // A retained group record blocks a new leader and recipient.
                retry = {true, true, false, true, {}, end, {}};
                check(Evaluate(retry, now) == Decision::Refuse);
                // A retained leader record blocks a new group and recipient.
                retry = {true, true, false, true, end, {}, {}};
                check(Evaluate(retry, now) == Decision::Refuse);
                // A legacy group death reset alone cannot clear any outdoor deadline.
                retry = {true, true, false, false, end, end, end};
                retry.legacyReady = true;
                check(Evaluate(retry, now + 1) == Decision::Refuse);
            }
            else if (actual == Decision::Preview) ++previews;
            else ++refused;
        }
    }
    check(!NewDeadline(max - 599).known);
    check(NewDeadline(max - 600).until == max);
    check(!Ready({0, false}, max));
    std::cout << checks << " checks; " << eligible << " eligible, " << previews
        << " previews, " << refused << " refusals\n";
}
