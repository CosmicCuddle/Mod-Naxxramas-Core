#!/usr/bin/env python3
"""Commit/rejection checks on disposable hosted MySQL only."""
import json
import subprocess
import sys
from pathlib import Path
import test_boss_mysql as f
from build_playtest_seed import SCHEMA, TOKEN, render, extract

def run(core, naxx):
    f.DB = SCHEMA
    assert f.mysql("SELECT COUNT(*) FROM information_schema.schemata WHERE schema_name='" + SCHEMA + "';", False) == ["0"]
    f.mysql("CREATE DATABASE " + SCHEMA + " CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;", False)
    f.mysql("".join(f.ddl(core, t) for t in ("item_template", "spell_script_names", "spell_dbc", "spellcategory_dbc")) + f.sql_insert(f.BEFORE))
    f.boss.review = lambda *args: f.STRUCTURAL
    rows = f.boss.make_rows(naxx / "docs/rfc/stage2/boss-items.tsv", Path("."))
    sql = render(f.boss.insert_statement(rows), f.statement(f.BEFORE, f.AFTER),
                 extract((naxx / "docs/rfc/stage2/boss-area-bindings.fixture.sql").read_bytes()))
    import hashlib
    print("RFC_PLAYTEST_SEED_SHA256", hashlib.sha256(sql.encode()).hexdigest(), flush=True)
    baseline = f.mysql(f.snapshot("ROW"))
    token = "SET @rfc_stage2_clone_confirmation='" + TOKEN + "';\n"
    routine_count = "SELECT COUNT(*) FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA='" + SCHEMA + "' AND ROUTINE_NAME='rfc_stage2_seed';"
    def refuse(label, setup="", cleanup="", confirm=True):
        f.mysql(setup)
        before = f.mysql(f.snapshot("ROW"))
        try:
            f.mysql((token if confirm else "") + sql)
        except subprocess.CalledProcessError as exc:
            assert exc.returncode == 1
        else:
            raise AssertionError("Unexpected commit: " + label)
        assert f.mysql(routine_count) == ["1"], "Routine not created; refusal not established"
        assert f.mysql(f.snapshot("ROW")) == before, label
        f.mysql("DROP PROCEDURE " + SCHEMA + ".rfc_stage2_seed;")
        f.mysql(cleanup)
        print("RFC_PLAYTEST_REFUSE_PASS", label, flush=True)
    refuse("missing explicit confirmation", confirm=False)
    refuse("late binding collision", "INSERT INTO spell_script_names VALUES(90104,'fixture_other');", "DELETE FROM spell_script_names WHERE spell_id=90104;")
    refuse("Cuffs drift", "UPDATE item_template SET SellPrice=209 WHERE entry=14148;", "UPDATE item_template SET SellPrice=208 WHERE entry=14148;")
    refuse("existing spell override", "INSERT INTO spellcategory_dbc(ID) VALUES(65000);", "DELETE FROM spellcategory_dbc WHERE ID=65000;")
    assert f.mysql(f.snapshot("ROW")) == baseline
    assert f.mysql(token+sql) == ["RFC_STAGE2_CLONE_SEED_COMMITTED\t25\t1\t3"]
    assert f.mysql(routine_count) == ["0"]
    actual = f.mysql(f.snapshot("ROW"))
    expected_items = [[f.AFTER[k] for k in f.boss.COLUMNS]] + [[r[k] for k in f.boss.COLUMNS] for r in rows]
    assert [json.loads(l.split("\t",1)[1]) for l in actual if l.startswith("ROW_ITEM\t")] == expected_items
    assert [json.loads(l.split("\t",1)[1]) for l in actual if l.startswith("ROW_BIND\t")] == f.BINDINGS
    print("RFC_PLAYTEST_COMMIT_PASS exact 25 items, Cuffs, three bindings", flush=True)
    refuse("committed replay")
    assert f.mysql(f.snapshot("ROW")) == actual
    print("RFC_PLAYTEST_SEED_PASS scenarios=6; disposable schema only", flush=True)

if __name__ == "__main__":
    run(Path(sys.argv[1]), Path(sys.argv[2]))
