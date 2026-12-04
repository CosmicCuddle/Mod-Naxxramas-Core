#pragma once
#include <cstddef>

// Review-only: no native caller. A refusal must leave the existing tracker,
// timers, aura state, cooldown and inventory untouched.
namespace CS01OutdoorReview
{
    enum class Previous { None, Outdoor, Instance, Unknown };
    enum class Observation { Absent, Present, Unresolved };
    enum class Decision { Permit, Defer };

    // Conservative gate for an outdoor command only. The native caller must
    // verify the full old tracker (normal AND timed aura records), resolve
    // exact targets, and serialize the observation with the transition.
    // Never treat spell/caster/timestamp equality as ownership proof.
    constexpr Decision CheckOutdoorTransition(Previous previous, bool complete,
        Observation const* observations, std::size_t count)
    {
        if (previous == Previous::Unknown || !complete || (count && !observations))
            return Decision::Defer;
        if (previous == Previous::None)
            return count == 0 ? Decision::Permit : Decision::Defer;
        if (previous == Previous::Outdoor)
            return Decision::Permit; // Drop tracking only; no aura removal.
        if (previous != Previous::Instance)
            return Decision::Defer;
        for (std::size_t i = 0; i < count; ++i)
            if (observations[i] != Observation::Absent)
                return Decision::Defer;
        return Decision::Permit;
    }
}
