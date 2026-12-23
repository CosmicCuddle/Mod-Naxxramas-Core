// CosmicCuddle — accepted RFC release candidate.
// Requires matched server/client DBCs, all three RFC SQL migrations and
// the matching core death-loot interface. Operator verifies these before
// startup; activation flags are not automated asset validation.
#include "RfcBossLootProvider.h"

void AddRfcBossAreaSpellScripts();
void AddRfcSetLootScripts(bool enabled, bool remainingEnabled);
void AddRfcSetProcScripts();

void AddRfcBossLootReviewScripts()
{
    new Naxxramas::Rfc::BossLootProvider(Naxxramas::Rfc::Activation{true, true});
    AddRfcBossAreaSpellScripts();
    // Preserve accepted activation; exact native row and asset guards remain.
    AddRfcSetLootScripts(true, true);
    AddRfcSetProcScripts();
}
