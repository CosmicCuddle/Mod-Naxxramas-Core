// CosmicCuddle — isolated RFC native compile review only.
// Recursively collected by the existing module CMake source collection.
// Deliberately not called by Addmod_naxxramas_coreScripts or any startup hook.
#include "RfcBossLootProvider.h"

namespace Naxxramas::Rfc
{
// Keep the real provider constructor, vtable and read-only preflight in a
// native translation unit so the compiler checks the actual core interfaces.
// This function is never called in this review candidate.
void CompileBossLootProviderForReviewOnly()
{
    (void)BossLootProvider::CheckLoadedBossData();
    (void)new BossLootProvider(Activation{});
}
}
