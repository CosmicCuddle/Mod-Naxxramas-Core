#pragma once
#include <cstdint>

// Review-only policy. A native caller must supply authoritative observations
// in a serialized owner context, not infer continuity from a periodic sample.
namespace CS01AmmoLifetimeReview
{
    struct Binding
    {
        std::uint64_t owner, bot, weapon, group;
        std::uint32_t map, instance, standardId;
        std::uint64_t generation;
    };

    struct Observation
    {
        Binding current;
        bool enabled, authoritative, controlledAltbot, vanillaEligible;
        bool alive, inWorld, encounterValid, continuityKnown;
    };

    enum class Decision { Revoke, Retain };

    constexpr Decision CheckLifetime(Binding const& prepared, Observation const& seen)
    {
        auto const& now = seen.current;
        if (!seen.enabled || !seen.authoritative || !seen.controlledAltbot ||
            !seen.vanillaEligible || !seen.alive || !seen.inWorld ||
            !seen.encounterValid || !seen.continuityKnown ||
            !prepared.owner || !prepared.bot || prepared.owner == prepared.bot ||
            !prepared.weapon || !prepared.generation ||
            (prepared.standardId != 11284 && prepared.standardId != 11285))
            return Decision::Revoke;
        return prepared.owner == now.owner && prepared.bot == now.bot &&
            prepared.weapon == now.weapon && prepared.group == now.group &&
            prepared.map == now.map && prepared.instance == now.instance &&
            prepared.standardId == now.standardId && prepared.generation == now.generation
            ? Decision::Retain : Decision::Revoke;
    }
}
