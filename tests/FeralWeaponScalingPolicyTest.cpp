// Standalone Package A test; no AzerothCore build, databases or runtime.
#include "../src/Systems/FeralWeaponScalingPolicy.h"
#include <cstdlib>
#include <iostream>
#include <limits>

namespace Fap = NaxxramasFeralWeaponScaling;

static unsigned checks = 0;
static void Check(bool passed, int line)
{
    ++checks;
    if (!passed)
    {
        std::cerr << "Failed at line " << line << " (check " << checks << ")\n";
        std::exit(EXIT_FAILURE);
    }
}
#define CHECK(...) Check(static_cast<bool>((__VA_ARGS__)), __LINE__)

int main()
{
    using Fap::Era;
    CHECK(Fap::FromEffectiveStage(std::nullopt) == Era::Unknown);
    CHECK(Fap::FromEffectiveStage(19) == Era::Unknown);
    CHECK(Fap::FromEffectiveStage(std::numeric_limits<unsigned>::max()) == Era::Unknown);
    for (unsigned stage = 0; stage <= 18; ++stage)
        CHECK(Fap::FromEffectiveStage(stage) == (stage < 8 ? Era::Vanilla : stage < 13 ? Era::TBC : Era::WotLK));

    auto defaults = Fap::ParseProfiles({});
    CHECK(defaults.values && !defaults.invalidKey);
    CHECK(*defaults.values == Fap::Profiles{0.5, 0.5, 0.5});
    auto profiles = Fap::ParseProfiles({"0.25", " 0.75\t", "1.2"});
    CHECK(profiles.values && !profiles.invalidKey);
    CHECK(Fap::CoefficientFor(*profiles.values, Era::Vanilla) == 0.25);
    CHECK(Fap::CoefficientFor(*profiles.values, Era::TBC) == 0.75);
    CHECK(Fap::CoefficientFor(*profiles.values, Era::WotLK) == 1.2);
    CHECK(Fap::CoefficientFor(*profiles.values, Era::Unknown) == 0.0);
    CHECK(Fap::CoefficientFor(*profiles.values, static_cast<Era>(99)) == 0.0);
    CHECK(Fap::ParseCoefficient("0") == 0.0);
    CHECK(Fap::ParseCoefficient(".5") == 0.5);
    CHECK(Fap::ParseCoefficient("5e-1") == 0.5);
    CHECK(Fap::ParseCoefficient("1.2") == 1.2);
    CHECK(Fap::ParseCoefficient(std::nullopt) == 0.5);
    for (auto invalid : {"", " ", "bad", "0.5x", "0.5 0.6", "-0.1", "1.20001", "nan", "inf", "-inf", "1e999", "0,5", "0x1p0"})
    {
        CHECK(!Fap::ParseCoefficient(invalid));
        for (std::size_t i = 0; i < 3; ++i)
        {
            Fap::RawProfiles raw = {"0.25", "0.75", "1"};
            raw[i] = invalid;
            auto rejected = Fap::ParseProfiles(raw);
            CHECK(!rejected.values && rejected.invalidKey == Fap::ConfigKeys[i]);
        }
    }

    // Optional level curve: exact baseline when disabled, full strength at cap,
    // later eras unchanged and no custom FAP for unknown progression.
    Fap::Profiles const trial{0.5, 0.75, 1.0};
    CHECK(Fap::EffectiveCoefficient(trial, Era::Vanilla, 1, true) == 0.25);
    CHECK(Fap::EffectiveCoefficient(trial, Era::Vanilla, 10, true) == 0.25);
    CHECK(Fap::EffectiveCoefficient(trial, Era::Vanilla, 11, true) == 0.255);
    CHECK(Fap::EffectiveCoefficient(trial, Era::Vanilla, 60, true) == 0.5);
    CHECK(Fap::EffectiveCoefficient(trial, Era::Vanilla, 80, true) == 0.5);
    CHECK(Fap::AdditionalFap(6.5f, Fap::EffectiveCoefficient(trial, Era::Vanilla, 11, true)) == 23);
    CHECK(Fap::AdditionalFap(6.5f, Fap::EffectiveCoefficient(trial, Era::Vanilla, 11, false)) == 45);
    CHECK(Fap::AdditionalFap(95.2632f, Fap::EffectiveCoefficient(trial, Era::Vanilla, 60, true)) == 383);
    for (unsigned level = 0; level <= 100; ++level)
    {
        CHECK(Fap::EffectiveCoefficient(trial, Era::Vanilla, level, false) == 0.5);
        CHECK(Fap::EffectiveCoefficient(trial, Era::TBC, level, true) == 0.75);
        CHECK(Fap::EffectiveCoefficient(trial, Era::WotLK, level, true) == 1.0);
        CHECK(Fap::EffectiveCoefficient(trial, Era::Unknown, level, true) == 0.0);
        CHECK(Fap::EffectiveCoefficient(Fap::Profiles{}, Era::Vanilla, level, true) == 0.0);
        CHECK(Fap::EffectiveCoefficient(trial, Era::Vanilla, level, true) >= 0.25);
        CHECK(Fap::EffectiveCoefficient(trial, Era::Vanilla, level, true) <= 0.5);
        if (level)
            CHECK(Fap::EffectiveCoefficient(trial, Era::Vanilla, level, true) >=
                  Fap::EffectiveCoefficient(trial, Era::Vanilla, level - 1, true));
    }

    CHECK(Fap::AdditionalFap(29.0f, 0.5) == 203);
    CHECK(Fap::AdditionalFap(29.0f, 0.75) == 304);
    CHECK(Fap::AdditionalFap(95.2632f, 0.5) == 383);
    CHECK(Fap::AdditionalFap(95.2632f, 0.75) == 575);
    CHECK(Fap::AdditionalFap(95.2632f, 1.2) == 920);
    CHECK(Fap::AdditionalFap(0.01f, 1.0) == 0);
    CHECK(Fap::AdditionalFap(std::numeric_limits<float>::max(), 1.2) == 920);
    for (float invalid : {0.0f, -1.0f, std::numeric_limits<float>::infinity(), -std::numeric_limits<float>::infinity(), std::numeric_limits<float>::quiet_NaN()})
        CHECK(Fap::AdditionalFap(invalid, 0.5) == 0);
    for (double invalid : {-0.1, 1.21, std::numeric_limits<double>::infinity(), std::numeric_limits<double>::quiet_NaN()})
        CHECK(Fap::AdditionalFap(29.0f, invalid) == 0);

    // Compare the capped increment with independent native-threshold arithmetic.
    // Quarter-DPS grid is exactly representable as float. Include both sides
    // of the 767 threshold, low DPS, and much higher future weapon DPS.
    for (double p : {0.0, 0.25, 0.35, 0.5, 0.75, 1.0, 1.2})
    {
        std::uint32_t previous = 0;
        for (unsigned q = 0; q <= 20000; ++q)
        {
            float dps = q / 4.0f;
            auto raw = q * 14 / 4;
            auto native = raw > 767 ? raw - 767 : 0;
            auto bonus = Fap::AdditionalFap(dps, p);
            CHECK(bonus == static_cast<std::uint32_t>((raw - native) * p));
            CHECK(bonus >= previous);
            CHECK(bonus <= static_cast<std::uint32_t>(767 * p));
            CHECK(native + bonus >= native);
            previous = bonus;
        }
    }
    std::cout << checks << " checks passed\n";
}
