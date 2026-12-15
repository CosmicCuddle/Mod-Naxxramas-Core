"""Isolated PLR migration 07 tests, including historical 00-06 regression. Synthetic only."""
import os
from pathlib import Path
import re
import subprocess
import sys
import time

CORE = "fb0613c2ffb00e305891669c55edfbff3800387b"
TABLES = (
    "creature_template", "creature_template_model", "creature_model_info",
    "creature", "creature_equip_template", "creature_queststarter",
    "creature_questender", "creature_template_addon", "creature_template_movement",
    "creature_template_locale", "creature_text", "creature_text_locale",
    "smart_scripts", "creature_onkill_reputation", "creature_loot_template",
    "creature_default_trainer", "conditions", "quest_template", "quest_template_locale",
)
FIXTURE = """
INSERT INTO creature_template(entry,name,faction,npcflag) VALUES
(91000,'Elder Stonehoof',29,3),(91001,'Witness ancestral ceremony',29,0),
(100,'fixture A',29,0),(101,'fixture B',29,0),(102,'fixture C',29,0);
INSERT INTO creature_template_model(CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability)
VALUES (100,0,2083,1,1),(101,0,14496,1,1),(102,0,4513,1,1);
INSERT INTO creature_model_info(DisplayID) VALUES (2083),(14496),(4513);
INSERT INTO creature(guid,id1,position_x,position_y,orientation) VALUES (1,91000,10,20,1.5);
INSERT INTO quest_template(ID,LogTitle,AllowableRaces,QuestSortID,RequiredNpcOrGo1,RequiredNpcOrGoCount1,RewardXPDifficulty,LogDescription)
VALUES (91002,'Voices Within the Smoke',32,-1011,91001,1,5,'Preserve this text'),
(91003,'Beyond the Plains',32,-1011,91002,1,3,'Preserve adjacent quest');
"""

def run(args, sql=None, check=True):
    p = subprocess.run(args, input=sql, text=True, encoding="utf-8", capture_output=True, timeout=120)
    if check and p.returncode:
        raise RuntimeError(f"{args[0]}: {p.stderr[-4000:]}")
    return p

