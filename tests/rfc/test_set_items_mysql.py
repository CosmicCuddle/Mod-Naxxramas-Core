#!/usr/bin/env python3
"""Verify the actual rollback-only ten-item fixture on hosted disposable MySQL."""
import csv
import json
import sys
from pathlib import Path
import test_boss_mysql as f


def run(core, naxx):
    f.DB = "rfc_stage3_items_fixture"
    assert f.mysql("SELECT COUNT(*) FROM information_schema.schemata WHERE schema_name='rfc_stage3_items_fixture';",False) == ["0"]
    f.mysql("CREATE DATABASE rfc_stage3_items_fixture CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;",False)
    f.mysql(f.ddl(core,"item_template")+f.ddl(core,"spell_script_names"))
    with (naxx/"docs/rfc/stage3/set-items.tsv").open() as stream:
        cat = list(csv.DictReader(stream,delimiter="\t"))
    assert [int(r["id"]) for r in cat] == list(range(102025,102035))
    expected = []
    for row in cat:
        n = lambda k: int(row[k])
        a = dict.fromkeys(f.boss.COLUMNS,0)
        a.update(entry=n("id"), name=row["name"], subclass=n("subclass"),
                 SoundOverrideSubclass=-1, displayid=n("display"), Quality=2,
                 BuyCount=1, BuyPrice=n("buy"), SellPrice=n("sell"),
                 InventoryType=n("slot"), AllowableClass=-1, AllowableRace=-1,
                 ItemLevel=n("ilvl"), RequiredLevel=n("req"), stackable=1,
                 armor=n("armor"), bonding=2, description="", Material=7 if n("subclass")==1 else 5,
                 itemset=n("set"), MaxDurability=n("durability"),
                 RequiredDisenchantSkill=n("de_skill"), DisenchantID=n("de_id"),
                 ScriptName="", VerifiedBuild=None)
        a["class"] = 4
        for i in range(1,6):
            a[f"spellcooldown_{i}"] = a[f"spellcategorycooldown_{i}"] = -1
        for i,pair in enumerate(row["stats"].split(","),1):
            a[f"stat_type{i}"],a[f"stat_value{i}"]=map(int,pair.split(":"))
        expected.append([a[k] for k in f.boss.COLUMNS])
    # Preserve a representative existing Stage 2 boss item and Cuffs;
    # neither is touched by the new fixture.
    old = dict(f.AFTER)
    old.update(entry=102000,name="Fixture boss item")
    f.mysql(f.sql_insert(f.AFTER)+f.sql_insert(old))
    raw = (naxx/"docs/rfc/stage3/set-items.fixture.sql").read_text()
    assert raw.count("START TRANSACTION;") == raw.count("ROLLBACK;") == 1
    assert raw.count("SELECT ROW_COUNT() AS inserted_set_fixture_rows;") == 1
    trial = raw.replace("ROLLBACK;",f.snapshot("STAGED")+"ROLLBACK;")
    cases = [
        ("clean", "", "", 10),
        ("existing ID","INSERT INTO item_template(entry,name) VALUES(102028,'Existing item');","DELETE FROM item_template WHERE entry=102028;",0),
        ("name collision","INSERT INTO item_template(entry,name) VALUES(100000,'SEARING BLADE HOOD');","DELETE FROM item_template WHERE entry=100000;",0),
        ("set collision","INSERT INTO item_template(entry,name,itemset) VALUES(100000,'Existing set item',911);","DELETE FROM item_template WHERE entry=100000;",0),
    ]
    baseline = f.mysql(f.snapshot("ROW"))
    for label, setup, cleanup, count in cases:
        f.mysql(setup)
        before = f.mysql(f.snapshot("ROW"))
        output = f.mysql(trial)
        assert output[0] == str(count), (label,output[:1])
        actual = [json.loads(s.split("\t",1)[1]) for s in output[1:] if s.startswith("STAGED_ITEM\t")]
        preserved = [json.loads(s.split("\t",1)[1]) for s in before if s.startswith("ROW_ITEM\t")]
        wanted = sorted(preserved+(expected if count else []),key=lambda a:a[0])
        assert actual == wanted, label
        assert f.mysql(f.snapshot("ROW")) == before, label
        f.mysql(cleanup)
        assert f.mysql(f.snapshot("ROW")) == baseline, label
        print("RFC_SET_ITEMS_CASE_PASS", label, count, flush=True)
    print("RFC_SET_ITEMS_MYSQL_PASS cases=4; ten rows x138 exact; rollback only",flush=True)


if __name__ == "__main__":
    run(Path(sys.argv[1]),Path(sys.argv[2]))
