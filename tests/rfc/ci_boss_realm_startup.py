"""Hosted GitHub runner only. Fresh loopback databases, no production data."""
import os
import pathlib
import re
import secrets
import shutil
import signal
import socket
import subprocess
import time
import hashlib
from test_boss_mysql import STRUCTURAL, boss, statement, BEFORE, AFTER, sql_insert

if not __debug__:
    raise SystemExit("Refusing to run with Python assertions disabled.")
if os.environ.get("GITHUB_ACTIONS") != "true" or os.environ.get("RUNNER_ENVIRONMENT") != "github-hosted":
    raise SystemExit("Refusing to create a realm outside a GitHub-hosted runner.")
if os.environ.get("GITHUB_REPOSITORY") != "CosmicCuddle/azerothcore-wotlk" or os.environ.get("GITHUB_REF") != "refs/heads/test/rfc-native-compile-20261221":
    raise SystemExit("Refusing to run on an unexpected repository or branch.")
if os.environ.get("NAXX_RFC_STARTUP_FIXTURE") != "1":
    raise SystemExit("RFC disposable startup is not enabled for this run.")
root = pathlib.Path(os.environ["GITHUB_WORKSPACE"]).resolve()
if pathlib.Path.cwd().resolve() != root:
    raise SystemExit("Refusing to run outside the exact runner workspace.")
realm = root / "isolated-realm"
etc = realm / "etc"
core = root / "core"
build = root / "full-build"
data = realm / "data"
# Only the staged client data may exist here before this one-shot fixture.
if realm.is_symlink() or any(p.exists() or p.is_symlink() for p in (etc, realm / "logs")):
    raise SystemExit("Refusing to reuse a realm configuration or log directory.")
schemas = ("acore_auth", "acore_world", "acore_characters", "acore_playerbots")
user = "naxx_rfc_ci"
password = secrets.token_hex(24)
print("::add-mask::" + password, flush=True)
env = {k: v for k, v in os.environ.items() if not k.startswith("AC_")}
env["MYSQL_PWD"] = "root"

def mysql(sql, database=None, admin=False):
    localenv = env.copy()
    if not admin:
        localenv["MYSQL_PWD"] = password
    args = ["mysql", "--no-defaults", "--protocol=tcp", "--host=127.0.0.1", "--port=3306",
            "--user=" + ("root" if admin else user), "--batch", "--skip-column-names"]
    if database:
        assert database in schemas
        args.append(database)
    return subprocess.run(args, input=sql, text=True, capture_output=True,
                          check=True, env=localenv).stdout.strip()

def configure(src, dest, values):
    raw = src.read_text(encoding="utf-8-sig")
    for key, value in values.items():
        pattern = r"(?m)^[ \t]*" + re.escape(key) + r"[ \t]*=.*$"
        replacement = key + " = " + value
        raw, count = re.subn(pattern, lambda _: replacement, raw)
        if count > 1:
            raise RuntimeError("Duplicate config key " + key)
        if not count:
            raw += "\n" + replacement + "\n"
    dest.write_text(raw, encoding="utf-8")

def executable(name):
    candidates = [p for p in build.rglob(name) if p.is_file() and os.access(p, os.X_OK)]
    assert len(candidates) == 1, candidates
    return candidates[0]

for name in ("dbc", "maps", "vmaps", "mmaps"):
    assert (data / name).is_dir() and any((data / name).iterdir()), name
assert (data / "dbc/Map.dbc").is_file()
assert not mysql("SELECT SCHEMA_NAME FROM information_schema.SCHEMATA WHERE SCHEMA_NAME IN (" +
                 ",".join("'" + s + "'" for s in schemas) + ");", admin=True), "Database already exists"
assert not mysql("SELECT User FROM mysql.user WHERE User='naxx_rfc_ci';", admin=True), "Account already exists"
# Fixed standard schema names only on this disposable runner, so SQL that
# references core's default schema names cannot escape to a real realm.
mysql("CREATE USER 'naxx_rfc_ci'@'127.0.0.1' IDENTIFIED BY '" + password + "';\n" +
      "\n".join("CREATE DATABASE " + s + " CHARACTER SET utf8mb4;\nGRANT ALL PRIVILEGES ON " +
                s + ".* TO 'naxx_rfc_ci'@'127.0.0.1';" for s in schemas), admin=True)
etc.mkdir(parents=True, exist_ok=True)
(etc / "modules").mkdir(exist_ok=True)
logs = realm / "logs"
logs.mkdir(exist_ok=True)
connections = {key + "DatabaseInfo": '"127.0.0.1;3306;' + user + ";" + password + ";" + schema + '"'
               for key, schema in zip(("Login", "World", "Character", "Playerbots"), schemas)}
