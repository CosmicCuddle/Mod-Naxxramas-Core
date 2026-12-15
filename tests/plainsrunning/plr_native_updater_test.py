"""Run native Core DBUpdater against a synthetic, socket-only CI database."""
import hashlib
import os
from pathlib import Path
import re
import shutil
import sys
import tempfile
import time
from sql_disposable_test import TABLES, FIXTURE, invoke

CORE = "125293e7019fc49f8019b4f72dc75961650d1732"
BLOB = "3f56bd367817a14ed88c68241ae3ad2523242991"
NAME = "2026_12_15_00_plr_quest_chain.sql"

def main():
    if os.environ.get("GITHUB_ACTIONS") != "true" or os.environ.get("RUNNER_ENVIRONMENT") != "github-hosted":
        raise SystemExit("Hosted disposable runner required")
    module, core, probe = (Path(x).resolve() for x in sys.argv[1:])
    assert invoke(["git", "-C", str(core), "rev-parse", "HEAD"]).stdout.strip() == CORE
    candidate = module / "docs/install/plainsrunning-quest-chain/19_world_updater_candidate.sql"
    assert invoke(["git", "hash-object", str(candidate)]).stdout.strip() == BLOB
    fixture = []
    for t in (*TABLES, "updates", "updates_include"):
        raw = (core / "data/sql/base/db_world" / (t + ".sql")).read_text(encoding="utf-8")
        match = re.search(r"^CREATE TABLE .+?;\s*$", raw, re.M | re.S)
        assert match and "ENGINE=InnoDB" in match.group(0), t
        fixture.append(match.group(0))
    fixture = "\n".join(fixture) + "\n" + FIXTURE + "\nINSERT INTO updates_include VALUES ('$/empty','RELEASED');"
    with tempfile.TemporaryDirectory(prefix="plr-updater-", dir=os.environ["RUNNER_TEMP"]) as directory:
        root = Path(directory)
        root.chmod(0o755)
        sockdir = root / "socket"
        sockdir.mkdir(mode=0o777)
        sockdir.chmod(0o777)
        source = root / "source"
        (source / "empty").mkdir(parents=True)
        scan = source / "modules/mod-naxxramas-core/data/sql/db-world"
        scan.mkdir(parents=True)
        migration = scan / NAME
        shutil.copyfile(candidate, migration)
        config = (
            f'SourceDirectory = "{source}"\n'
            f'TempDir = "{root}"\n'
            'MySQLExecutable = "/usr/bin/mysql"\n'
            'Updates.Redundancy = 1\nUpdates.AllowRehash = 0\n'
            'Updates.ArchivedRedundancy = 0\nUpdates.CleanDeadRefMaxCount = 0\n'
            'Updates.ExceptionShutdownDelay = 0\n'
            'Appender.Console = 1,5,0\nLogger.root = 5,Console\n'
        )
        (root / "probe.conf").write_text(config)
        (root / "probe.conf.dist").write_text(config)
        # Network disabled; only a new dedicated Unix socket directory is shared.
        cid = invoke(["docker", "run", "-d", "--network", "none",
                      "--mount", f"type=bind,source={sockdir},target=/var/run/mysqld",
                      "-e", "MYSQL_ALLOW_EMPTY_PASSWORD=yes", "mysql:8.0.46",
                      "--socket=/var/run/mysqld/mysqld.sock"]).stdout.strip()
        assert re.fullmatch(r"[0-9a-f]{64}", cid)
        def mysql(db=None, sql="", check=True):
            args = ["docker", "exec", "-i", cid, "mysql", "--no-defaults",
                    "--batch", "--raw", "-uroot"]
            if db:
                assert db in ("acore_world", "plr_rite_test_updater_reject")
                args.append(db)
            return invoke(args, sql, check)
        def snapshot(db):
            return invoke(["docker", "exec", cid, "mysqldump", "--no-defaults",
                           "-uroot", "--skip-comments", "--skip-dump-date", "--skip-lock-tables",
                           "--no-tablespaces", "--order-by-primary", "--skip-extended-insert",
                           "--no-create-info", "--skip-add-locks", "--skip-disable-keys",
                           "--skip-triggers", db, *TABLES]).stdout
        def ledger(db):
            return mysql(db, "SELECT name,hash,state,timestamp,speed FROM updates ORDER BY name;").stdout
        def run(db, expected):
            p = invoke([str(probe), str(root), db], check=False)
            print(p.stdout[-9000:], p.stderr[-3000:], flush=True)
            assert p.returncode == (0 if expected else 1), p.returncode
            assert "PLR_NATIVE_UPDATER_RESULT=" + ("SUCCESS" if expected else "FAILURE") in p.stdout
        try:
            assert invoke(["docker", "inspect", "--format", "{{.HostConfig.NetworkMode}}", cid]).stdout.strip() == "none"
            for _ in range(60):
                logs = invoke(["docker", "logs", cid], check=False)
                if "MySQL init process done" in logs.stdout and mysql(sql="SELECT 1;", check=False).returncode == 0:
                    break
                time.sleep(2)
            else:
                raise RuntimeError("Disposable MySQL failed to start")
            assert (sockdir / "mysqld.sock").is_socket()
            assert mysql(sql="SELECT VERSION();").stdout.splitlines()[-1] == "8.0.46"
            for db in ("acore_world", "plr_rite_test_updater_reject"):
                mysql(sql=f"CREATE DATABASE {db} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;")
                mysql(db, fixture)
            db = "acore_world"
            before = snapshot(db)
            run(db, True)
            after = snapshot(db)
            from collections import Counter
            def rows(d): return Counter(x for x in d.splitlines() if x.startswith("INSERT INTO "))
            assert sum((rows(after)-rows(before)).values()) == 204
            assert sum((rows(before)-rows(after)).values()) == 3
            first = ledger(db)
            expected_hash = hashlib.sha1(migration.read_bytes()).hexdigest().upper()
            assert f"{NAME}\t{expected_hash}\tMODULE\t" in first
            print("PASS N01 real updater discovers module SQL, applies 204 records and writes ledger", flush=True)
            run(db, True)
            assert snapshot(db) == after and ledger(db) == first
            print("PASS N02 unchanged file skipped with identical rows and ledger", flush=True)
            # Comment-only derivative in disposable scan tree; no repository change.
            migration.write_bytes(candidate.read_bytes() + b"\n-- isolated changed-hash replay test\n")
            run(db, True)
            second = ledger(db)
            assert snapshot(db) == after and second != first
            assert f"{NAME}\t{hashlib.sha1(migration.read_bytes()).hexdigest().upper()}\tMODULE\t" in second
            print("PASS N03 changed hash replays with zero world-row changes", flush=True)
            wrong = "plr_rite_test_updater_reject"
            before_wrong = snapshot(wrong)
            ledger_wrong = ledger(wrong)
            run(wrong, False)
            assert snapshot(wrong) == before_wrong and ledger(wrong) == ledger_wrong
            print("PASS N04 failed schema guard not recorded in ledger", flush=True)
            mysql(db, "UPDATE quest_offer_reward SET RewardText='synthetic altered text' WHERE ID=91000;")
            drift = snapshot(db)
            migration.write_bytes(candidate.read_bytes() + b"\n-- isolated refusal test\n")
            run(db, False)
            assert snapshot(db) == drift and ledger(db) == second
            print("PASS N05 failed reapply preserves prior ledger and drifted records", flush=True)
            print("NATIVE UPDATER PROBE COMPLETE; no gameplay or owner data tested", flush=True)
        finally:
            invoke(["docker", "rm", "-f", cid], check=False)

if __name__ == "__main__":
    main()
