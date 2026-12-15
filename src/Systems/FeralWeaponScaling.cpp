// Naxxramas Core - Feral Weapon Scaling (paired Package B candidate).
// Credit: CosmicCuddle. Requires the separate AzerothCore AP seam.
#include "FeralWeaponScalingRefreshPolicy.h"
#include "Config.h"
#include "Log.h"
#include "Player.h"
#include "ScriptMgr.h"
#include <string>

#if __has_include("IndividualProgression.h")
#include "IndividualProgression.h"
#define NAXXRAMAS_FAP_HAS_IP 1
#else
#define NAXXRAMAS_FAP_HAS_IP 0
#endif

namespace
{
    namespace Fap = NaxxramasFeralWeaponScaling;
    // Written only at startup, before players enter the world. No hot reload.
    // Until configuration is loaded, and on invalid configuration, native only.
    Fap::Profiles ActiveProfiles{};
    bool LevelCurveEnabled = false;
    constexpr char RefreshKey[] = "NaxxramasCore.FeralWeaponScaling.Refresh";

    struct RefreshState : DataMap::Base
    {
        Fap::RefreshClock clock;
    };

    Fap::Era ResolveEra(Player* player)
    {
#if NAXXRAMAS_FAP_HAS_IP
        if (player && player->IsInWorld() && sIndividualProgression->enabled)
            return Fap::ResolveLimitedEra(sIndividualProgression->GetEffectiveProgression(player),
                sIndividualProgression->progressionLimit);
#else
        (void)player;
#endif
        return Fap::Era::Unknown;
    }

    bool NeedsCheck(Player* player)
    {
        if (!player || !player->IsInWorld() || player->IsBeingTeleported() ||
            !player->IsClass(CLASS_DRUID, CLASS_CONTEXT_STATS))
            return false;
        auto const form = player->GetShapeshiftForm();
        return player->GetAppliedAdditionalFeralWeaponAP() != 0 ||
            (player->GetAppliedFeralWeaponDps() > 0.0f &&
             (form == FORM_CAT || form == FORM_BEAR || form == FORM_DIREBEAR));
    }

    void Refresh(Player* player)
    {
        if (Fap::NeedsRefresh(player->GetAppliedAdditionalFeralWeaponAP(), player->CalculateAdditionalFeralWeaponAP()))
            player->UpdateAttackPowerAndDamage();
    }

    class FeralWeaponScalingWorldScript final : public WorldScript
    {
    public:
        FeralWeaponScalingWorldScript() : WorldScript("NaxxramasFeralWeaponScalingConfig", { WORLDHOOK_ON_STARTUP }) { }

        void OnStartup() override
        {
            std::array<std::string, 3> storage;
            Fap::RawProfiles raw;
            for (std::size_t i = 0; i < storage.size(); ++i)
            {
                // ConfigMgr returns the supplied default when the key is absent.
                storage[i] = sConfigMgr->GetOption<std::string>(std::string(Fap::ConfigKeys[i]), "0.5", false);
                raw[i] = std::string_view(storage[i]);
            }
            auto const parsed = Fap::ParseProfiles(raw);
            if (!parsed.values)
            {
                ActiveProfiles = {};
                LOG_ERROR("server.worldserver", "Feral Weapon Scaling: invalid coefficient for {}; native FAP only until corrected and restarted", std::string(*parsed.invalidKey));
                return;
            }
            ActiveProfiles = *parsed.values;
            LevelCurveEnabled = sConfigMgr->GetOption<bool>("NaxxramasCore.FeralWeaponScaling.LevelCurve.Enabled", false, false);
            LOG_INFO("server.worldserver", "Feral Weapon Scaling: optional Vanilla level curve {}", LevelCurveEnabled ? "enabled" : "disabled");
#if !NAXXRAMAS_FAP_HAS_IP
            LOG_ERROR("server.worldserver", "Feral Weapon Scaling: Individual Progression public header unavailable; native FAP only");
#endif
        }
    };

    class FeralWeaponScalingPlayerScript final : public PlayerScript
    {
    public:
        FeralWeaponScalingPlayerScript() : PlayerScript("NaxxramasFeralWeaponScaling", {
            PLAYERHOOK_ON_CALCULATE_ADDITIONAL_FERAL_WEAPON_AP, PLAYERHOOK_ON_LOGIN, PLAYERHOOK_ON_AFTER_UPDATE }) { }

        void OnPlayerCalculateAdditionalFeralWeaponAP(Player* player, float appliedDps, uint32& additionalAP) override
        {
            // Core supplies eligible ordinary mainhand DPS for applied melee forms
            // or prospective Feral item scoring. Both use this same policy.
            // No item pointer, damage multiplier or native AP mutation.
            additionalAP = player ? Fap::AdditionalFap(appliedDps,
                Fap::EffectiveCoefficient(ActiveProfiles, ResolveEra(player), player->GetLevel(), LevelCurveEnabled)) : 0;
        }

        void OnPlayerLogin(Player* player) override
        {
            if (NeedsCheck(player))
                Refresh(player);
        }

        void OnPlayerAfterUpdate(Player* player, uint32 elapsed) override
        {
            if (!NeedsCheck(player))
                return;
            // Progression or entitlement can change without a stat/equip event.
            // The timer lives with Player; no shared map or retained raw pointer.
            auto* state = player->CustomData.GetDefault<RefreshState>(RefreshKey);
            if (state->clock.Due(elapsed))
                Refresh(player);
        }
    };
}

void AddFeralWeaponScalingScripts()
{
    new FeralWeaponScalingWorldScript();
    new FeralWeaponScalingPlayerScript();
}
