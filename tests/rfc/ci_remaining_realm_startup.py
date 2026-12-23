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
if os.environ.get("NAXX_RFC_REMAINING_STARTUP_FIXTURE") != "1":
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
# PLR is an owner-preimage migration chain, not an RFC dependency.
# All eight migrations depend on the initial guarded quest installation.
# Exclude the complete, exact chain from this disposable RFC fixture only.
# Restore every byte afterwards; never mark an excluded migration applied.
plr_dir = core / "modules/mod-naxxramas-core/data/sql/db-world"
plr_expected = {
    "2026_12_15_00_plr_quest_chain.sql": "c353660fc31fb1eb6a66b6b9d2983af2f7980e35",
    "2026_12_15_01_plr_optional_breadcrumb.sql": "7b685193ca3c4197bd5f8ea8813a796a376900ec",
    "2026_12_15_02_plr_quest_title.sql": "d25b2902cdcaac6a317105daa3ba225badb8690f",
    "2026_12_15_03_plr_preparations_dialogue.sql": "e218ba6c1d5eb0ddbbc069944e139d87f42d8fa5",
    "2026_12_15_04_plr_playthrough_polish.sql": "98249e2387d2a6826f3eef89a86f54d45b71a4fd",
    "2026_12_15_05_plr_quest_sort.sql": "1864c8a473d187f2f1d12cf0d7ddcd61337f14ea",
    "2026_12_15_06_plr_ancestral_ritual.sql": "89b511be852cb155b1858dd68a7ac66a7b26865f",
    "2026_12_15_07_plr_regional_dialogue_gate.sql": "602072ce37dd2ae1d0be9793a3f5c54df87552c3",
}
assert {p.name for p in plr_dir.glob("*_plr_*.sql")} == set(plr_expected)
# Stage 2's live migration requires the owner's exact Cuffs preimage.
# Hold it for the disposable import, then seed the same reviewed data below.
plr_expected["2026_12_22_00_rfc_stage2_boss_equipment.sql"] = "af4f5d98f3e2dca53ec226374e9f02981e845471"
plr_expected["2026_12_22_01_rfc_stage3_equipment_sets.sql"] = "bf0d2f8de6d457d0b5bc1caa6a20150e1b86ae5c"
held = realm / "excluded-owner-preimage"
assert not held.exists()
originals = {}
for name, expected in plr_expected.items():
    src = plr_dir / name
    assert src.is_file() and not src.is_symlink()
    raw = src.read_bytes()
    assert hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest() == expected
    originals[name] = raw
held.mkdir(exist_ok=False)
moved = []
print("RFC_FIXTURE_EXCLUSION PLR migrations 00-07 and Stage 2/3 owner-preimage migrations; full stack compatibility untested", flush=True)
try:
    for name in originals:
        (plr_dir / name).rename(held / name)
        moved.append(name)
    with (logs / "dbimport.stdout").open("w") as output:
        subprocess.run([str(executable("dbimport")), "-c", str(dbconf)], cwd=realm,
                       stdout=output, stderr=subprocess.STDOUT, env=env, check=True, timeout=1800)
finally:
    for name in reversed(moved):
        assert not (plr_dir / name).exists()
        (held / name).rename(plr_dir / name)
    assert all((plr_dir / name).read_bytes() == raw for name, raw in originals.items())
    held.rmdir()
assert mysql("SELECT COUNT(*) FROM updates WHERE name IN (" +
             ",".join("'" + name + "'" for name in originals) + ");", schemas[1]) == "0"
print("RFC_DISPOSABLE_DBIMPORT_PASS; all ten excluded files restored; none marked applied", flush=True)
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
    count = mysql("SELECT COUNT(*) FROM characters;",schemas[2])
    assert count == "0", "Unexpected character rows in empty disposable fixture: " + count
