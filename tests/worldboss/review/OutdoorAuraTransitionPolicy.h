#pragma once
#include <cstddef>

// Review-only: no native caller. A refusal must leave the existing tracker,
// timers, aura state, cooldown and inventory untouched.
namespace CS01OutdoorReview
{
    enum class Previous { None, Outdoor, Instance, Unknown };
    enum class Observation { Absent, Present, Unresolved };
    enum class AuraDecision { Permit, Defer };

    // Conservative gate for an outdoor command only. The native caller must
    // verify the full old tracker (normal AND timed aura records), resolve
    // exact targets, and serialize the observation with the transition.
    // Never treat spell/caster/timestamp equality as ownership proof.
    constexpr AuraDecision CheckOutdoorTransition(Previous previous, bool complete,
        Observation const* observations, std::size_t count)
    {
        if (previous == Previous::Unknown || !complete || (count && !observations))
            return AuraDecision::Defer;
        if (previous == Previous::None)
            return count == 0 ? AuraDecision::Permit : AuraDecision::Defer;
        if (previous == Previous::Outdoor)
            return AuraDecision::Permit; // Drop tracking only; no aura removal.
        if (previous != Previous::Instance)
            return AuraDecision::Defer;
        for (std::size_t i = 0; i < count; ++i)
            if (observations[i] != Observation::Absent)
                return AuraDecision::Defer;
        return AuraDecision::Permit;
    }
}
