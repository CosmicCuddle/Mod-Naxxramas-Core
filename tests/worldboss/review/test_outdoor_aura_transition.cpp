#include "OutdoorAuraTransitionPolicy.h"
#include <array>
#include <cstdlib>
#include <iostream>
using namespace CS01OutdoorReview;

int main()
{
    unsigned checks = 0, permitted = 0;
    auto check = [&](bool ok) { ++checks; if (!ok) std::abort(); };
    for (auto previous : {Previous::None, Previous::Outdoor, Previous::Instance, Previous::Unknown})
    for (bool complete : {false, true})
    for (bool nullData : {false, true})
    for (std::size_t size = 0; size <= 8; ++size)
    {
        unsigned combinations = 1;
        for (std::size_t i = 0; i < size; ++i) combinations *= 3;
        for (unsigned n = 0; n < combinations; ++n)
        {
            std::array<Observation, 8> states{};
            unsigned digits = n;
            for (std::size_t i = 0; i < size; ++i)
            {
                states[i] = static_cast<Observation>(digits % 3);
                digits /= 3;
            }
            bool const validInput = complete && (!size || !nullData);
            bool const expected = validInput && (previous == Previous::Outdoor ||
                (previous == Previous::None && size == 0) ||
                (previous == Previous::Instance && n == 0));
            auto before = states;
            auto actual = CheckOutdoorTransition(previous, complete,
                nullData ? nullptr : states.data(), size);
            check((actual == AuraDecision::Permit) == expected);
            check(states == before);
            if (actual == AuraDecision::Permit) ++permitted;
        }
    }
    // A missing record and an unknown observation must not be confused.
    Observation bad = static_cast<Observation>(99);
    check(CheckOutdoorTransition(Previous::Instance, true, &bad, 1) == AuraDecision::Defer);
    check(CheckOutdoorTransition(static_cast<Previous>(99), true, nullptr, 0) == AuraDecision::Defer);
    std::cout << checks << " checks; " << permitted << " permitted matrix cases\n";
}
