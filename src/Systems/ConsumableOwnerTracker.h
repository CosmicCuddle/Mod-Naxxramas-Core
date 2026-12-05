#pragma once

#include <atomic>
#include <memory>
#include <mutex>
#include <unordered_map>
#include <utility>

namespace NaxxramasConsumables
{
    // Owner-exclusive tracker access, without holding the registry mutex across
    // native game work or tracker destruction. The registry outlives all leases.
    template<class Guid, class Tracker>
    class ConsumableOwnerTracker
    {
        struct Slot
        {
            std::atomic<bool> Busy{false};
            std::unique_ptr<Tracker> Value;
        };

    public:
        class Lease
        {
            friend class ConsumableOwnerTracker;
            Lease(ConsumableOwnerTracker* owner, Guid guid, std::shared_ptr<Slot> slot)
                : _owner(owner), _guid(guid), _slot(std::move(slot)) {}

        public:
            Lease() = default;
            Lease(Lease const&) = delete;
            Lease& operator=(Lease const&) = delete;
            Lease(Lease&&) = default;
            Lease& operator=(Lease&&) = delete;
            ~Lease() { Release(); }

            explicit operator bool() const { return bool(_slot); }
            Tracker* Get() const { return *this ? _slot->Value.get() : nullptr; }

            // Clear the tracker but retain the owner gate until this lease ends.
            void Clear()
            {
                if (*this)
                    _slot->Value.reset();
            }

            Tracker* GetOrCreate()
            {
                if (!*this)
                    return nullptr;
                if (!_slot->Value)
                    _slot->Value = std::make_unique<Tracker>();
                return _slot->Value.get();
            }

            // Call only at a proven native lifecycle boundary, e.g. logout.
            // Destroy the old tracker while the owner remains exclusive; publish
            // removal only after destruction. No pointer from this lease survives.
            bool Retire()
            {
                if (!*this)
                    return false;
                Clear();
                {
                    std::lock_guard<std::mutex> guard(_owner->_registryMutex);
                    auto itr = _owner->_slots.find(_guid);
                    if (itr == _owner->_slots.end() || itr->second != _slot)
                        return false;
                    _owner->_slots.erase(itr);
                }
                Release();
                return true;
            }

        private:
            ConsumableOwnerTracker* _owner = nullptr;
            Guid _guid{};
            std::shared_ptr<Slot> _slot;
            void Release()
            {
                if (_slot)
                {
                    _slot->Busy.store(false, std::memory_order_release);
                    _slot.reset();
                }
            }
        };

        // Never block on an owner gate while holding the registry mutex.
        // Busy and missing both refuse admission; callers decide retry policy.
        Lease TryAcquire(Guid guid, bool create)
        {
            std::lock_guard<std::mutex> guard(_registryMutex);
            auto itr = _slots.find(guid);
            if (itr == _slots.end())
            {
                if (!create)
                    return {};
                itr = _slots.emplace(guid, std::make_shared<Slot>()).first;
            }
            auto slot = itr->second;
            bool expected = false;
            if (!slot->Busy.compare_exchange_strong(expected, true, std::memory_order_acquire,
                std::memory_order_relaxed))
                return {};
            return Lease(this, guid, std::move(slot));
        }

    private:
        std::mutex _registryMutex;
        std::unordered_map<Guid, std::shared_ptr<Slot>> _slots;
    };
}
