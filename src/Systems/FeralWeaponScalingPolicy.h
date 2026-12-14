// Naxxramas Core - Feral Weapon Scaling, isolated Package A.
// Pure policy only: no Player, Item, IP, ConfigMgr or script dependencies.
// The caller must establish effective progression and weapon eligibility.
#pragma once

#include <array>
#include <charconv>
#include <cmath>
#include <cstdint>
#include <optional>
#include <string_view>
#include <system_error>

namespace NaxxramasFeralWeaponScaling
{
    inline constexpr std::array<std::string_view, 3> ConfigKeys = {
        "NaxxramasCore.FeralWeaponScaling.Vanilla",
        "NaxxramasCore.FeralWeaponScaling.TBC",
        "NaxxramasCore.FeralWeaponScaling.WotLK"
    };
    inline constexpr double DefaultCoefficient = 0.5;
    inline constexpr double MaxCoefficient = 1.2; // provisional review limit
    inline constexpr std::uint32_t NativeThreshold = 767;

    enum class Era { Vanilla, TBC, WotLK, Unknown };

    // Supply only an authoritative, in-world effective stage after IP policy.
    // Missing/unknown is NOT stage zero. No level or raw quest inference here.
    inline Era FromEffectiveStage(std::optional<unsigned> stage)
    {
        if (!stage || *stage > 18)
            return Era::Unknown;
        if (*stage < 8)
            return Era::Vanilla;
        if (*stage < 13)
            return Era::TBC;
        return Era::WotLK;
    }

    inline bool ValidCoefficient(double value)
    {
        return std::isfinite(value) && value >= 0.0 && value <= MaxCoefficient;
    }

    using RawProfiles = std::array<std::optional<std::string_view>, 3>;
    using Profiles = std::array<double, 3>;

    // Missing option uses the default. Present but invalid is an error, never
    // silently converted to a default or clamped. No partial profile is returned.
    inline std::optional<double> ParseCoefficient(std::optional<std::string_view> raw)
    {
        if (!raw)
            return DefaultCoefficient;
        auto value = *raw;
        constexpr std::string_view whitespace = " \t\r\n";
        auto first = value.find_first_not_of(whitespace);
        if (first == std::string_view::npos)
            return std::nullopt;
        value = value.substr(first, value.find_last_not_of(whitespace) - first + 1);
        double coefficient = 0.0;
        auto parsed = std::from_chars(value.data(), value.data() + value.size(), coefficient,
                                      std::chars_format::general);
        if (parsed.ec != std::errc{} || parsed.ptr != value.data() + value.size() ||
            !ValidCoefficient(coefficient))
            return std::nullopt;
        return coefficient;
    }

    struct ProfileResult
    {
        std::optional<Profiles> values;
        std::optional<std::string_view> invalidKey;
    };

    inline ProfileResult ParseProfiles(RawProfiles const& raw)
    {
        Profiles values{};
        for (std::size_t i = 0; i < values.size(); ++i)
        {
            auto value = ParseCoefficient(raw[i]);
            if (!value)
                return {std::nullopt, ConfigKeys[i]};
            values[i] = *value;
        }
        return {values, std::nullopt};
    }

    inline double CoefficientFor(Profiles const& profiles, Era era)
    {
        switch (era)
        {
            case Era::Vanilla: return profiles[0];
            case Era::TBC: return profiles[1];
            case Era::WotLK: return profiles[2];
            default: return 0.0;
        }
    }

    // Additional AP only; never replace native FAP. Ordinary fixed-DPS weapons
    // only; caller excludes unsupported scaling items and non-feral situations.
    // Use native float DPS multiplication, then truncate the nonnegative result.
    // Cap before converting to an integer (including huge finite DPS).
    inline std::uint32_t AdditionalFap(float weaponDps, double coefficient)
    {
        if (!std::isfinite(weaponDps) || weaponDps <= 0.0f ||
            !ValidCoefficient(coefficient) || coefficient == 0.0)
            return 0;
        auto missing = weaponDps >= 55.0f
            ? NativeThreshold
            : static_cast<std::uint32_t>(std::fmin(weaponDps * 14.0f,
                                                    static_cast<float>(NativeThreshold)));
        return static_cast<std::uint32_t>(std::floor(static_cast<double>(missing) * coefficient));
    }
}
