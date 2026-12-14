#ifndef NAXXRAMAS_PLAINSRUNNING_CEREMONY_H
#define NAXXRAMAS_PLAINSRUNNING_CEREMONY_H
#include <array>
#include <cstdint>
#include <utility>

// Pure per-participant timeline. CosmicCuddle. No global NPC timer or native side effects.
namespace Plainsrunning
{
constexpr uint32_t CeremonyQuest = 91002;
constexpr uint32_t CeremonyCredit = 91001;
constexpr std::array<uint32_t, 9> CeremonyTimes{{0,10000,20000,30000,45000,55000,65000,80000,90000}};

class Ceremony
{
public:
    bool Active() const { return _active; }
    void Cancel() { _active = false; _elapsed = 0; _next = 0; }

    // Emit receives a zero-based timeline stage. The adapter must privately deliver
    // its text, including stage 8, and grant credit only after a successful final stage.
    template<class Emit>
    bool Start(bool eligible, Emit&& emit)
    {
        if (_active || !eligible)
            return false;
        _active = true;
        _elapsed = 0;
        _next = 1;
        emit(0);
        return true;
    }

    // Validate participant, elder identity, quest and range before EVERY advance,
    // including zero-time ticks and the final boundary. False cancels without credit.
    // Return true exactly once per completed attempt. No persistence across logout.
    template<class Emit>
    bool Advance(uint32_t diff, bool eligible, Emit&& emit)
    {
        if (!_active)
            return false;
        if (!eligible)
        {
            Cancel();
            return false;
        }
        const uint32_t remaining = CeremonyTimes.back() - _elapsed;
        _elapsed += diff < remaining ? diff : remaining;
        while (_next < CeremonyTimes.size() && _elapsed >= CeremonyTimes[_next])
        {
            const auto stage = _next++;
            emit(stage);
        }
        if (_next == CeremonyTimes.size())
        {
            Cancel();
            return true;
        }
        return false;
    }
private:
    bool _active = false;
    uint32_t _elapsed = 0;
    std::size_t _next = 0;
};
}
#endif
