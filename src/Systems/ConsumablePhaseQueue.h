#pragma once

#include "ConsumablePhaseIdentity.h"
#include <cstddef>
#include <cstdint>
#include <mutex>
#include <vector>

namespace NaxxramasConsumables
{
    enum class PhaseEventKind { Tick, Death };

    struct PhaseEvent
    {
        std::uint64_t Guid = 0;
        std::uint64_t Login = 0;
        std::uint32_t Diff = 0;
        PhaseEventKind Kind = PhaseEventKind::Tick;
        std::uint64_t Revision = 0;

        bool Valid() const
        {
            return Guid && Login && (Kind == PhaseEventKind::Tick ? Revision != 0 :
                (Kind == PhaseEventKind::Death && !Diff && !Revision));
        }

        bool Matches(std::uint64_t currentGuid, std::uint64_t currentLogin) const
        {
            return Valid() && Guid == currentGuid && Login == currentLogin;
        }

        bool MatchesPreparation(PreparationIdentity const& current) const
        {
            return Kind == PhaseEventKind::Tick && Valid() &&
                PreparationIdentity{Guid, Login, Revision}.Matches(current);
        }
    };

    // Prototype only: producers copy values, never native object pointers.
    // Drain on the verified world phase, outside all map workers. A consumer
    // must revalidate the login and native scope before any gameplay action.
    class ConsumablePhaseQueue
    {
    public:
        enum class Result { Queued, Invalid, Overflow };
        struct Batch
        {
            std::vector<PhaseEvent> Events;
            bool Overflowed = false;
        };

        explicit ConsumablePhaseQueue(std::size_t limit) : _limit(limit) {}

        Result Push(PhaseEvent event)
        {
            if (!event.Valid())
                return Result::Invalid;
            std::lock_guard<std::mutex> guard(_mutex);
            if (_overflow || _pending.size() >= _limit)
            {
                _overflow = true;
                return Result::Overflow;
            }
            _pending.push_back(event);
            return Result::Queued;
        }

        Batch Take()
        {
            Batch batch;
            {
                std::lock_guard<std::mutex> guard(_mutex);
                batch.Events.swap(_pending);
                batch.Overflowed = _overflow;
                _overflow = false;
            }
            // Never execute a partial overflowed phase as if it were complete.
            // Native overflow recovery/diagnostics require separate review.
            if (batch.Overflowed)
                batch.Events.clear();
            return batch;
        }

    private:
        std::size_t const _limit;
        std::mutex _mutex;
        std::vector<PhaseEvent> _pending;
        bool _overflow = false;
    };
}
