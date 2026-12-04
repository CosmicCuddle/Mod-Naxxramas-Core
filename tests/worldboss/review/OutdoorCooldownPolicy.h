#pragma once
#include <cstdint>
#include <limits>

// Review-only policy. The caller must bind records to authentic, non-reused
// leader, group and recipient identities and serialize admission with mutation.
namespace CS01OutdoorReview
{
    constexpr std::uint64_t CooldownSeconds = 600;

    struct Deadline
    {
        std::uint64_t until = 0;
        bool known = true; // An authoritative absence is known; a failed lookup is not.
    };

    constexpr bool Ready(Deadline deadline, std::uint64_t now)
    {
        return deadline.known && deadline.until <= now;
    }

    struct Admission
    {
        bool enabled;
        bool validatedScope;
        bool preview;
        bool legacyReady;
        Deadline leader;
        Deadline group;
        Deadline recipient;
    };

    enum class Decision { Preview, Refuse, Eligible };

    constexpr Decision Evaluate(Admission const& in, std::uint64_t now)
    {
        // Preview is read-only and cannot authorize a mutation.
        if (!in.validatedScope)
            return Decision::Refuse;
        if (in.preview)
            return Decision::Preview;
        if (!in.enabled || !in.legacyReady || !Ready(in.leader, now) ||
            !Ready(in.group, now) || !Ready(in.recipient, now))
            return Decision::Refuse;
        // Refuse an unrepresentable future deadline before any grant.
        if (now > std::numeric_limits<std::uint64_t>::max() - CooldownSeconds)
            return Decision::Refuse;
        return Decision::Eligible;
    }

    // An eligible admission is not a reusable grant token. A serialized caller
    // must revalidate current identity, deadline and scope before first mutation.
    constexpr Deadline NewDeadline(std::uint64_t now)
    {
        return now > std::numeric_limits<std::uint64_t>::max() - CooldownSeconds
            ? Deadline{0, false} : Deadline{now + CooldownSeconds, true};
    }
}
