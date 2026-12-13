#ifndef NAXXRAMAS_PLAINSRUNNING_MOMENTUM_H
#define NAXXRAMAS_PLAINSRUNNING_MOMENTUM_H
#include <algorithm>
#include <cstdint>

// Naxxramas native Core development candidate. Credit: CosmicCuddle.
// Pure timing model; caller must classify actual travel and reset events.
namespace Plainsrunning
{
enum class Rank : uint8_t { None, Basic, Greater };
enum class Activity : uint8_t { Running, Stationary, Reset };
struct Rules { uint32_t interval, gain, cap, grace, decay; };
constexpr Rules GetRules(Rank rank, bool swiftTravel = false)
{
    // Bonus units are half percentage points, times are milliseconds.
    return rank == Rank::Basic ? Rules{4000,1,30,5000,6} :
           rank == Rank::Greater ? (swiftTravel ? Rules{3000,8,40,30000,4} : Rules{5000,4,120,30000,4}) : Rules{0,0,0,0,0};
}
class Momentum
{
public:
    void Clear() { _bonus = 0; _running = 0; _stopped = 0; }
    uint32_t BonusHalfPoints() const { return _bonus; }
    float BonusPercent() const { return _bonus * 0.5f; }
    // An uninterrupted gain interval renews grace; short movement taps do not.
    // The candidate intentionally discards partial gain progress on stopping.
    // This policy must be reviewed before integration.
    void Advance(Rank rank, Activity activity, uint32_t elapsed, bool swiftTravel = false)
    {
        swiftTravel = swiftTravel && rank == Rank::Greater;
        if (rank != _rank || swiftTravel != _swiftTravel) { Clear(); _rank = rank; _swiftTravel = swiftTravel; }
        if (rank == Rank::None || activity == Activity::Reset) { Clear(); return; }
        if (!elapsed) return;
        Rules const r = GetRules(rank, swiftTravel);
        if (activity == Activity::Running)
        {
            uint64_t total = uint64_t(_running) + elapsed;
            uint64_t gains = total / r.interval;
            _running = total % r.interval;
            if (gains)
            {
                _bonus = static_cast<uint32_t>(std::min<uint64_t>(r.cap, uint64_t(_bonus) + gains * r.gain));
                _stopped = 0;
            }
        }
        else
        {
            _running = 0;
            // Bound accumulated stationary time at the longest useful decay period.
            uint64_t limit = uint64_t(r.grace) + ((r.cap + r.decay - 1) / r.decay) * 1000ULL;
            uint64_t next = std::min(limit, uint64_t(_stopped) + elapsed);
            auto decayTicks = [r](uint64_t t) { return t > r.grace ? (t-r.grace)/1000 : 0; };
            uint64_t loss = (decayTicks(next)-decayTicks(_stopped))*r.decay;
            _bonus = loss >= _bonus ? 0 : _bonus - static_cast<uint32_t>(loss);
            _stopped = static_cast<uint32_t>(next);
        }
    }
private:
    Rank _rank = Rank::None;
    bool _swiftTravel = false;
    uint32_t _bonus = 0, _running = 0, _stopped = 0;
};
}
#endif