common = {k: v for k, v in connections.items() if k != "PlayerbotsDatabaseInfo"}
common.update({"SourceDirectory": '"' + str(core) + '"', "LogsDir": '"' + str(logs) + '"',
               "Updates.AutoSetup": "1", "Updates.EnableDatabases": "7"})
dbconf = etc / "dbimport.conf"
configure(core / "src/tools/dbimport/dbimport.conf.dist", dbconf,
          dict(common, **{"Updates.AllowedModules": '"all"'}))
# The existing PLR migration requires owner-specific data and intentionally
# refused the fresh baseline (run 50888147605). Preserve its exact bytes,
# exclude only this one file from the temporary checkout's updater discovery,
# and restore it immediately after import. Never edit the migration or mark it applied.
plr = core / "modules/mod-naxxramas-core/data/sql/db-world/2026_12_15_00_plr_quest_chain.sql"
assert plr.is_file() and not plr.is_symlink()
plr_bytes = plr.read_bytes()
plr_blob = hashlib.sha1(b"blob " + str(len(plr_bytes)).encode() + b"\0" + plr_bytes).hexdigest()
assert plr_blob == "c353660fc31fb1eb6a66b6b9d2983af2f7980e35"
held = realm / "excluded-plr-migration.sql"
assert not held.exists()
plr.rename(held)
print("RFC_FIXTURE_EXCLUSION PLR owner-preimage migration only; full stack compatibility untested", flush=True)
try:
    with (logs / "dbimport.stdout").open("w") as output:
        subprocess.run([str(executable("dbimport")), "-c", str(dbconf)], cwd=realm,
                       stdout=output, stderr=subprocess.STDOUT, env=env, check=True, timeout=1800)
finally:
    assert not plr.exists()
    held.rename(plr)
    assert plr.read_bytes() == plr_bytes
assert mysql("SELECT COUNT(*) FROM updates WHERE name='2026_12_15_00_plr_quest_chain.sql';", schemas[1]) == "0"
print("RFC_DISPOSABLE_DBIMPORT_PASS; PLR migration restored and not marked applied", flush=True)
# Fresh disposable data only. The standard Cuffs record differs from the
# owner's reviewed preimage, so deliberately seed that preimage in this fixture.
# Never use this seed or commit against installed data.
world_schema=schemas[1]
assert mysql("SELECT COUNT(*) FROM characters;", schemas[2])=="0"
assert mysql("SELECT COUNT(*) FROM item_template WHERE entry=14148;",world_schema)=="1"
assert mysql("SELECT COUNT(*) FROM spell_dbc WHERE Category=65000 OR ID IN (90100,90101,90102,90103,90104,90105,90106,90109,90110,90111,90112,90113);",world_schema)=="0"
assert mysql("SELECT COUNT(*) FROM spellcategory_dbc WHERE ID=65000;",world_schema)=="0"
naxx=core/"modules/mod-naxxramas-core"
boss.review=lambda *args: STRUCTURAL
rows=boss.make_rows(naxx/"docs/rfc/stage2/boss-items.tsv",pathlib.Path("."))
insert=boss.insert_statement(rows)
assert hashlib.sha256(insert.encode()).hexdigest()=="88072dc111d86811813cefabe7a66e6d50ef884ce401a5b28c45e6d0886c6b45"
binding_file=(naxx/"docs/rfc/stage2/boss-area-bindings.fixture.sql").read_text()
binding=binding_file[binding_file.index("INSERT INTO"):binding_file.index("SELECT ROW_COUNT()")].strip()
fixture="""SET SESSION sql_mode='STRICT_ALL_TABLES,NO_ENGINE_SUBSTITUTION';
DELIMITER //
CREATE PROCEDURE rfc_disposable_seed()
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
  START TRANSACTION;
  DELETE FROM item_template WHERE entry=14148;
  IF ROW_COUNT() <> 1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='fixture Cuffs missing'; END IF;
""" + sql_insert(BEFORE) + "\n" + insert + """
  IF ROW_COUNT() <> 25 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='item guard refused'; END IF;
""" + statement(BEFORE,AFTER) + """
  IF ROW_COUNT() <> 1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cuffs guard refused'; END IF;
""" + binding + """
  IF ROW_COUNT() <> 3 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='binding guard refused'; END IF;
  COMMIT;
END//
DELIMITER ;
CALL rfc_disposable_seed();
DROP PROCEDURE rfc_disposable_seed;
"""
mysql(fixture,world_schema)
assert mysql("SELECT COUNT(*) FROM item_template WHERE entry BETWEEN 102000 AND 102024;",world_schema)=="25"
assert mysql("SELECT COUNT(*) FROM spell_script_names WHERE spell_id IN (90100,90101,90104) AND ScriptName='spell_naxx_rfc_boss_area_proc';",world_schema)=="3"
def assert_no_characters():
    assert mysql("SELECT COUNT(*) FROM characters;",schemas[2])=="0"
