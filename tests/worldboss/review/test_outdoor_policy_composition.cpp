#include "OutdoorAuraTransitionPolicy.h"
#include "OutdoorCooldownPolicy.h"
#include <array>
#include <cstdlib>
#include <iostream>

using namespace CS01OutdoorReview;

// Pure composition probe only: not a runtime grant token or a native caller.
static Decision Combined(Admission const& admission, std::uint64_t now,
    Previous previous, bool complete, Observation const* observations, std::size_t count)
{
    auto const cooldown = Evaluate(admission, now);
    if (cooldown != Decision::Eligible)
        return cooldown;
    return CheckOutdoorTransition(previous, complete, observations, count) == AuraDecision::Permit
        ? Decision::Eligible : Decision::Refuse;
}

int main()
{
    unsigned cases = 0, permitted = 0, previews = 0;
    constexpr std::uint64_t now = 1000;
    constexpr std::array<Deadline, 4> deadlines{{{0, true}, {now, true}, {now + 1, true}, {0, false}}};
    constexpr std::array<Observation, 3> states{{Observation::Absent, Observation::Present, Observation::Unresolved}};
    for (unsigned flags = 0; flags < 16; ++flags)
    for (auto leader : deadlines)
    for (auto group : deadlines)
    for (auto recipient : deadlines)
    for (auto previous : {Previous::None, Previous::Outdoor, Previous::Instance, Previous::Unknown})
    for (bool complete : {false, true})
    for (bool nullData : {false, true})
    for (std::size_t count = 0; count <= 2; ++count)
    for (auto a : states)
    for (auto b : states)
    {
        Admission const in{bool(flags & 1), bool(flags & 2), bool(flags & 4), bool(flags & 8), leader, group, recipient};
        std::array<Observation, 2> observations{{a, b}};
        auto const before = observations;
        bool const scope = in.validatedScope;
        bool const ready = in.enabled && in.legacyReady && leader.known && group.known && recipient.known &&
            leader.until <= now && group.until <= now && recipient.until <= now;
        bool const auraSafe = complete && (!count || !nullData) &&
            (previous == Previous::Outdoor || (previous == Previous::None && count == 0) ||
                (previous == Previous::Instance && (count == 0 || a == Observation::Absent) &&
                    (count < 2 || b == Observation::Absent)));
        auto const expected = !scope ? Decision::Refuse : in.preview ? Decision::Preview :
            ready && auraSafe ? Decision::Eligible : Decision::Refuse;
        auto const result = Combined(in, now, previous, complete, nullData ? nullptr : observations.data(), count);
        ++cases;
        if (result != expected || observations != before)
            std::abort();
        permitted += result == Decision::Eligible;
        previews += result == Decision::Preview;
    }
    std::cout << cases << " composition cases; " << permitted << " eligible; " << previews << " previews\n";
}
