#!/usr/bin/env python3
"""Test all remaining loot as one transaction, preserving actual Stage 2/3 SQL."""
import re
import subprocess
import sys
from pathlib import Path
import test_boss_mysql as f
from test_set_loot_mysql import LOOT_COLS, PROC_COLS

def run(core,naxx):
    f.DB="acore_world"
    assert f.mysql("SELECT COUNT(*) FROM information_schema.schemata WHERE schema_name='acore_world';",False)==["0"]
    f.mysql("CREATE DATABASE acore_world CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;",False)
    tables=("item_template","creature_template","creature_loot_template","reference_loot_template","quest_template",
            "spell_dbc","spellcategory_dbc","spell_bonus_data","spell_proc","spell_script_names","conditions")
    f.mysql("".join(f.ddl(core,t) for t in tables))
    f.mysql(f.sql_insert(f.BEFORE)+"INSERT INTO item_template(entry,name,Quality,bonding,stackable) VALUES "+
            ",".join(f"({i},'Fixture legacy {i}',2,1,1)" for i in (14145,14147,14149,14150,14151))+";")
    sources=["Ragefire Trogg","Ragefire Shaman","Earthborer","Molten Elemental","Searing Blade Cultist","Searing Blade Enforcer","Searing Blade Warlock"]
    f.mysql("INSERT INTO creature_template(entry,lootid,name) VALUES "+
            ",".join(f"({i},{i},'{name}')" for i,name in enumerate(sources,11318))+";"+
            "INSERT INTO creature_loot_template(Entry,Item,Chance,QuestRequired,Comment) VALUES(11324,16746,100,1,'Fixture quest'),(11520,14540,100,1,'Fixture heart');")
    updater=naxx/"data/sql/db-world"
    assert f.mysql((updater/"2026_12_22_00_rfc_stage2_boss_equipment.sql").read_text())==["RFC_STAGE2_MODULE_INSTALL_COMMITTED\t25\t1\t3"]
    assert f.mysql((updater/"2026_12_22_01_rfc_stage3_equipment_sets.sql").read_text())==["RFC_STAGE3_MODULE_INSTALL_COMMITTED\t10\t10\t2\t2"]
    choices={5730:[15443,15445,15424,15444],5724:[15453,15452],5725:[15449,15450,15451],
             14356:[15451,15449,15450],5761:[]}
    for id,old in choices.items():
        columns=["ID","LogTitle","RewardMoney","RequiredItemId1","RequiredItemCount1"]
        vals=[str(id),"'Synthetic quest'",str(800 if id==5761 else 123),str(14540 if id==5761 else 14395),"1"]
        for i,item in enumerate(old,1):
            columns += [f"RewardChoiceItemID{i}",f"RewardChoiceItemQuantity{i}"]
            vals += [str(item),"1"]
        f.mysql("INSERT INTO quest_template("+",".join(columns)+") VALUES("+",".join(vals)+");")
    directory=naxx/"docs/rfc/stages4-5"
    sql=(directory/"2026_12_22_02_rfc_remaining_loot.sql.review").read_text()
    fixtures=[(directory/p).read_text() for p in ("remaining-items.fixture.sql","ordinary-loot.fixture.sql","quest-choices.fixture.sql")]
    statements=[s.strip() for raw in fixtures for s in re.split(r"SELECT ROW_COUNT\(\) AS [a-z0-9_]+;\s*",raw.split("START TRANSACTION;")[1].split("ROLLBACK;")[0]) if s.strip()]
    assert len(statements)==7 and all(sql.count(s)==1 for s in statements)
    def snapshot():
        return f.mysql(f.snapshot("ROW")+
            f"SELECT 'LOOT',{LOOT_COLS} FROM creature_loot_template ORDER BY Entry,Item,Reference,GroupId;"+
            f"SELECT 'REF',{LOOT_COLS} FROM reference_loot_template ORDER BY Entry,Item,Reference,GroupId;"+
            f"SELECT 'PROC',{PROC_COLS} FROM spell_proc ORDER BY SpellId;"+
            "SELECT 'QUEST',q.* FROM quest_template q ORDER BY ID;"+
            "SELECT 'CREATURE',entry,lootid,name FROM creature_template ORDER BY entry;"+
            "SELECT 'OVERRIDE',ID FROM spell_dbc ORDER BY ID;"+
            "SELECT 'BONUS',entry,direct_bonus,dot_bonus,ap_bonus,ap_dot_bonus FROM spell_bonus_data ORDER BY entry;"+
            "SELECT 'CONDITION',SourceTypeOrReferenceId,SourceGroup,SourceEntry,ConditionTypeOrReference FROM conditions ORDER BY SourceTypeOrReferenceId,SourceGroup,SourceEntry;")
    routine="SELECT COUNT(*) FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA='acore_world' AND ROUTINE_NAME='rfc_remaining_loot_install';"
    baseline=snapshot()
    def refuse(label,setup="",cleanup=""):
        original=snapshot()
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
        f.mysql("DROP PROCEDURE acore_world.rfc_remaining_loot_install;")
        f.mysql(cleanup)
        assert snapshot()==original,label
        print("RFC_REMAINING_REFUSE_PASS",label,flush=True)
    refuse("missing Stage3 set drop","UPDATE creature_loot_template SET Item=999999 WHERE Item=102025;","UPDATE creature_loot_template SET Item=102025 WHERE Item=999999;")
    refuse("item ID collision","INSERT INTO item_template(entry,name) VALUES(102035,'Fixture occupied');","DELETE FROM item_template WHERE entry=102035;")
    refuse("shared source","INSERT INTO creature_template(entry,lootid,name) VALUES(999999,11320,'Fixture shared');","DELETE FROM creature_template WHERE entry=999999;")
    refuse("wrong source name after items","UPDATE creature_template SET name='Wrong' WHERE entry=11320;","UPDATE creature_template SET name='Earthborer' WHERE entry=11320;")
    refuse("rare already in generic loot","INSERT INTO creature_loot_template(Entry,Item) VALUES(999999,102040);","DELETE FROM creature_loot_template WHERE Entry=999999;")
    refuse("reference collision","INSERT INTO reference_loot_template(Entry,Item) VALUES(999999,102041);","DELETE FROM reference_loot_template WHERE Entry=999999;")
    refuse("spell override","INSERT INTO spell_bonus_data(entry) VALUES(90108);","DELETE FROM spell_bonus_data WHERE entry=90108;")
    refuse("signed binding","INSERT INTO spell_script_names VALUES(-90107,'fixture_other');","DELETE FROM spell_script_names WHERE spell_id=-90107;")
    refuse("old reward replaced after items and loot","UPDATE quest_template SET RewardChoiceItemID1=999999 WHERE ID=5730;","UPDATE quest_template SET RewardChoiceItemID1=15443 WHERE ID=5730;")
    refuse("duplicate old reward","UPDATE quest_template SET RewardChoiceItemID2=15443 WHERE ID=5730;","UPDATE quest_template SET RewardChoiceItemID2=15445 WHERE ID=5730;")
    refuse("old quantity drift","UPDATE quest_template SET RewardChoiceItemQuantity1=2 WHERE ID=5724;","UPDATE quest_template SET RewardChoiceItemQuantity1=1 WHERE ID=5724;")
    refuse("late occupied quest slot","UPDATE quest_template SET RewardChoiceItemID2=999999,RewardChoiceItemQuantity2=1 WHERE ID=5761;","UPDATE quest_template SET RewardChoiceItemID2=0,RewardChoiceItemQuantity2=0 WHERE ID=5761;")
    refuse("unexpected quest trigger","CREATE TRIGGER rfc_fixture_trigger BEFORE UPDATE ON quest_template FOR EACH ROW SET NEW.RewardMoney=NEW.RewardMoney;","DROP TRIGGER rfc_fixture_trigger;")
    assert snapshot()==baseline
    # Exact full quest rows and item/loot snapshots from original fixture statements.
    query=f.snapshot("ROW")+f"SELECT 'LOOT',{LOOT_COLS} FROM creature_loot_template ORDER BY Entry,Item,Reference,GroupId;SELECT 'QUEST',q.* FROM quest_template q ORDER BY ID;"
    staged=f.mysql("START TRANSACTION;\n"+"\n".join(statements)+"\n"+query+"ROLLBACK;")
    assert snapshot()==baseline
    assert f.mysql(sql)==["RFC_REMAINING_LOOT_INSTALL_COMMITTED\t15\t5\t5\t8"]
    assert f.mysql(routine)==["0"] and f.mysql(query)==staged
    assert f.mysql("SELECT COUNT(*) FROM item_template WHERE entry BETWEEN 102035 AND 102049;")==["15"]
    assert f.mysql("SELECT COUNT(*) FROM creature_loot_template WHERE Item BETWEEN 102035 AND 102039;")==["5"]
    assert f.mysql("SELECT COUNT(*) FROM creature_loot_template WHERE Item BETWEEN 102040 AND 102049;")==["0"]
    for id,old in choices.items():
        expected=old+{5730:[102043,102044],5724:[102045,102046],5725:[102047],14356:[102047],5761:[102048,102049]}[id]
        expected=expected+[0]*(6-len(expected))
        cols=",".join(f"RewardChoiceItemID{i},RewardChoiceItemQuantity{i}" for i in range(1,7))
        assert f.mysql(f"SELECT {cols} FROM quest_template WHERE ID={id};")==["\t".join(str(v) for x in expected for v in (x,int(bool(x))))]
    assert f.mysql("SELECT RewardMoney,RequiredItemId1,RequiredItemCount1 FROM quest_template WHERE ID=5761;")==["800\t14540\t1"]
    print("RFC_REMAINING_COMMIT_PASS items=15 drops=5 quests=5 choices=8",flush=True)
    refuse("committed replay")
    print("RFC_REMAINING_ATOMIC_MYSQL_PASS scenarios=15; disposable synthetic quest baseline",flush=True)

if __name__=="__main__":
    run(Path(sys.argv[1]),Path(sys.argv[2]))
