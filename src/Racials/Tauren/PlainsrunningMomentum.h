#ifndef NAXXRAMAS_PLAINSRUNNING_MOMENTUM_H
#define NAXXRAMAS_PLAINSRUNNING_MOMENTUM_H
#include <algorithm>
#include <cstdint>

// Naxxramas native Core development candidate. Credit: CosmicCuddle.
// Pure timing model; caller must classify actual travel and reset events.
namespace Plainsrunning
{
enum class Rank : uint8_t { None, Basic, Greater };
enum class Activity : uint8_t { Running, RunningInCombat, Stationary, Reset };
struct Rules { uint32_t interval, gain, cap, grace, decay; };
constexpr Rules GetRules(Rank rank, bool swiftTravel = false)
{
    // Bonus units are half percentage points, times are milliseconds.
    return rank == Rank::Basic ? Rules{4000,1,30,5000,6} :
           rank == Rank::Greater ? (swiftTravel ? Rules{3000,8,40,10000,2} : Rules{5000,4,120,10000,2}) : Rules{0,0,0,0,0};
}
// Cumulative loss in half-points; use half-milliseconds for exact band boundaries.
constexpr uint32_t GreaterLoss(uint64_t ms)
{
    uint64_t budget = ms > 10000 ? (ms - 10000) * 2 : 0;
    uint32_t lost = 0;
    for (uint32_t rate = 1; rate <= 32; rate *= 2)
    {
        if (budget < 20000 / rate)
            return lost + static_cast<uint32_t>(budget * rate / 1000);
        budget -= 20000 / rate;
        lost += 20;
    }
    return lost;
}
class Momentum
{
public:
    void Clear() { _bonus = 0; _running = 0; _stopped = 0; }
    uint32_t BonusHalfPoints() const { return _bonus; }
    float BonusPercent() const { return _bonus * 0.5f; }
    // Greater renews grace on observed running; Basic still requires a full interval.
    void Advance(Rank rank, Activity activity, uint32_t elapsed, bool swiftTravel = false)
    {
        swiftTravel = swiftTravel && rank == Rank::Greater;
        if (rank != _rank || swiftTravel != _swiftTravel) { Clear(); _rank = rank; _swiftTravel = swiftTravel; }
        if (rank == Rank::None || activity == Activity::Reset) { Clear(); return; }
        if (!elapsed) return;
        Rules const r = GetRules(rank, swiftTravel);
        if (activity == Activity::RunningInCombat)
        {
            // No banked acceleration while fleeing. Actual movement renews Greater grace.
            _running = 0;
            if (rank == Rank::Greater) _stopped = 0;
            else Clear();
            return;
        }
        if (activity == Activity::Running)
        {
            if (rank == Rank::Greater) _stopped = 0;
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
            uint64_t loss = rank == Rank::Greater ? GreaterLoss(next) - GreaterLoss(_stopped) : (decayTicks(next)-decayTicks(_stopped))*r.decay;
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