print("RFC_DISPOSABLE_SQL_SEED_PASS items=25 Cuffs=1 bindings=3",flush=True)
# Explicit, local-only test realm, no manual account creation or random-bot autologin.
# Playerbots may initialize its own synthetic AddClass account pool.
mysql("UPDATE realmlist SET name='Naxx RFC CI',address='127.0.0.1',localAddress='127.0.0.1',port=18085 WHERE id=1;", schemas[0])
assert mysql("SELECT COUNT(*) FROM realmlist WHERE id=1 AND port=18085;", schemas[0]) == "1"
module_files = {}
for src in (core / "modules").glob("*/conf/*.conf.dist"):
    if src.name in module_files:
        raise RuntimeError("Duplicate module config basename " + src.name)
    module_files[src.name] = src
for name, src in module_files.items():
    shutil.copyfile(src, etc / "modules" / name)
    shutil.copyfile(src, etc / "modules" / name.removesuffix(".dist"))
world = etc / "worldserver.conf"
values = dict(common, **{"Updates.EnableDatabases": "0", "DataDir": '"' + str(data) + '"',
    "BindIP": '"127.0.0.1"', "WorldServerPort": "18085", "SOAP.Enabled": "0",
    "Ra.Enable": "0", "Console.Enable": "0", "EnablePlayerSettings": "1", "MaxPlayerLevel": "60",
    "DungeonFinder.OptionsMask": "2"})
configure(core / "src/server/apps/worldserver/worldserver.conf.dist", world, values)
# Modify loaded module configs, rather than relying on precedence of duplicate
# settings in the world config.
for name, src in module_files.items():
    dest = etc / "modules" / name.removesuffix(".dist")
    raw = src.read_text(encoding="utf-8-sig")
    options = {"PlayerbotsDatabaseInfo": connections["PlayerbotsDatabaseInfo"],
               "Playerbots.Enabled": "1", "Playerbots.RandomBotAutologin": "0",
               "Playerbots.MinRandomBots": "0", "Playerbots.MaxRandomBots": "0",
               "Playerbots.RandomBotAccountCount": "0"}
    selected = {k: v for k, v in options.items() if re.search(r"(?m)^[ \t]*" + re.escape(k) + r"[ \t]*=", raw)}
    configure(src, dest, selected)
assert any("playerbots" in k.lower() for k in module_files)
assert any("naxxramas_core" in k.lower() for k in module_files)
# Build the expensive target only after import and the exact RFC seed pass.
# This runner is disposable; the previous binary was not retained.
subprocess.run(["cmake", "--build", str(build), "--target", "worldserver", "-j4"],
               cwd=root, env=env, check=True, timeout=10800)
assert_no_characters()
out = logs / "worldserver.stdout"
with out.open("w") as stream:
    # The core console appender uses stdio without fflush; redirected stdout
    # may retain the readiness lines until shutdown. Line-buffer it and also
    # inspect the core file appender, which flushes every message.
    proc = subprocess.Popen(["stdbuf", "-oL", "-eL", str(executable("worldserver")), "-c", str(world)], cwd=realm,
                            stdout=stream, stderr=subprocess.STDOUT, env=env)
    try:
        end = time.monotonic() + 1800
        while time.monotonic() < end:
            if proc.poll() is not None:
                raise RuntimeError("Worldserver exited before startup: " + str(proc.returncode))
            log = out.read_text(errors="replace")
            server_log = logs / "Server.log"
            if server_log.is_file():
                log += "\n" + server_log.read_text(errors="replace")
            if "(worldserver-daemon) ready..." in log and "RFC_NATIVE_LOADED_FIXTURE_PASS items=25 spells=12 bindings=3" in log:
                time.sleep(10)
                if proc.poll() is not None:
                    raise RuntimeError("Worldserver exited after startup")
                # A live local listener confirms the process is accepting TCP.
                # This does not establish login or gameplay success.
                with socket.create_connection(("127.0.0.1", 18085), timeout=5):
                    pass
                assert_no_characters()
                print("RFC_DISPOSABLE_STARTUP_PASS native items, spells and bindings; loopback only", flush=True)
                break
            time.sleep(5)
        else:
            raise RuntimeError("Timed out waiting for world and RFC fixture startup")
    finally:
        if proc.poll() is None:
            proc.send_signal(signal.SIGINT)
            try:
                proc.wait(timeout=90)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait()
                raise RuntimeError("Disposable worldserver failed graceful shutdown")
assert proc.returncode == 0, proc.returncode
assert_no_characters()
print("RFC_DISPOSABLE_CLEAN_STOP_PASS; no client gameplay tested", flush=True)
