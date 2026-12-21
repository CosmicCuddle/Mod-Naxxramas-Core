// CosmicCuddle — RFC Stage 2 isolated registration and read-only startup audit.
// This candidate cannot enable the replacement loot provider.
#include "RfcBossLootProvider.h"
#include "Config.h"
#include "Log.h"
#include "ScriptDefines/WorldScript.h"

namespace Naxxramas::Rfc
{
class BossLootStartupAudit final : public WorldScript
{
public:
    BossLootStartupAudit() : WorldScript("Naxxramas_RfcBossLootStartupAudit", {WORLDHOOK_ON_STARTUP}) {}

    void OnStartup() override
    {
        if (!sConfigMgr->GetOption<bool>("NaxxramasCore.RFC.BossLoot.ReadinessAudit", false))
            return;

        bool const loadedDataPassed = BossLootProvider::CheckLoadedBossData();
        LOG_INFO("server.loading",
            "RFC boss loot read-only loaded-data audit: {}; replacement DISABLED (asset and gameplay validation pending).",
            loadedDataPassed ? "PASS" : "NOT READY");
    }
};
}

void AddRfcBossLootReviewScripts()
{
    // No runtime setting can turn either activation gate on in this candidate.
    new Naxxramas::Rfc::BossLootProvider(Naxxramas::Rfc::Activation{});
    new Naxxramas::Rfc::BossLootStartupAudit();
}