print("RFC_DISPOSABLE_SQL_SEED_PASS items=25 Cuffs=1 bindings=3",flush=True)
# Actual guarded Stage 3 review SQL, after the synthetic reviewed Stage 2 seed.
migration = naxx/"docs/rfc/stage3/2026_12_22_01_rfc_stage3_equipment_sets.sql.review"
assert hashlib.sha256(migration.read_bytes()).hexdigest()=="763aa96c8bd25cd395173895092b1052bb34421111c64e312f2f80b0c493fae5"
assert mysql(migration.read_text(),world_schema)=="RFC_STAGE3_MODULE_INSTALL_COMMITTED\t10\t10\t2\t2"
assert mysql("SELECT COUNT(*) FROM item_template WHERE entry BETWEEN 102025 AND 102034;",world_schema)=="10"
assert mysql("SELECT COUNT(*) FROM creature_loot_template WHERE Item BETWEEN 102025 AND 102034;",world_schema)=="10"
print("RFC_STAGE3_DISPOSABLE_SQL_PASS items=10 drops=10 procs=2 bindings=2",flush=True)
# Use the imported quest and creature preimages unchanged. If the public
# baseline differs from the owner, report the scope and stop, not force a seed.
columns=",".join(f"RewardChoiceItemID{i},RewardChoiceItemQuantity{i}" for i in range(1,7))
print("RFC_REMAINING_IMPORTED_QUEST_CHOICES",mysql("SELECT ID,"+columns+" FROM quest_template WHERE ID IN (5730,5724,5725,14356,5761) ORDER BY ID;",world_schema),flush=True)
print("RFC_REMAINING_IMPORTED_SOURCES",mysql("SELECT entry,name,lootid FROM creature_template WHERE entry BETWEEN 11318 AND 11324 ORDER BY entry;",world_schema),flush=True)
migration=naxx/"docs/rfc/stages4-5/2026_12_22_02_rfc_remaining_loot.sql.review"
raw=migration.read_bytes()
assert hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()=="80ef20185e71639973050c4c8741bd5562b782b1"
try:
    result=mysql(raw.decode(),world_schema)
except subprocess.CalledProcessError as exc:
    print("RFC_REMAINING_IMPORTED_MIGRATION_REFUSED",exc.stderr,flush=True)
    raise
assert result=="RFC_REMAINING_LOOT_INSTALL_COMMITTED\t15\t5\t5\t8"
assert mysql("SELECT COUNT(*) FROM item_template WHERE entry BETWEEN 102035 AND 102049;",world_schema)=="15"
assert mysql("SELECT COUNT(*) FROM creature_loot_template WHERE Item BETWEEN 102035 AND 102039;",world_schema)=="5"
print("RFC_REMAINING_DISPOSABLE_SQL_PASS items=15 drops=5 quests=5 choices=8",flush=True)
# Explicit, local-only test realm: no manual account creation, no random-bot
# autologin, and no AddClass pool. Playerbots still initializes its caches.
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
    "DungeonFinder.OptionsMask": "2", "Rate.Drop.Item.Uncommon": "0.7"})
configure(core / "src/server/apps/worldserver/worldserver.conf.dist", world, values)
# Modify loaded module configs, rather than relying on precedence of duplicate
# settings in the world config.
for name, src in module_files.items():
    dest = etc / "modules" / name.removesuffix(".dist")
    raw = src.read_text(encoding="utf-8-sig")
    options = {"PlayerbotsDatabaseInfo": connections["PlayerbotsDatabaseInfo"],
               "Playerbots.Enabled": "1", "Playerbots.RandomBotAutologin": "0",
               "Playerbots.MinRandomBots": "0", "Playerbots.MaxRandomBots": "0",
               "Playerbots.RandomBotAccountCount": "0",
               "Playerbots.AddClassAccountPoolSize": "0",
               "Playerbots.AddClassCommand": "0",
               "Playerbots.BotAutologin": "0"}
    selected = {k: v for k, v in options.items() if re.search(r"(?m)^[ \t]*" + re.escape(k) + r"[ \t]*=", raw)}
    if "playerbots" in name.lower():
        assert {"Playerbots.AddClassAccountPoolSize", "Playerbots.AddClassCommand",
                "Playerbots.RandomBotAccountCount", "Playerbots.RandomBotAutologin"}.issubset(selected), "Missing pinned Playerbots controls"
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
            if "(worldserver-daemon) ready..." in log and "RFC_NATIVE_LOADED_FIXTURE_PASS items=25 spells=12 bindings=3" in log and "RFC_NATIVE_LOOT_STORAGE_FIXTURE_PASS storage_cases=98 group_cases=6" in log and "RFC_STAGE3_NATIVE_LOADED_PASS items=10 spells=12 sets=2 drops=10 bindings=2" in log and "RFC_REMAINING_NATIVE_LOADED_PASS items=15 spells=2 drops=5 quests=5 choices=8" in log:
                time.sleep(10)
                if proc.poll() is not None:
                    raise RuntimeError("Worldserver exited after startup")
                # A live local listener confirms the process is accepting TCP.
                # This does not establish login or gameplay success.
                with socket.create_connection(("127.0.0.1", 18085), timeout=5):
                    pass
                assert_no_characters()
                print("RFC_REMAINING_DISPOSABLE_STARTUP_PASS all RFC content; loopback only", flush=True)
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
