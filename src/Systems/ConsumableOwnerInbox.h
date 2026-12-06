#pragma once
#include <array>
#include <cstddef>
#include <cstdint>

namespace NaxxramasConsumables
{
    // Access only under the preparation's owner lease. Keep individual tick
    // durations: merging them can change retry and one-shot timer behavior.
    template<std::size_t Capacity>
    class ConsumableOwnerInbox
    {
        static_assert(Capacity > 0, "Inbox requires positive capacity");
    public:
        enum class Result { Queued, Overflowed, Suspended };
        struct Batch
        {
            std::array<std::uint32_t, Capacity> Ticks{};
            std::size_t Count = 0;
            bool Fault = false;
        };
        Result Push(std::uint32_t diff) noexcept
        {
            if (_suspended)
                return Result::Suspended;
            if (_count == Capacity)
            {
                _suspended = true;
                _faultPending = true;
                _count = 0;
                return Result::Overflowed;
            }
            _ticks[_count++] = diff;
            return Result::Queued;
        }
        Batch Take() noexcept
        {
            Batch batch;
            batch.Fault = _faultPending;
            _faultPending = false;
            if (!_suspended)
            {
                batch.Ticks = _ticks;
                batch.Count = _count;
            }
            _count = 0;
            return batch;
        }
        bool Suspended() const noexcept { return _suspended; }
        // Only on installation of a new preparation revision.
        void Reset() noexcept
        {
            _count = 0;
            _suspended = false;
            _faultPending = false;
        }
    private:
        std::array<std::uint32_t, Capacity> _ticks{};
        std::size_t _count = 0;
        bool _suspended = false;
        bool _faultPending = false;
    };
}
