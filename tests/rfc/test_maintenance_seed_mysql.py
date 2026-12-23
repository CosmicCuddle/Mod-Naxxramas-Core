#!/usr/bin/env python3
"""Backup-first candidate transaction tests on the hosted disposable service."""
import hashlib
import json
import subprocess
import sys
from pathlib import Path
import test_boss_mysql as f
from build_maintenance_seed import SCHEMA, TOKEN, render, extract

def run(core, naxx):
    # f.mysql verifies exact GitHub-hosted repo/ref and disposable Docker ID.
    f.DB = SCHEMA
    assert f.mysql("SELECT COUNT(*) FROM information_schema.schemata WHERE schema_name='acore_world';", False) == ["0"]
    f.mysql("CREATE DATABASE acore_world CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;", False)
    legacy = (14145,14147,14149,14150,14151)
    f.mysql("".join(f.ddl(core, t) for t in ("item_template","spell_script_names","spell_dbc","spellcategory_dbc")) +
            f.sql_insert(f.BEFORE) + "\nINSERT INTO item_template(entry,name,Quality,bonding,stackable) VALUES " +
            ",".join(f"({i},'Fixture legacy {i}',2,1,1)" for i in legacy) + ";")
    f.boss.review = lambda *args: f.STRUCTURAL
    rows = f.boss.make_rows(naxx/"docs/rfc/stage2/boss-items.tsv", Path("."))
    sql = render(f.boss.insert_statement(rows), f.statement(f.BEFORE,f.AFTER),
                 extract((naxx/"docs/rfc/stage2/boss-area-bindings.fixture.sql").read_bytes()))
    print("RFC_MAINTENANCE_SEED_SHA256", hashlib.sha256(sql.encode()).hexdigest(), flush=True)
    baseline = f.mysql(f.snapshot("ROW"))
    backup = "SET @rfc_stage2_verified_backup='/root/CosmicCuddle-Backups/Pre-CharacterServices-2026-12-22_12-37-44';\n"
    consent = "SET @rfc_stage2_maintenance_confirmation='" + TOKEN + "';\n"
    confirmed = consent + backup
    routine_count = "SELECT COUNT(*) FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA='acore_world' AND ROUTINE_NAME='rfc_stage2_maintenance_seed';"
    def refuse(label, setup="", cleanup="", prefix=confirmed):
        f.mysql(setup)
        before = f.mysql(f.snapshot("ROW"))
        try:
            f.mysql(prefix + sql)
        except subprocess.CalledProcessError as exc:
            assert exc.returncode == 1
        else:
            raise AssertionError("Unexpected commit: " + label)
        assert f.mysql(routine_count) == ["1"], "Refusal did not reach routine"
        assert f.mysql(f.snapshot("ROW")) == before, label
        f.mysql("DROP PROCEDURE acore_world.rfc_stage2_maintenance_seed;")
        f.mysql(cleanup)
        print("RFC_MAINTENANCE_REFUSE_PASS", label, flush=True)
    refuse("missing maintenance approval", prefix=backup)
    refuse("missing backup attestation", prefix=consent)
    refuse("wrong backup folder", prefix=consent+"SET @rfc_stage2_verified_backup='/tmp/wrong';\n")
    refuse("different earlier backup", prefix=consent+"SET @rfc_stage2_verified_backup='/root/CosmicCuddle-Backups/Pre-CharacterServices-2026-12-22_12-37-45';\n")
    refuse("preserved legacy drift", "UPDATE item_template SET Quality=3 WHERE entry=14145;", "UPDATE item_template SET Quality=2 WHERE entry=14145;")
    refuse("late binding collision", "INSERT INTO spell_script_names VALUES(90104,'fixture_other');", "DELETE FROM spell_script_names WHERE spell_id=90104;")
    refuse("Cuffs drift", "UPDATE item_template SET SellPrice=209 WHERE entry=14148;", "UPDATE item_template SET SellPrice=208 WHERE entry=14148;")
    refuse("existing spell override", "INSERT INTO spellcategory_dbc(ID) VALUES(65000);", "DELETE FROM spellcategory_dbc WHERE ID=65000;")
    refuse("unexpected trigger", "CREATE TRIGGER rfc_fixture_trigger BEFORE INSERT ON item_template FOR EACH ROW SET NEW.Quality=NEW.Quality;", "DROP TRIGGER rfc_fixture_trigger;")
    assert f.mysql(f.snapshot("ROW")) == baseline
    assert f.mysql(confirmed+sql) == ["RFC_STAGE2_MAINTENANCE_SEED_COMMITTED\t25\t1\t3"]
    assert f.mysql(routine_count) == ["0"]
    actual = f.mysql(f.snapshot("ROW"))
    preserved = [json.loads(l.split("\t",1)[1]) for l in baseline if l.startswith("ROW_ITEM\t") and json.loads(l.split("\t",1)[1])[0] in legacy]
    assert len(preserved)==5
    expected = sorted(preserved + [[f.AFTER[k] for k in f.boss.COLUMNS]] + [[r[k] for k in f.boss.COLUMNS] for r in rows], key=lambda row: row[0])
    assert [json.loads(l.split("\t",1)[1]) for l in actual if l.startswith("ROW_ITEM\t")] == expected
    assert [json.loads(l.split("\t",1)[1]) for l in actual if l.startswith("ROW_BIND\t")] == f.BINDINGS
    print("RFC_MAINTENANCE_COMMIT_PASS exact 25 items, Cuffs, three bindings, five original rows unchanged", flush=True)
    refuse("committed replay")
    assert f.mysql(f.snapshot("ROW")) == actual
    print("RFC_MAINTENANCE_SEED_PASS scenarios=11; synthetic backup attestation; disposable MySQL only", flush=True)

if __name__ == "__main__":
    run(Path(sys.argv[1]), Path(sys.argv[2]))
