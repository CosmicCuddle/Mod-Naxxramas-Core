#ifndef NAXXRAMAS_PLAINSRUNNING_ANCESTRAL_RITUAL_H
#define NAXXRAMAS_PLAINSRUNNING_ANCESTRAL_RITUAL_H

#include <array>
#include <cstddef>
#include <cstdint>
#include <string>
#include <string_view>

// The Path of Shu'halo — CosmicCuddle.
// Isolated pure model; native spirit ownership and quest credit belong to the adapter.
namespace Plainsrunning::AncestralRitual
{
enum class Calling { Warrior, Hunter, Shaman, Druid };
enum class Stage : uint8_t
{
    Preparation, Earth, Winds, Children, FromEarth, UponPlains, ReturnEarth,
    TurnToAncestors, Beseech, SummonTahok, SummonKahan, SummonMahala,
    Tahok, Kahan, Mahala, BlessingTahok, BlessingKahan, BlessingMahala,
    Farewell, DepartTahok, DepartKahan, DepartMahala, Conclusion, Complete
};
struct Event { Stage stage; };
inline constexpr std::array<Event,24> Events{{
    {Stage::Preparation}, {Stage::Earth}, {Stage::Winds}, {Stage::Children},
    {Stage::FromEarth}, {Stage::UponPlains}, {Stage::ReturnEarth},
    {Stage::TurnToAncestors}, {Stage::Beseech}, {Stage::SummonTahok},
    {Stage::SummonKahan}, {Stage::SummonMahala}, {Stage::Tahok}, {Stage::Kahan},
    {Stage::Mahala}, {Stage::BlessingTahok}, {Stage::BlessingKahan},
    {Stage::BlessingMahala}, {Stage::Farewell}, {Stage::DepartTahok},
    {Stage::DepartKahan}, {Stage::DepartMahala}, {Stage::Conclusion}, {Stage::Complete}
}};
inline constexpr uint32_t SpeechGapMs=500;
inline constexpr uint32_t ArrivalMs=3000;
inline constexpr uint32_t DepartureMs=2000;

inline std::string_view ClassName(Calling calling)
{
    switch (calling)
    {
        case Calling::Warrior: return "warrior";
        case Calling::Hunter: return "hunter";
        case Calling::Shaman: return "shaman";
        case Calling::Druid: return "druid";
    }
    return {};
}
inline std::string_view Advice(Calling calling)
{
    switch (calling)
    {
        case Calling::Warrior: return "Remember that knowing when to lay down your weapon is as important as knowing when to raise it.";
        case Calling::Hunter: return "Respect the creatures of the land. Take only what you need, and honour that which sustains you.";
        case Calling::Shaman: return "Listen patiently to the spirits. Do not mistake their silence for their absence.";
        case Calling::Druid: return "The natural world has much to teach you. Respect its balance, and never seek to place yourself above it.";
    }
    return {};
}
inline std::string Speech(Stage stage, Calling calling, std::string_view name)
{
    switch (stage)
    {
        case Stage::Preparation: return "Come, young one. Before you undertake the Rite of Endurance, we must honour those who walked the plains before us.";
        case Stage::Earth: return "Earth beneath us, sky above...";
        case Stage::Winds: return "Winds that carry, fires that warm...";
        case Stage::Children: return "Hear the voices of your children.";
        case Stage::FromEarth: return "From the earth, we come.";
        case Stage::UponPlains: return "Upon the plains, we walk.";
        case Stage::ReturnEarth: return "To the earth, we return.";
        case Stage::Beseech: return "I beseech your guidance and blessing, for this young " + std::string(ClassName(calling)) + ".";
        case Stage::Tahok: return "Walk with courage, young one. Let your strength be a shield for your people, not a burden upon them. Choosing to walk the Path of Shu’halo is no easy task. May the Earth Mother guide you well.";
        case Stage::Kahan: return "Ah, a young " + std::string(ClassName(calling)) + ". " + std::string(Advice(calling)) + " Much remains for you to learn. May you find success in the Rite of Endurance.";
        case Stage::Mahala: return "Long before Thunder Bluff stood upon these plains, our people endured many hardships. Yet through all we suffered, we never abandoned our traditions. It brings me great joy to see another of our kin carrying them forward. Honour our people, young one.";
        case Stage::BlessingTahok: return "Take my blessing for your journey.";
        case Stage::BlessingKahan: return "You have my blessing for this rite.";
        case Stage::BlessingMahala: return "May the path of the Shu'halo prove you worthy.";
        case Stage::Farewell: return "We thank you, honoured ancestors, for answering our call. May you find peace in the embrace of the Earth Mother, until we are gathered together once more.";
        case Stage::Conclusion: return "The offerings have been made, and the ancestors have heard us. Your preparations are complete, " + std::string(name) + ". The Rite of Endurance awaits you. May the Earth Mother guide your path.";
        case Stage::TurnToAncestors:
        case Stage::SummonTahok: case Stage::SummonKahan: case Stage::SummonMahala:
        case Stage::DepartTahok: case Stage::DepartKahan: case Stage::DepartMahala:
        case Stage::Complete: return {};
    }
    return {};
}

// Client bubble lifetime is not exposed by the server. This deliberately
// conservative, text-length-based estimate must be calibrated in 3.3.5a.
inline uint32_t EstimatedBubbleMs(std::string_view text)
{
    uint32_t estimate=1500+80*static_cast<uint32_t>(text.size());
    return estimate < 6000 ? 6000 : estimate;
}
inline uint32_t DelayAfter(Stage stage, Calling calling, std::string_view name)
{
    auto text=Speech(stage,calling,name);
    if (!text.empty()) return EstimatedBubbleMs(text)+SpeechGapMs;
    switch (stage)
    {
        case Stage::TurnToAncestors: return 1500;
        case Stage::SummonTahok: case Stage::SummonKahan: case Stage::SummonMahala: return ArrivalMs;
        case Stage::DepartTahok: case Stage::DepartKahan: case Stage::DepartMahala: return DepartureMs;
        default: return 0;
    }
}

// One event per update, without catch-up bursts: a delayed update stretches
// the ritual rather than compressing several speeches into one instant.
// Emit returns false if the adapter cannot perform a required event.
class Timeline
{
public:
    bool Active() const { return _active; }
    void Cancel() { _active=false; _next=0; _wait=0; }

    template<class Emit>
    bool Start(bool eligible, Calling calling, std::string_view name, Emit&& emit)
    {
        if (_active || !eligible) return false;
        if (!emit(Events.front().stage)) return false;
        _active=true;
        _next=1;
        _calling=calling;
        _name=name;
        _wait=DelayAfter(Events.front().stage,_calling,_name);
        return true;
    }

    // True only after every event succeeded, including the final boundary.
    // The adapter must still validate eligibility before awarding quest credit.
    template<class Emit>
    bool Advance(uint32_t diff, bool eligible, Emit&& emit)
    {
        if (!_active) return false;
        if (!eligible) { Cancel(); return false; }
        if (diff < _wait) { _wait-=diff; return false; }
        if (!emit(Events[_next].stage)) { Cancel(); return false; }
        ++_next;
        if (_next == Events.size()) { Cancel(); return true; }
        _wait=DelayAfter(Events[_next-1].stage,_calling,_name);
        return false;
    }
private:
    bool _active=false;
    std::size_t _next=0;
    uint32_t _wait=0;
    Calling _calling=Calling::Warrior;
    std::string _name;
};
}
#endif