def main():
    assert os.environ.get("GITHUB_ACTIONS") == "true"
    assert os.environ.get("RUNNER_ENVIRONMENT") == "github-hosted"
    module, core = map(Path, sys.argv[1:3])
    assert run(["git", "-C", str(core), "rev-parse", "HEAD"]).stdout.strip() == CORE
    candidate = (module / "docs/install/plainsrunning-quest-chain/27_ancestral_ritual_forward_candidate.sql").read_text()
    from sql_playthrough_polish_test import TABLES as HISTORICAL_TABLES, FIXTURE as HISTORICAL_FIXTURE
    all_tables = tuple(dict.fromkeys(TABLES + HISTORICAL_TABLES))
    ddl = []
    for table in all_tables:
        src = (core / "data/sql/base/db_world" / (table + ".sql")).read_text()
        match = re.search(r"^CREATE TABLE .+?;\s*$", src, re.M | re.S)
        assert match and "ENGINE=InnoDB" in match.group(0), table
        ddl.append(match.group(0))
    tag = os.environ["PLR_TEST_MYSQL_TAG"]
    assert tag in ("8.0.46", "8.4")
    cid = run(["docker", "run", "-d", "--network", "none",
               "-e", "MYSQL_ALLOW_EMPTY_PASSWORD=yes", "mysql:" + tag]).stdout.strip()
    assert re.fullmatch(r"[0-9a-f]{64}", cid)
    def mysql(sql, db="acore_world", check=True):
        assert db in ("acore_world", "plr_wrong", None)
        args = ["docker", "exec", "-i", cid, "mysql", "--no-defaults",
                "--batch", "--raw", "--skip-column-names", "--default-character-set=utf8mb4", "-uroot"]
        return run(args + ([db] if db else []), sql, check)
    def setup(db="acore_world"):
        mysql(f"DROP DATABASE IF EXISTS {db}; CREATE DATABASE {db} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;", None)
        mysql("\n".join(ddl) + FIXTURE, db)
    def snapshot(db="acore_world"):
        return run(["docker", "exec", cid, "mysqldump", "--no-defaults", "-uroot",
                    "--skip-comments", "--skip-dump-date", "--skip-lock-tables",
                    "--no-tablespaces", "--order-by-primary", "--skip-extended-insert",
                    "--no-create-info", "--skip-add-locks", "--skip-disable-keys",
                    "--skip-triggers", db, *all_tables]).stdout
    def apply(mode, affected, db="acore_world", sql=candidate):
        p = mysql(sql, db)
        assert f"{mode}\t{affected}\t1" in p.stdout.splitlines(), p.stdout
    def refuse(name, db="acore_world", sql=candidate):
        before = snapshot(db)
        p = mysql(sql, db, False)
        assert p.returncode != 0, (name, p.stdout)
        assert snapshot(db) == before, name
        print("PASS", name, flush=True)
    try:
        assert run(["docker", "inspect", "--format", "{{.HostConfig.NetworkMode}}", cid]).stdout.strip() == "none"
        for _ in range(60):
            if mysql("SELECT 1;", None, False).returncode == 0:
                time.sleep(2)
                if mysql("SELECT 1;", None, False).returncode == 0:
                    break
            time.sleep(2)
        else:
            raise RuntimeError("MySQL did not start")
        print(mysql("SELECT VERSION();", None).stdout, flush=True)
        setup()
        before = snapshot()
        apply("INSTALL", 7)
        after = snapshot()
        # Compare entire persistent row delta; only six added spirit rows and one replaced quest row.
        old_rows = set(x for x in before.splitlines() if x.startswith("INSERT INTO "))
        new_rows = set(x for x in after.splitlines() if x.startswith("INSERT INTO "))
        assert len(new_rows-old_rows) == 7 and len(old_rows-new_rows) == 1
        assert all(x.startswith("INSERT INTO `quest_template`") for x in old_rows-new_rows)
        assert mysql("SELECT LogTitle,RequiredNpcOrGo1,RequiredNpcOrGoCount1,RewardXPDifficulty,LogDescription FROM quest_template WHERE ID=91002;").stdout.strip() == "Shu'halo of Old\t91001\t1\t5\tPreserve this text"
        assert mysql("SELECT COUNT(*) FROM creature WHERE id1 IN (91007,91008,91009) OR id2 IN (91007,91008,91009) OR id3 IN (91007,91008,91009);").stdout.strip() == "0"
        print("PASS initial install and seven-row delta", flush=True)
        apply("REPLAY", 0)
        assert snapshot() == after
        print("PASS exact replay", flush=True)
        mysql("UPDATE creature_template SET HealthModifier=2 WHERE entry=91007;")
        refuse("changed template despite matching identity")
        setup()
        apply("INSTALL", 7)
        mysql("DELETE FROM creature_template_model WHERE CreatureID=91008;")
        refuse("partial installed state")
        for name, mutation in (
            ("template collision", "INSERT INTO creature_template(entry,name) VALUES (91007,'unrelated');"),
            ("orphan model", "INSERT INTO creature_template_model(CreatureID,CreatureDisplayID) VALUES (91008,14496);"),
            ("secondary spawn slot", "INSERT INTO creature(guid,id2) VALUES (2,91009);"),
            ("third spawn slot", "INSERT INTO creature(guid,id3) VALUES (2,91007);"),
            ("orphan addon", "INSERT INTO creature_template_addon(entry) VALUES (91007);"),
            ("orphan movement", "INSERT INTO creature_template_movement(CreatureId) VALUES (91008);"),
            ("existing localized title", "INSERT INTO quest_template_locale(ID,locale,Title) VALUES (91002,'deDE','Existing translation');"),
            ("unapproved quest title", "UPDATE quest_template SET LogTitle='Unrelated' WHERE ID=91002;"),
            ("changed quest objective", "UPDATE quest_template SET RequiredNpcOrGo1=91002 WHERE ID=91002;"),
            ("missing model info", "DELETE FROM creature_model_info WHERE DisplayID=2083;"),
            ("wrong quest category", "UPDATE quest_template SET QuestSortID=0 WHERE ID=91002;"),
            ("unexpected existing title only", "UPDATE quest_template SET LogTitle='Shu''halo of Old' WHERE ID=91002;"),
        ):
            setup()
            mysql(mutation)
            refuse(name)
        setup()
        broken = candidate.replace("SET @plr06_written_t := ROW_COUNT();",
                                   "SET @plr06_written_t := ROW_COUNT();\nINSERT INTO plr06_guard VALUES (1);", 1)
        assert broken != candidate
        refuse("injected mid-transaction error", sql=broken)
        setup("plr_wrong")
        refuse("wrong schema", db="plr_wrong")
        # Exercise the exact installed historical files, not reconstructed quest rows.
        # This is a direct SQL sequence, not native updater ledger verification.
        mysql("DROP DATABASE acore_world; CREATE DATABASE acore_world CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;", None)
        mysql("\n".join(ddl) + HISTORICAL_FIXTURE)
        mysql("""INSERT INTO creature_template(entry,name,faction) VALUES
(100,'fixture A',29),(101,'fixture B',29),(102,'fixture C',29);
INSERT INTO creature_template_model(CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability)
VALUES (100,0,2083,1,1),(101,0,14496,1,1),(102,0,4513,1,1);
INSERT INTO creature_model_info(DisplayID) VALUES (2083),(14496),(4513);""")
        migration_dir = module / "data/sql/db-world"
        historical = tuple(migration_dir / ("2026_12_15_" + name + ".sql") for name in (
            "00_plr_quest_chain", "01_plr_optional_breadcrumb", "02_plr_quest_title",
            "03_plr_preparations_dialogue", "04_plr_playthrough_polish", "05_plr_quest_sort"))
        for path in historical:
            mysql(path.read_text(encoding="utf-8"))
        # Mimic the owner placing the Elder after initial installation.
        mysql("INSERT INTO creature(guid,id1,position_x,position_y,orientation) VALUES (1,91000,10,20,1.5);")
        before = snapshot()
        apply("INSTALL", 7)
        after = snapshot()
        old_rows = set(x for x in before.splitlines() if x.startswith("INSERT INTO "))
        new_rows = set(x for x in after.splitlines() if x.startswith("INSERT INTO "))
        assert len(new_rows-old_rows) == 7 and len(old_rows-new_rows) == 1
        assert all(x.startswith("INSERT INTO `quest_template`") for x in old_rows-new_rows)
        assert mysql("SELECT COUNT(*) FROM quest_template WHERE ID IN (91000,91001,91002,91003,91004,91005,91006,91007,91008,91100) AND QuestSortID=-1011;").stdout.strip() == "10"
        assert mysql("SELECT MoneyCost FROM trainer_spell WHERE TrainerId=37 AND SpellId=90068;").stdout.strip() == "150000"
        assert mysql("SELECT id1,position_x,position_y,orientation FROM creature WHERE guid=1;").stdout.strip() == "91000\t10\t20\t1.5"
        print("PASS exact historical 00-05 plus 06 install and seven-row delta", flush=True)
        apply("REPLAY", 0)
        assert snapshot() == after
        print("PASS 06 replay after full historical sequence", flush=True)
        # Test the exact approved wording + independent quest gate candidate.
        gate = (module / "docs/install/plainsrunning-quest-chain/31_regional_dialogue_gate_candidate.sql").read_text()
        before_gate = snapshot()
        p = mysql(gate)
        assert p.stdout.splitlines() == ["1"] * 6 + ["6"], p.stdout
        after_gate = snapshot()
        old_rows = set(x for x in before_gate.splitlines() if x.startswith("INSERT INTO "))
        new_rows = set(x for x in after_gate.splitlines() if x.startswith("INSERT INTO "))
        assert len(old_rows-new_rows) == 6 and len(new_rows-old_rows) == 12
        assert all(x.startswith(("INSERT INTO `npc_text`", "INSERT INTO `gossip_menu_option`")) for x in old_rows-new_rows)
        assert mysql("SELECT SourceEntry,ElseGroup,ConditionValue1 FROM conditions WHERE ConditionTypeOrReference=107 ORDER BY SourceEntry,ElseGroup;").stdout.splitlines() == [f"{q}\t{g}\t{q}" for q in (91004,91005,91006) for g in (0,1)]
        assert mysql("SELECT OptionText FROM gossip_menu_option WHERE MenuID IN (31011,31021,31031) AND OptionID=90 ORDER BY MenuID;").stdout.splitlines() == ["How may I be of assistance?", "What would you have me do?", "How may I help?"]
        print("PASS 07 install after exact historical 00-06; six updates and six added gates", flush=True)
        p = mysql(gate)
        assert p.stdout.splitlines() == ["0"] * 7, p.stdout
        assert snapshot() == after_gate
        print("PASS 07 exact replay", flush=True)
        mysql("DELETE FROM conditions WHERE SourceEntry=91004 AND ConditionTypeOrReference=107 AND ElseGroup=0;")
        refuse("07 partial gate refuses without writes", sql=gate)
        mysql("INSERT INTO conditions (SourceTypeOrReferenceId,SourceEntry,ElseGroup,ConditionTypeOrReference,ConditionValue1,Comment) VALUES(19,91004,0,107,91004,'PLR: regional dialogue completed');")
        mysql("UPDATE npc_text SET text0_0='Unexpected text' WHERE ID=91011;")
        refuse("07 wording drift refuses without writes", sql=gate)
        # Restore original exact full post-state before other tests.
        mysql("UPDATE npc_text SET text0_0=text0_1 WHERE ID=91011;")
        mysql("INSERT INTO conditions (SourceTypeOrReferenceId,SourceEntry,ConditionTypeOrReference,ConditionValue1) VALUES(19,12345,107,12345);")
        refuse("07 unrelated type collision refuses without writes", sql=gate)
        mysql("DELETE FROM conditions WHERE SourceEntry=12345 AND ConditionTypeOrReference=107;")
        assert snapshot() == after_gate
        # Restore the 06-only snapshot for the remaining original regression cases.
        mysql("DROP DATABASE acore_world; CREATE DATABASE acore_world CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;", None)
        mysql("\n".join(ddl) + HISTORICAL_FIXTURE)
        mysql("""INSERT INTO creature_template(entry,name,faction) VALUES
(100,'fixture A',29),(101,'fixture B',29),(102,'fixture C',29);
INSERT INTO creature_template_model(CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability)
VALUES (100,0,2083,1,1),(101,0,14496,1,1),(102,0,4513,1,1);
INSERT INTO creature_model_info(DisplayID) VALUES (2083),(14496),(4513);""")
        for path in historical:
            mysql(path.read_text(encoding="utf-8"))
        mysql("INSERT INTO creature(guid,id1,position_x,position_y,orientation) VALUES (1,91000,10,20,1.5);")
        apply("INSTALL", 7)
        assert snapshot() == before_gate
        broken_gate = gate.replace("SELECT ROW_COUNT() AS dialogue_conditions_changed;", "SELECT ROW_COUNT() AS dialogue_conditions_changed;\nINSERT INTO plr_dialogue_guard VALUES (1);")
        assert broken_gate != gate
        refuse("07 injected failure rolls back wording and gates", sql=broken_gate)
        refuse("forced historical 00 replay after 06", sql=historical[0].read_text(encoding="utf-8"))
        refuse("forced historical 05 replay after 06", sql=historical[5].read_text(encoding="utf-8"))
        # Owner-confirmed single-entry layout: alter only the disposable fixture.
        def single_layout():
            mysql("ALTER TABLE creature DROP COLUMN id2, DROP COLUMN id3, RENAME COLUMN id1 TO id;")
        setup()
        single_layout()
        before = snapshot()
        apply("INSTALL", 7)
        after = snapshot()
        old_rows = set(x for x in before.splitlines() if x.startswith("INSERT INTO "))
        new_rows = set(x for x in after.splitlines() if x.startswith("INSERT INTO "))
        assert len(new_rows-old_rows) == 7 and len(old_rows-new_rows) == 1
        assert mysql("SELECT id FROM creature WHERE guid=1;").stdout.strip() == "91000"
        print("PASS single-entry layout install", flush=True)
        apply("REPLAY", 0)
        assert snapshot() == after
        print("PASS single-entry layout replay", flush=True)
        setup()
        single_layout()
        mysql("INSERT INTO creature(guid,id) VALUES (2,91009);")
        refuse("single-entry spawn collision")
        setup()
        mysql("ALTER TABLE creature DROP COLUMN id3;")
        refuse("unsupported partial triple layout")
        setup()
        mysql("ALTER TABLE creature ADD COLUMN id INT UNSIGNED NOT NULL DEFAULT 0;")
        refuse("unsupported mixed layout")


    finally:
        run(["docker", "rm", "-f", cid], check=False)

if __name__ == "__main__":
    main()
