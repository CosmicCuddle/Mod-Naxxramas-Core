// CosmicCuddle — OWNER-APPROVED PRIVATE STAGE 2/3 PLAYTEST ONLY.
// Never merge this activation into a stable release.
// Operator must verify the fresh backup, matched DBCs, SQL and installed
// source before starting this build. These booleans represent that approval,
// not an automated claim that the assets or gameplay have been validated.
#include "RfcBossLootProvider.h"

void AddRfcBossAreaSpellScripts();
void AddRfcSetLootScripts(bool enabled, bool remainingEnabled);
void AddRfcSetProcScripts();

void AddRfcBossLootReviewScripts()
{
    new Naxxramas::Rfc::BossLootProvider(Naxxramas::Rfc::Activation{true, true});
    AddRfcBossAreaSpellScripts();
    // Matched owner playtest only; exact native row and asset guards remain.
    // Preserve installed Stage 3; remaining loot enabled for approved owner playtest.
    AddRfcSetLootScripts(true, true);
    AddRfcSetProcScripts();
}
