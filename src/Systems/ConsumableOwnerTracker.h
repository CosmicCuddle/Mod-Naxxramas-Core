#pragma once

#include <memory>
#include <mutex>
#include <unordered_map>
#include <utility>

namespace NaxxramasConsumables
{
    // All slot admission and retirement flags are protected by the registry
    // mutex. Tracker access belongs exclusively to a move-only lease. The
    // registry must outlive all leases and calls.
    template<class Guid, class Tracker>
    class ConsumableOwnerTracker
    {
        struct Slot
        {
            bool Busy = false;
            bool Retiring = false;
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
            void Clear() { if (*this) _slot->Value.reset(); }

            Tracker* GetOrCreate()
            {
                if (!*this)
                    return nullptr;
                if (!_slot->Value)
                    _slot->Value = std::make_unique<Tracker>();
                return _slot->Value.get();
            }

            bool Retire()
            {
                if (!*this)
                    return false;
                _owner->RequestRetire(_guid);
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
                    _owner->Release(_guid, std::move(_slot));
            }
        };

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
            if (slot->Busy || slot->Retiring)
                return {};
            slot->Busy = true;
            return Lease(this, guid, std::move(slot));
        }

        // A busy lease must complete before retirement. This protects tracker
        // storage, not the native Player/session lifetime or stale GUID callers.
        // Never wait for a lease in a logout or reentrant callback.
        bool RequestRetire(Guid guid)
        {
            std::shared_ptr<Slot> slot;
            {
                std::lock_guard<std::mutex> guard(_registryMutex);
                auto itr = _slots.find(guid);
                if (itr == _slots.end())
                    return false;
                slot = itr->second;
                slot->Retiring = true;
                if (slot->Busy)
                    return true;
                slot->Busy = true;
            }
            Release(guid, std::move(slot));
            return true;
        }

    private:
        void Release(Guid guid, std::shared_ptr<Slot> slot)
        {
            {
                std::lock_guard<std::mutex> guard(_registryMutex);
                if (!slot->Retiring)
                {
                    slot->Busy = false;
                    return;
                }
            }
            // Keep admission closed until the entire destructor has returned.
            // Native cleanup can reenter this registry, so do not lock here.
            slot->Value.reset();
            {
                std::lock_guard<std::mutex> guard(_registryMutex);
                auto itr = _slots.find(guid);
                if (itr != _slots.end() && itr->second == slot)
                    _slots.erase(itr);
            }
        }

        std::mutex _registryMutex;
        std::unordered_map<Guid, std::shared_ptr<Slot>> _slots;
    };
}
