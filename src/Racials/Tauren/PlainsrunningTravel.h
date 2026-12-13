#ifndef NAXXRAMAS_PLAINSRUNNING_TRAVEL_H
#define NAXXRAMAS_PLAINSRUNNING_TRAVEL_H
#include "PlainsrunningSpeed.h"
#include <cmath>

// Native Core integration candidate. Credit: CosmicCuddle.
namespace Plainsrunning
{
struct TravelSample
{
    Rank rank = Rank::None;
    bool eligible = false;
    bool groundIntent = false;
    bool airborne = false;
    uint32_t map = 0;
    float x = 0, y = 0;
    bool swiftTravel = false;
    uint32_t restrictedForm = 0;
    bool inCombat = false;
};

// Sample observed horizontal displacement, not input alone. Caller is responsible
// for authoritative eligibility, active locomotion classification and event resets.
class Travel
{
public:
    void Clear() { _momentum.Clear(); _initialized = false; _elapsed = 0; _rank = Rank::None; _swiftTravel = false; _stationaryDuringSample = false; _combatDuringSample = false; _lastWindowDistance = 0; }
    uint32_t BonusHalfPoints() const { return _momentum.BonusHalfPoints(); }
    uint32_t RestrictedForm() const { return _restrictedForm; }
    Rank CurrentRank() const { return _rank; }
    bool SwiftTravel() const { return _swiftTravel; }
    uint32_t PendingMs() const { return _elapsed; }
    double LastWindowDistance() const { return _lastWindowDistance; }
    bool Advance(TravelSample const& sample, uint32_t elapsed)
    {
        uint32_t const before = BonusHalfPoints();
        Rank const priorRank = _rank;
        if (!sample.eligible || sample.rank == Rank::None || !std::isfinite(sample.x) || !std::isfinite(sample.y))
        {
            Clear();
            return before != 0 || priorRank != Rank::None;
        }
        bool const swiftTravel = sample.swiftTravel && sample.rank == Rank::Greater;
        if (!_initialized || _restrictedForm != sample.restrictedForm || _rank != sample.rank || _swiftTravel != swiftTravel || _map != sample.map)
        {
            Clear();
            _initialized = true;
            _rank = sample.rank;
            _swiftTravel = swiftTravel;
            _restrictedForm = sample.restrictedForm;
            _map = sample.map;
            _x = sample.x; _y = sample.y;
            _stationaryDuringSample = false;
            return before != 0 || priorRank != _rank;
        }
        // Do not award travel for a stale/large update or a jump in position.
        // Limit is provisional; real Core movement/teleport events must clear state.
        if (elapsed > 2000)
        {
            Clear();
            return before != 0 || priorRank != Rank::None;
        }
        // Sample at least 250 ms; defer a no-displacement window with running intent
        // for at most one second so ordinary gaps between position packets do not reset gain.
        // No momentum is awarded before observed horizontal displacement.
        // Any observed stationary interval interrupts continuous running.
        // No elevator identity or separate timer is needed.
        _stationaryDuringSample |= !sample.groundIntent && !sample.airborne;
        _combatDuringSample |= sample.inCombat;
        _elapsed += elapsed;
        if (_elapsed < 250)
            return false;
        double const dx = double(sample.x) - _x, dy = double(sample.y) - _y;
        double const distance = std::hypot(dx, dy);
        _lastWindowDistance = distance;
        if (!_stationaryDuringSample && sample.groundIntent && !sample.airborne &&
            distance < 0.05 && _elapsed < 1000)
            return false;
        uint32_t const dt = _elapsed;
        _elapsed = 0; _x = sample.x; _y = sample.y;
        bool const stationaryWindow = _stationaryDuringSample;
        _stationaryDuringSample = false;
        bool const combatWindow = _combatDuringSample;
        _combatDuringSample = false;
        if (combatWindow && _rank == Rank::Basic)
            _momentum.Advance(_rank, Activity::RunningInCombat, dt, _swiftTravel);
        else if (stationaryWindow)
            _momentum.Advance(_rank, Activity::Stationary, dt, _swiftTravel);
        else if (distance > 20.0 * dt / 1000.0 + 2.0)
            _momentum.Advance(_rank, Activity::Reset, 0, _swiftTravel);
        else if (sample.airborne)
            return false; // Hold existing momentum; do not grant travel while airborne.
        else if (sample.groundIntent && distance >= 0.05)
            _momentum.Advance(_rank, combatWindow ? Activity::RunningInCombat : Activity::Running, dt, _swiftTravel);
        else
            _momentum.Advance(_rank, Activity::Stationary, dt, _swiftTravel);
        return before != BonusHalfPoints();
    }
private:
    Momentum _momentum;
    Rank _rank = Rank::None;
    bool _initialized = false, _stationaryDuringSample = false, _combatDuringSample = false, _swiftTravel = false;
    uint32_t _restrictedForm = 0, _map = 0, _elapsed = 0;
    float _x = 0, _y = 0;
    double _lastWindowDistance = 0;
};
}
#endif
