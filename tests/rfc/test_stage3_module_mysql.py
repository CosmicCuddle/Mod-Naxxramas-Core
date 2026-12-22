#!/usr/bin/env python3
"""Combined Stage 3 migration, with actual Stage 2 migration as synthetic baseline."""
import hashlib
import subprocess
import sys
from pathlib import Path
import test_boss_mysql as f
from test_set_loot_mysql import LOOT_COLS, PROC_COLS

def run(core, naxx):
    f.DB = "acore_world"
    assert f.mysql("SELECT COUNT(*) FROM information_schema.schemata WHERE schema_name='acore_world';",False)==["0"]
    f.mysql("CREATE DATABASE acore_world CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;",False)
    tables = ("item_template","creature_template","creature_loot_template",
              "reference_loot_template","spell_proc","spell_script_names",
              "spell_dbc","spell_bonus_data","conditions","spellcategory_dbc")
    f.mysql("".join(f.ddl(core,t) for t in tables))
    legacy = (14145,14147,14149,14150,14151)
    f.mysql(f.sql_insert(f.BEFORE) + "INSERT INTO item_template(entry,name,Quality,bonding,stackable) VALUES " +
            ",".join(f"({i},'Fixture legacy {i}',2,1,1)" for i in legacy)+";")
    stage2 = naxx/"data/sql/db-world/2026_12_22_00_rfc_stage2_boss_equipment.sql"
    assert hashlib.sha256(stage2.read_bytes()).hexdigest()=="3ea56944daf14342002c6d1484f6038fd55facb83c2d927c6c7012abfd33ea87"
    assert f.mysql(stage2.read_text())==["RFC_STAGE2_MODULE_INSTALL_COMMITTED\t25\t1\t3"]
    sources = (11318,11319,11322,11323,11324)
    f.mysql("INSERT INTO creature_template(entry,lootid,name) VALUES "+
            ",".join(f"({i},{i},'Fixture creature {i}')" for i in sources)+";"+
            "INSERT INTO creature_loot_template(Entry,Item,Chance,QuestRequired,Comment) VALUES(11324,16746,100,1,'Fixture quest'),(11517,102000,100,0,'Fixture boss');")
    directory=naxx/"docs/rfc/stage3"
    sql=(directory/"2026_12_22_01_rfc_stage3_equipment_sets.sql.review").read_text()
    fixtures=[(directory/p).read_text() for p in ("set-items.fixture.sql","set-loot.fixture.sql","set-procs.fixture.sql")]
    import re
    statements=[s.strip() for raw in fixtures for s in re.split(r"SELECT ROW_COUNT\(\) AS [a-z_]+;\s*",raw.split("START TRANSACTION;")[1].split("ROLLBACK;")[0]) if s.strip()]
    assert len(statements)==4 and all(sql.count(s)==1 for s in statements)
    print("RFC_STAGE3_MODULE_SHA256",hashlib.sha256(sql.encode()).hexdigest(),flush=True)
    def snapshot():
        return f.mysql(f.snapshot("ROW") +
            f"SELECT 'LOOT',{LOOT_COLS} FROM creature_loot_template ORDER BY Entry,Item,Reference,GroupId;"+
            f"SELECT 'REF',{LOOT_COLS} FROM reference_loot_template ORDER BY Entry,Item,Reference,GroupId;"+
            f"SELECT 'PROC',{PROC_COLS} FROM spell_proc ORDER BY SpellId;"+
            "SELECT 'CREATURE',entry,lootid FROM creature_template ORDER BY entry;"+
            "SELECT 'OVERRIDE',ID FROM spell_dbc ORDER BY ID;"+
            "SELECT 'BONUS',entry,direct_bonus,dot_bonus,ap_bonus,ap_dot_bonus FROM spell_bonus_data ORDER BY entry;"+
            "SELECT 'CONDITION',SourceTypeOrReferenceId,SourceGroup,SourceEntry,ConditionTypeOrReference FROM conditions ORDER BY SourceTypeOrReferenceId,SourceGroup,SourceEntry;")
    routine="SELECT COUNT(*) FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA='acore_world' AND ROUTINE_NAME='rfc_stage3_module_install';"
    baseline=snapshot()
    def refuse(label,setup="",cleanup="",expected=None):
        original=snapshot() if expected is None else expected
        f.mysql(setup)
        before=snapshot()
        try:
            f.mysql(sql)
        except subprocess.CalledProcessError as exc:
            assert exc.returncode==1
        else:
            raise AssertionError("Unexpected commit: "+label)
        assert f.mysql(routine)==["1"],label
        assert snapshot()==before,label
        f.mysql("DROP PROCEDURE acore_world.rfc_stage3_module_install;")
        f.mysql(cleanup)
        assert snapshot()==original,label
        print("RFC_STAGE3_ATOMIC_REFUSE_PASS",label,flush=True)
    refuse("stage2 dependency", "UPDATE item_template SET bonding=2 WHERE entry=102000;", "UPDATE item_template SET bonding=1 WHERE entry=102000;")
    refuse("item collision","INSERT INTO item_template(entry,name) VALUES(102025,'Fixture occupied');","DELETE FROM item_template WHERE entry=102025;")
    refuse("set membership collision","INSERT INTO item_template(entry,name,itemset) VALUES(999999,'Fixture set',911);","DELETE FROM item_template WHERE entry=999999;")
    refuse("shared source after items","INSERT INTO creature_template(entry,lootid,name) VALUES(999999,11324,'Fixture shared');","DELETE FROM creature_template WHERE entry=999999;")
    refuse("reference collision after items","INSERT INTO reference_loot_template(Entry,Item) VALUES(999999,102025);","DELETE FROM reference_loot_template WHERE Entry=999999;")
    refuse("signed proc collision after loot","INSERT INTO spell_proc(SpellId) VALUES(-90116);","DELETE FROM spell_proc WHERE SpellId=-90116;")
    refuse("late binding collision after procs","INSERT INTO spell_script_names VALUES(-90119,'fixture_other');","DELETE FROM spell_script_names WHERE spell_id=-90119;")
    refuse("spell DBC override","INSERT INTO spell_dbc(ID) VALUES(90122);","DELETE FROM spell_dbc WHERE ID=90122;")
    refuse("bonus coefficient override","INSERT INTO spell_bonus_data(entry) VALUES(90122);","DELETE FROM spell_bonus_data WHERE entry=90122;")
    refuse("loot condition collision","INSERT INTO conditions(SourceTypeOrReferenceId,SourceGroup,SourceEntry) VALUES(1,11324,102025);","DELETE FROM conditions WHERE SourceTypeOrReferenceId=1 AND SourceGroup=11324 AND SourceEntry=102025;")
    refuse("unexpected trigger","CREATE TRIGGER rfc_fixture_trigger BEFORE INSERT ON creature_loot_template FOR EACH ROW SET NEW.Chance=NEW.Chance;","DROP TRIGGER rfc_fixture_trigger;")
    assert snapshot()==baseline
    # Obtain exact expected result from independently tested original fixture
    # statements, in one temporary transaction, with a complete rollback.
    query = (f.snapshot("ROW")+f"SELECT 'LOOT',{LOOT_COLS} FROM creature_loot_template ORDER BY Entry,Item,Reference,GroupId;"+
             f"SELECT 'PROC',{PROC_COLS} FROM spell_proc ORDER BY SpellId;")
    staged=f.mysql("START TRANSACTION;\n"+"\n".join(statements)+"\n"+query+"ROLLBACK;")
    assert snapshot()==baseline
    assert f.mysql(sql)==["RFC_STAGE3_MODULE_INSTALL_COMMITTED\t10\t10\t2\t2"]
    assert f.mysql(routine)==["0"]
    assert f.mysql(query)==staged
    actual=snapshot()
    assert len(actual)==len(baseline)+24
    assert set(baseline).issubset(actual)
    print("RFC_STAGE3_ATOMIC_COMMIT_PASS exact additions=24; Stage2 and legacy rows preserved",flush=True)
    refuse("committed replay",expected=actual)
    print("RFC_STAGE3_ATOMIC_MYSQL_PASS scenarios=13; direct disposable migration; no live deployment",flush=True)

if __name__=="__main__":
    run(Path(sys.argv[1]),Path(sys.argv[2]))
