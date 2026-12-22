#!/usr/bin/env python3
"""Native disposable MySQL checks of the actual Stage 3 loot and proc fixtures."""
import csv
import sys
from pathlib import Path
import test_boss_mysql as f

LOOT_COLS = "Entry,Item,Reference,Chance,QuestRequired,LootMode,GroupId,MinCount,MaxCount,Comment"
PROC_COLS = ("SpellId,SchoolMask,SpellFamilyName,SpellFamilyMask0,SpellFamilyMask1,"
             "SpellFamilyMask2,ProcFlags,SpellTypeMask,SpellPhaseMask,HitMask,"
             "AttributesMask,DisableEffectsMask,ProcsPerMinute,Chance,Cooldown,Charges")

def run(core, naxx):
    f.DB = "rfc_stage3_loot_fixture"
    assert f.mysql("SELECT COUNT(*) FROM information_schema.schemata WHERE schema_name='rfc_stage3_loot_fixture';", False) == ["0"]
    f.mysql("CREATE DATABASE rfc_stage3_loot_fixture CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;", False)
    f.mysql("".join(f.ddl(core, table) for table in
             ("item_template","creature_template","creature_loot_template","reference_loot_template","spell_proc","spell_script_names")))
    directory = naxx/"docs/rfc/stage3"
    with (directory/"set-items.tsv").open() as stream:
        cat = list(csv.DictReader(stream, delimiter="\t"))
    # Synthetic disposable baseline: actual ten item fixture, five unique loot IDs,
    # representative quest row, boss row and existing spell binding.
    item_sql = (directory/"set-items.fixture.sql").read_text()
    assert item_sql.count("ROLLBACK;") == 1
    assert f.mysql(item_sql.replace("ROLLBACK;", "COMMIT;")) == ["10"]
    sources = sorted({int(r["creature"]) for r in cat})
    assert sources == [11318,11319,11322,11323,11324]
    f.mysql("INSERT INTO creature_template(entry,lootid,name) VALUES " +
            ",".join(f"({i},{i},'Fixture creature {i}')" for i in sources)+";"+
            "INSERT INTO creature_loot_template(Entry,Item,Chance,QuestRequired,Comment) VALUES(11324,16746,100,1,'Fixture quest'),(11517,102000,100,0,'Fixture boss');"+
            "INSERT INTO spell_script_names VALUES(90100,'spell_naxx_rfc_boss_area_proc');")
    def loot_snapshot(label):
        return f"SELECT '{label}_LOOT',{LOOT_COLS} FROM creature_loot_template ORDER BY Entry,Item,Reference,GroupId;"
    def proc_snapshot(label):
        return (f"SELECT '{label}_PROC',{PROC_COLS} FROM spell_proc ORDER BY SpellId;"
                f"SELECT '{label}_BIND',spell_id,ScriptName FROM spell_script_names ORDER BY spell_id,ScriptName;")
    def check(label, raw, snapshot, setup, cleanup, counts, additions):
        baseline = f.mysql(snapshot("ROW"))
        f.mysql(setup)
        before = f.mysql(snapshot("ROW"))
        assert raw.count("START TRANSACTION;") == raw.count("ROLLBACK;") == 1
        actual = f.mysql(raw.replace("ROLLBACK;", snapshot("ROW")+"ROLLBACK;"))
        assert actual[:len(counts)] == list(map(str,counts)), (label,actual)
        assert sorted(actual[len(counts):]) == sorted(before+additions), label
        assert f.mysql(snapshot("ROW")) == before, label
        f.mysql(cleanup)
        assert f.mysql(snapshot("ROW")) == baseline, label
        print("RFC_STAGE3_LOOT_SQL_CASE_PASS",label,flush=True)
    loot = (directory/"set-loot.fixture.sql").read_text()
    new_rows = ["ROW_LOOT\t"+"\t".join(map(str,(r["creature"],r["id"],0,r["chance_percent"],0,1,0,1,1,"RFC Stage 3: "+r["name"]))) for r in cat]
    check("ten exact independent drops",loot,loot_snapshot,"","",[10],new_rows)
    check("shared template",loot,loot_snapshot,"INSERT INTO creature_template(entry,lootid,name) VALUES(123456,11324,'Fixture shared');","DELETE FROM creature_template WHERE entry=123456;",[0],[])
    check("wrong loot ID",loot,loot_snapshot,"UPDATE creature_template SET lootid=123456 WHERE entry=11324;","UPDATE creature_template SET lootid=11324 WHERE entry=11324;",[0],[])
    check("existing direct item",loot,loot_snapshot,"INSERT INTO creature_loot_template(Entry,Item) VALUES(123456,102025);","DELETE FROM creature_loot_template WHERE Entry=123456;",[0],[])
    check("existing reference item",loot,loot_snapshot,"INSERT INTO reference_loot_template(Entry,Item) VALUES(123456,102025);","DELETE FROM reference_loot_template WHERE Entry=123456;",[0],[])
    check("wrong set membership",loot,loot_snapshot,"UPDATE item_template SET itemset=0 WHERE entry=102025;","UPDATE item_template SET itemset=910 WHERE entry=102025;",[0],[])
    procs = (directory/"set-procs.fixture.sql").read_text()
    proc_rows = ["ROW_PROC\t"+"\t".join(map(str,(i,0,0,0,0,0,flags,typ,2,3,0,0,0,100,0,0))) for i,flags,typ in ((90116,87312,3),(90119,20,1))]
    binds = [f"ROW_BIND\t{i}\tspell_naxx_rfc_set_listener" for i in (90116,90119)]
    check("two exact proc definitions and bindings",procs,proc_snapshot,"","",[2,2],proc_rows+binds)
    check("signed proc collision",procs,proc_snapshot,"INSERT INTO spell_proc(SpellId) VALUES(-90116);","DELETE FROM spell_proc WHERE SpellId=-90116;",[0,2],binds)
    check("signed binding collision",procs,proc_snapshot,"INSERT INTO spell_script_names VALUES(-90119,'fixture_other');","DELETE FROM spell_script_names WHERE spell_id=-90119;",[2,0],proc_rows)
    check("script name collision",procs,proc_snapshot,"INSERT INTO spell_script_names VALUES(777,'spell_naxx_rfc_set_listener');","DELETE FROM spell_script_names WHERE spell_id=777;",[2,0],proc_rows)
    print("RFC_STAGE3_LOOT_SQL_PASS cases=10; individual fixtures rollback; no combined installer yet",flush=True)

if __name__ == "__main__":
    run(Path(sys.argv[1]),Path(sys.argv[2]))
