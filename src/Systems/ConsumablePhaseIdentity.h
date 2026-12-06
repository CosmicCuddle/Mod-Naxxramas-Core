#pragma once

#include <atomic>
#include <cstdint>
#include <limits>

namespace NaxxramasConsumables
{
    // Unique preparation revisions within one process. Exhaustion is a refusal,
    // not wraparound to an identity that an old queued event may still carry.
    class PreparationRevisions
    {
    public:
        explicit PreparationRevisions(std::uint64_t first = 1) : _next(first) {}

        std::uint64_t Issue() noexcept
        {
            auto next = _next.load(std::memory_order_relaxed);
            while (next && next != std::numeric_limits<std::uint64_t>::max())
                if (_next.compare_exchange_weak(next, next + 1,
                    std::memory_order_relaxed, std::memory_order_relaxed))
                    return next;
            return 0;
        }

    private:
        std::atomic<std::uint64_t> _next;
    };

    struct PreparationIdentity
    {
        std::uint64_t Guid = 0;
        std::uint64_t Login = 0;
        std::uint64_t Revision = 0;

        constexpr bool Valid() const noexcept { return Guid && Login && Revision; }
        constexpr bool Matches(PreparationIdentity const& current) const noexcept
        {
            return Valid() && current.Valid() && Guid == current.Guid &&
                Login == current.Login && Revision == current.Revision;
        }
    };
}
