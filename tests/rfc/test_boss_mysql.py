#!/usr/bin/env python3
"""Native MySQL fixture test, restricted to an isolated hosted service."""
import hashlib
import json
import os
import re
import subprocess
import sys
from pathlib import Path

import build_boss_sql_review as boss
from cuffs_review import BEFORE, AFTER, statement

# Structural rows from the reviewed original Item.dbc snapshot; not full DBC assets.
# Reconstruct the EXACT previously reviewed SQL, and reject any hash drift.
STRUCTURAL = [
 [102000,2,4,4294967295,2,9117,13,3],
 [102001,4,6,4294967295,1,23835,14,4],
 [102002,2,2,4294967295,2,20652,15,0],
 [102003,4,2,4294967295,8,1978,7,0],
 [102004,4,0,4294967295,5,9837,11,0],
 [102005,2,10,4294967295,2,20402,17,2],
 [102006,2,7,4294967295,1,24981,13,3],
 [102007,2,7,4294967295,1,24981,13,3],
 [102008,2,1,4294967295,1,19221,17,1],
 [102009,4,1,4294967295,7,24985,16,0],
 [102010,4,3,4294967295,5,6842,10,0],
 [102011,4,0,4294967295,4294967295,11410,23,7],
 [102012,2,15,4294967295,1,24990,13,3],
 [102013,2,19,4294967295,2,21011,26,0],
 [102014,4,0,4294967295,4294967295,11410,23,7],
 [102015,4,0,4294967295,3,9854,2,0],
 [102016,2,15,4294967295,1,20590,13,3],
 [102017,2,15,4294967295,1,20590,13,3],
 [102018,4,2,4294967295,8,703,8,0],
 [102019,4,1,4294967295,7,15120,16,0],
 [102020,4,2,4294967295,8,28384,6,0],
 [102021,4,1,4294967295,7,16966,10,0],
 [102022,4,0,4294967295,4,13081,12,0],
 [102023,4,0,4294967295,4,13122,12,0],
 [102024,4,0,4294967295,4,956,12,0],
]
DB = "rfc_fixture_only"
COLS = ",".join("`"+k+"`" for k in boss.COLUMNS)
NAME = "spell_naxx_rfc_boss_area_proc"
BINDINGS = [[90100, NAME], [90101, NAME], [90104, NAME]]

def sql_insert(row):
    return "INSERT INTO item_template (" + COLS + ") VALUES (" + ",".join(boss.literal(row[k]) for k in boss.COLUMNS) + ");"

def mysql(sql, database=True):
    assert os.environ.get("RUNNER_ENVIRONMENT") == "github-hosted"
    assert os.environ.get("GITHUB_REPOSITORY") == "CosmicCuddle/azerothcore-wotlk"
    assert os.environ.get("GITHUB_REF") == "refs/heads/test/rfc-native-compile-20261221"
    cid = os.environ["RFC_MYSQL_CONTAINER"]
    assert re.fullmatch(r"[0-9a-f]{64}", cid)
    # Use only the disposable workflow service container, never a host or remote DB.
    command = ["docker", "exec", "-i", cid, "sh", "-c",
               'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" exec mysql -uroot --protocol=socket --batch --raw --skip-column-names "$@"',
               "mysql"] + ([DB] if database else [])
    return subprocess.run(command, input=sql, text=True, check=True, stdout=subprocess.PIPE).stdout.splitlines()

def ddl(core, table):
    p = core / "data/sql/base/db_world" / (table + ".sql")
    s = p.read_text(encoding="utf-8")
    m = re.search(r"CREATE TABLE `"+table+r"` \([\s\S]+?\n\) ENGINE=InnoDB[^;]*;", s)
    assert m, table
    return m.group(0)

def snapshot(label):
    return (f"SELECT '{label}_ITEM',JSON_ARRAY({COLS}) FROM item_template ORDER BY entry;\n"
            f"SELECT '{label}_BIND',JSON_ARRAY(spell_id,ScriptName) FROM spell_script_names ORDER BY spell_id,ScriptName;\n")

