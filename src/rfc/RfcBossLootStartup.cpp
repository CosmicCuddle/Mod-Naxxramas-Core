// CosmicCuddle — RFC boss loot registration, isolated development.
// Keep replacement disabled until the content and gameplay gates are accepted.
#include "RfcBossLootProvider.h"

void AddRfcBossAreaSpellScripts();

void AddRfcBossLootReviewScripts()
{
    new Naxxramas::Rfc::BossLootProvider(Naxxramas::Rfc::Activation{});
    // No spell is bound until the reviewed world SQL is installed.
    AddRfcBossAreaSpellScripts();
}
