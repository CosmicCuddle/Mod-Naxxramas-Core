// CosmicCuddle — isolated RFC native compile review only.
// Recursively collected by the existing module CMake source collection.
// No registration, constructor call or startup hook.
#include "RfcBossLootProvider.h"
#include <type_traits>

namespace Naxxramas::Rfc
{
static_assert(std::is_base_of_v<MiscScript, BossLootProvider>);
static_assert(std::is_constructible_v<BossLootProvider, Activation>);

// Compile against real native headers. This read-only function has no caller;
// no asset readiness is inferred and no provider is constructed.
bool CompileBossLootProviderForReviewOnly()
{
    return BossLootProvider::CheckLoadedBossData();
}
}
