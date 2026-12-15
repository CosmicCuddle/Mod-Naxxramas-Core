#pragma once

#include <cstdint>
#include <mutex>
#include <unordered_map>
#include <vector>

namespace NaxxramasConsumables
{
    // Value-only state. No native Player, Group or Map callbacks under the lock.
    template<class Guid>
    class ConsumableValueState
    {
    public:
        std::uint64_t Remaining(Guid guid, std::uint64_t now)
        {
            std::lock_guard<std::mutex> guard(_mutex);
            auto itr = _cooldowns.find(guid);
            if (itr == _cooldowns.end())
                return 0;
            if (itr->second <= now)
            {
                _cooldowns.erase(itr);
                return 0;
            }
            return itr->second - now;
        }

        void Start(Guid guid, std::uint64_t until)
        {
            std::lock_guard<std::mutex> guard(_mutex);
            _cooldowns[guid] = until;
        }

        void Reset(std::vector<Guid> const& guids)
        {
            std::lock_guard<std::mutex> guard(_mutex);
            for (Guid guid : guids)
                _cooldowns.erase(guid);
        }

        // Returns true only on an observed alive-to-dead transition.
        bool ObserveAlive(Guid guid, bool alive)
        {
            std::lock_guard<std::mutex> guard(_mutex);
            auto const inserted = _alive.emplace(guid, alive);
            if (inserted.second)
                return false;
            bool const died = inserted.first->second && !alive;
            inserted.first->second = alive;
            return died;
        }

        void ForgetAlive(Guid guid)
        {
            std::lock_guard<std::mutex> guard(_mutex);
            _alive.erase(guid);
            // Keep the cooldown across logout, as before.
        }

    private:
        std::mutex _mutex;
        std::unordered_map<Guid, std::uint64_t> _cooldowns;
        std::unordered_map<Guid, bool> _alive;
    };
}
