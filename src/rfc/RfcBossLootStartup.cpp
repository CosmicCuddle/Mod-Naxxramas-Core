// CosmicCuddle — OWNER-APPROVED PRIVATE STAGE 2 LOOT PLAYTEST ONLY.
// Never merge this activation into a stable release.
// Operator must verify the fresh backup, matched DBCs, SQL and installed
// source before starting this build. These booleans represent that approval,
// not an automated claim that the assets or gameplay have been validated.
#include "RfcBossLootProvider.h"

void AddRfcBossAreaSpellScripts();
void AddRfcSetLootScripts(bool enabled);
void AddRfcSetProcScripts();

void AddRfcBossLootReviewScripts()
{
    new Naxxramas::Rfc::BossLootProvider(Naxxramas::Rfc::Activation{true, true});
    AddRfcBossAreaSpellScripts();
    // Stage 3 assets and SQL are still review candidates. Keep rate offers
    // disabled until the complete matched package is approved for testing.
    AddRfcSetLootScripts(false);
    AddRfcSetProcScripts();
}
