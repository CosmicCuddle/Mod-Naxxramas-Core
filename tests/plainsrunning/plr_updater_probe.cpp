// Hosted-runner test-only driver for the real AzerothCore DBUpdater.
 // Compiled in a disposable Core checkout; never shipped with the module.
#include "Config.h"
#include "DBUpdater.h"
#include "DatabaseEnv.h"
#include "Log.h"
#include "MySQLThreading.h"
#include "OpenSSLCrypto.h"
#include <cstdlib>
#include <filesystem>
#include <iostream>
#include <string>

int main(int argc, char** argv)
{
    namespace fs = std::filesystem;
    char const* ci = std::getenv("GITHUB_ACTIONS");
    char const* hosted = std::getenv("RUNNER_ENVIRONMENT");
    char const* temp = std::getenv("RUNNER_TEMP");
    if (argc != 3 || !ci || std::string(ci) != "true" ||
        !hosted || std::string(hosted) != "github-hosted" || !temp)
        return 2;

    fs::path const root = fs::canonical(argv[1]);
    fs::path const runner = fs::canonical(temp);
    if (root.parent_path() != runner || root.filename().string().find("plr-updater-") != 0)
        return 2;
    fs::path const socket = root / "socket" / "mysqld.sock";
    fs::path const config = root / "probe.conf";
    if (!fs::is_socket(socket) || !fs::is_regular_file(config) ||
        !fs::is_directory(root / "source" / "modules" / "mod-naxxramas-core" / "data" / "sql" / "db-world"))
        return 2;
    std::string const db = argv[2];
    if (db != "acore_world" && db != "plr_rite_test_updater_reject")
        return 2;

    sConfigMgr->Configure(config.string(), {});
    if (!sConfigMgr->LoadAppConfigs() || sConfigMgr->isDryRun())
        return 2;
    sLog->Initialize();
    OpenSSLCrypto::threadsSetup();
    MySQL::Library_Init();
    // The connection string is constructed here, not accepted from a user or
    // config file. It addresses only the new container's private Unix socket.
    WorldDatabase.SetConnectionInfo(".;" + socket.string() + ";root;;" + db, 1, 1);
    if (WorldDatabase.Open())
        return 3;
    bool const ok = DBUpdater<WorldDatabaseConnection>::Update(WorldDatabase, "mod-naxxramas-core");
    WorldDatabase.Close();
    MySQL::Library_End();
    OpenSSLCrypto::threadsCleanup();
    bool const pass = ok && DBUpdaterUtil::GetFailedUpdateCount() == 0;
    std::cout << "PLR_NATIVE_UPDATER_RESULT=" << (pass ? "SUCCESS" : "FAILURE") << std::endl;
    return pass ? 0 : 1;
}