def run(core, naxx):
    catalogue = naxx / "docs/rfc/stage2/boss-items.tsv"
    assert hashlib.sha256(catalogue.read_bytes()).hexdigest() == "7589da532293a2b6e333b978191dcd66ab933d1f0b34a0d43e7e0fa632d12150"
    boss.review = lambda *args: STRUCTURAL
    rows = boss.make_rows(catalogue, Path("."))
    insert = boss.insert_statement(rows)
    assert hashlib.sha256(insert.encode()).hexdigest() == "88072dc111d86811813cefabe7a66e6d50ef884ce401a5b28c45e6d0886c6b45"
    binding_file = (naxx/"docs/rfc/stage2/boss-area-bindings.fixture.sql").read_text()
    binding = binding_file[binding_file.index("INSERT INTO"):binding_file.index("SELECT ROW_COUNT()")].strip()
    version = mysql("SELECT VERSION();", False)
    assert len(version)==1 and version[0].startswith("8.0."), version
    print("RFC_NATIVE_MYSQL_VERSION", version[0], flush=True)
    assert mysql("SELECT COUNT(*) FROM information_schema.schemata WHERE schema_name='rfc_fixture_only';",False)==["0"]
    mysql("CREATE DATABASE rfc_fixture_only CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;", False)
    mysql(ddl(core,"item_template")+ddl(core,"spell_script_names")+sql_insert(BEFORE))
    def execute(label, setup, expected, replay=False, reverse=False):
        # Real transaction and savepoint; each scenario restores its full preimage.
        sql = "SET SESSION sql_mode='STRICT_ALL_TABLES,NO_ENGINE_SUBSTITUTION'; START TRANSACTION;\n"+setup+"\nSAVEPOINT original;\n"+snapshot("BEFORE")
        sql += insert+"\nSELECT 'INSERTED',ROW_COUNT();\n"
        sql += statement(BEFORE,AFTER)+"\nSELECT 'CUFFS',ROW_COUNT();\n"
        sql += binding+"\nSELECT 'BOUND',ROW_COUNT();\n"+snapshot("AFTER")
        if replay:
            sql += insert+"\nSELECT 'REPLAY_INSERT',ROW_COUNT();\n"+statement(BEFORE,AFTER)+"\nSELECT 'REPLAY_CUFFS',ROW_COUNT();\n"+binding+"\nSELECT 'REPLAY_BIND',ROW_COUNT();\n"
        if reverse:
            sql += statement(AFTER,BEFORE)+"\nSELECT 'REVERSE',ROW_COUNT();\n"+snapshot("REVERSED")
        sql += "ROLLBACK TO SAVEPOINT original;\n"+snapshot("RESTORED")+"ROLLBACK;\n"+snapshot("FINAL")
        got={}
        for line in mysql(sql):
            key,value=line.split("\t",1)
            got.setdefault(key,[]).append(json.loads(value))
        read=lambda tag: got.get(tag,[])
        assert [read(k) for k in ("INSERTED","CUFFS","BOUND")] == [[v] for v in expected], (label,got)
        before=read("BEFORE_ITEM")
        target={r[0]:r for r in before}
        if expected[0]:
            target.update({r["entry"]:[r[k] for k in boss.COLUMNS] for r in rows})
        if expected[1]:
            target[14148]=[AFTER[k] for k in boss.COLUMNS]
        assert read("AFTER_ITEM")==[target[k] for k in sorted(target)], label
        wanted_bind=sorted(read("BEFORE_BIND")+(BINDINGS if expected[2] else []))
        assert read("AFTER_BIND")==wanted_bind, label
        if replay:
            assert all(read(k)==[0] for k in ("REPLAY_INSERT","REPLAY_CUFFS","REPLAY_BIND")),label
        if reverse:
            assert read("REVERSE")==[1],label
            target[14148]=[BEFORE[k] for k in boss.COLUMNS]
            assert read("REVERSED_ITEM")==[target[k] for k in sorted(target)],label
            assert read("REVERSED_BIND")==wanted_bind,label
        assert read("RESTORED_ITEM")==before and read("RESTORED_BIND")==read("BEFORE_BIND"),label
        assert read("FINAL_ITEM")==[[BEFORE[k] for k in boss.COLUMNS]] and not read("FINAL_BIND"),label
        print("RFC_MYSQL_CASE_PASS",label,expected,flush=True)
    execute("clean/replay/reverse","",(25,1,3),True,True)
    execute("item ID collision","INSERT INTO item_template(entry,name) VALUES(102012,'Fixture collision');",(0,1,3))
    execute("case-insensitive name collision","INSERT INTO item_template(entry,name) VALUES(555,'FLINTSTONE BOW');",(0,1,3))
    execute("horn fifth-slot category collision","INSERT INTO item_template(entry,name,spellcategory_5) VALUES(555,'Fixture',65000);",(0,1,3))
    execute("Cuffs preimage drift","UPDATE item_template SET SellPrice=209 WHERE entry=14148;",(25,0,3))
    execute("Cuffs missing","DELETE FROM item_template WHERE entry=14148;",(25,0,3))
    execute("positive spell binding collision","INSERT INTO spell_script_names VALUES(90100,'fixture_other');",(25,1,0))
    execute("negative spell binding collision","INSERT INTO spell_script_names VALUES(-90101,'fixture_other');",(25,1,0))
    execute("script name collision","INSERT INTO spell_script_names VALUES(555,'"+NAME+"');",(25,1,0))
    print("RFC_NATIVE_MYSQL_PASS scenarios=9; exact row readback and rollback; no deployment")

    # Joint transaction rehearsal: abort the ENTIRE content change if any
    # independent guard fails. A temporary procedure belongs only to this
    # disposable fixture. There is deliberately no production commit path.
    procedure = """DELIMITER //
CREATE PROCEDURE rfc_fixture_atomic()
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'OUTCOME',0;
    END;
    START TRANSACTION;
""" + insert + """
    IF ROW_COUNT() <> 25 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='item guard refused';
    END IF;
""" + statement(BEFORE,AFTER) + """
    IF ROW_COUNT() <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cuffs guard refused';
    END IF;
""" + binding + """
    IF ROW_COUNT() <> 3 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='binding guard refused';
    END IF;
""" + snapshot("STAGED") + """
    ROLLBACK;
    SELECT 'OUTCOME',1;
END//
DELIMITER ;
"""
    mysql(procedure)
    def atomic_case(label, setup, cleanup, accepted):
        # Committed baseline fixtures in this disposable DB only.
        mysql(setup)
        baseline=mysql(snapshot("BASELINE"))
        got={}
        for line in mysql("SET SESSION sql_mode='STRICT_ALL_TABLES,NO_ENGINE_SUBSTITUTION';\nCALL rfc_fixture_atomic();\n"+snapshot("FINAL")):
            key,value=line.split("\t",1)
            got.setdefault(key,[]).append(json.loads(value))
        assert got.get("OUTCOME")==[int(accepted)],label
        restored = [line.replace("BASELINE_", "FINAL_", 1) for line in baseline]
        # Compare native JSON values, including the exact preimage rows.
        expected={}
        for line in restored:
            key,value=line.split("\t",1)
            expected.setdefault(key,[]).append(json.loads(value))
        for key in ("FINAL_ITEM","FINAL_BIND"):
            assert got.get(key,[])==expected.get(key,[]),label
        if accepted:
            assert got.get("STAGED_ITEM")==[[AFTER[k] for k in boss.COLUMNS]]+[[r[k] for k in boss.COLUMNS] for r in rows],label
            assert got.get("STAGED_BIND")==BINDINGS,label
        else:
            assert "STAGED_ITEM" not in got and "STAGED_BIND" not in got,label
        mysql(cleanup)
        assert mysql(snapshot("BASELINE"))==initial,label
        print("RFC_MYSQL_ATOMIC_CASE_PASS",label,accepted,flush=True)
    initial=mysql(snapshot("BASELINE"))
    atomic_case("clean complete rehearsal","SELECT 1;","SELECT 1;",True)
    atomic_case("item collision","INSERT INTO item_template(entry,name) VALUES(102012,'Fixture collision');","DELETE FROM item_template WHERE entry=102012;",False)
    atomic_case("Cuffs drift after items staged","UPDATE item_template SET SellPrice=209 WHERE entry=14148;","UPDATE item_template SET SellPrice=208 WHERE entry=14148;",False)
    atomic_case("binding collision after items and Cuffs staged","INSERT INTO spell_script_names VALUES(90104,'fixture_other');","DELETE FROM spell_script_names WHERE spell_id=90104 AND ScriptName='fixture_other';",False)
    mysql("DROP PROCEDURE rfc_fixture_atomic;")
    print("RFC_NATIVE_MYSQL_ATOMIC_PASS scenarios=4; full rollback even on late refusal; no content commit")


if __name__=="__main__":
    run(Path(sys.argv[1]),Path(sys.argv[2]))
