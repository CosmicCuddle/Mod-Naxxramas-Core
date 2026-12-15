"""PLR QChain synthetic database integration tests; never connects to a server outside CI.

Uses only a freshly created network-isolated Docker MySQL instance on a hosted
runner. Pinned Core DDL, synthetic fixture, no owner data. Do not run on production.
"""
import collections
import hashlib
import os
from pathlib import Path
import re
import subprocess
import sys
import time

TABLES = ("item_template", "creature_loot_template", "creature_template",
          "creature_template_model", "creature_equip_template", "npc_text",
          "gossip_menu", "quest_template", "quest_template_addon",
          "quest_offer_reward", "quest_request_items", "creature_queststarter",
          "creature_questender", "conditions", "gossip_menu_option",
          "trainer_spell", "creature_default_trainer", "spell_ranks",
          "playercreateinfo_spell_custom", "gameobject_queststarter", "gameobject_questender")
CORE = "5780fa07cc1eb434f951a7056fbc1e006d9e92f0"
BLOB = "7614a71ded0e4d215eb4516a9a51d25b5aa3bea3"
FIXTURE = """
INSERT INTO item_template (entry,name,displayid) VALUES
(13464,'fixture 13464',24690),(45197,'fixture 45197',58200),
(4092,'fixture 4092',4433),(3168,'fixture 3168',6629),
(8831,'fixture 8831',0),(4589,'fixture 4589',0),(2495,'fixture 2495',7310);
INSERT INTO creature_template (entry,name,lootid,faction,npcflag,gossip_menu_id,ScriptName,AIName) VALUES
(7726,'Grimtotem Naturalist',7726,35,0,0,'',''),
(5254,'Woodpaw Mystic',5254,35,0,0,'',''),
(780,'Skullsplitter Mystic',780,35,0,0,'',''),
(670,'Skullsplitter Witch Doctor',670,35,0,0,'',''),
(5419,'Glasshide Basilisk',5419,35,0,0,'',''),
(5420,'Glasshide Gazer',5420,35,0,0,'',''),
(5421,'Glasshide Petrifier',5421,35,0,0,'',''),
(2984,'Seer Wiserunner',0,29,2,0,'',''),
(5286,'Longtooth Runner',0,35,0,0,'',''),
(4658,'Maraudine Stormer',0,35,0,0,'',''),
(4659,'Maraudine Marauder',0,35,0,0,'',''),
(3057,'Cairne Bloodhoof',0,29,3,5851,'npc_cairne_bloodhoof',''),
(5769,'Arch Druid Hamuul Runetotem',0,29,3,1629,'',''),
(7875,'Hadoken Swiftstrider',0,29,3,6228,'',''),
(11823,'Vark Battlescar',0,29,2,0,'',''),
(10428,'Motega Firemane',0,29,2,0,'',''),
(3690,'Kar Stormsinger',0,29,83,0,'','');
INSERT INTO creature_template_model (CreatureID,Idx,CreatureDisplayID,DisplayScale,Probability) VALUES (2984,0,3815,1,1);
INSERT INTO creature_loot_template (Entry,Item,Reference,Chance,QuestRequired,LootMode,GroupId,MinCount,MaxCount)
VALUES (7726,8831,0,1,0,1,0,1,1),(5254,8831,0,1,0,1,0,1,1),
(780,8831,0,1,0,1,0,1,1),(670,8831,0,1,0,1,0,1,1),
(5419,4589,0,1,0,1,0,1,1),(5420,4589,0,1,0,1,0,1,1),(5421,4589,0,1,0,1,0,1,1);
INSERT INTO gossip_menu (MenuID,TextID) VALUES (5851,1),(1629,2),(6228,3);
INSERT INTO gossip_menu_option (MenuID,OptionID,OptionIcon,OptionText,OptionType,OptionNpcFlag,ActionMenuID)
VALUES (5851,0,0,'Original Cairne option',1,1,5852);
INSERT INTO trainer_spell (TrainerId,SpellId,MoneyCost,ReqSkillLine,ReqSkillRank,ReqAbility1,ReqAbility2,ReqAbility3,ReqLevel,VerifiedBuild)
VALUES (37,90068,1000000,0,0,90067,0,0,40,0),(37,33388,90000,0,0,0,0,0,20,0);
INSERT INTO creature_default_trainer (CreatureId,TrainerId) VALUES (3690,37),(4732,37),(4752,37),(4773,37),(7953,37);
INSERT INTO spell_ranks (first_spell_id,spell_id,`rank`) VALUES (90067,90067,1),(90067,90068,2);
INSERT INTO playercreateinfo_spell_custom (racemask,classmask,Spell) VALUES (32,0,90067);
"""

def invoke(args, data=None, check=True):
    p = subprocess.run(args, input=data, text=True, encoding="utf-8",
                       stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=120)
    if check and p.returncode:
        raise RuntimeError(f"{args[0]} exit {p.returncode}: {p.stderr[-3000:]}")
    return p

def main():
    if os.environ.get("GITHUB_ACTIONS") != "true" or os.environ.get("RUNNER_ENVIRONMENT") != "github-hosted":
        raise SystemExit("Hosted disposable runner required")
    module = Path(sys.argv[1]).resolve()
    core = Path(sys.argv[2]).resolve()
    assert invoke(["git", "-C", str(core), "rev-parse", "HEAD"]).stdout.strip() == CORE
    docs = module / "docs/install/plainsrunning-quest-chain"
    candidate = (docs / "15_disposable_replay_migration.sql").read_text(encoding="utf-8")
    assert invoke(["git", "hash-object", str(docs / "15_disposable_replay_migration.sql")]).stdout.strip() == BLOB
    updater_path = docs / "19_world_updater_candidate.sql"
    updater_candidate = updater_path.read_text(encoding="utf-8")
    assert invoke(["git", "hash-object", str(updater_path)]).stdout.strip() == "3f56bd367817a14ed88c68241ae3ad2523242991"
    preview = (docs / "09_combined_world_preview.sql").read_text(encoding="utf-8")
    ddl = []
    for t in TABLES:
        raw = (core / "data/sql/base/db_world" / (t + ".sql")).read_text(encoding="utf-8")
        match = re.search(r"^CREATE TABLE .+?;\s*$", raw, re.M | re.S)
        assert match, t
        statement = match.group(0)
        assert "ENGINE=InnoDB" in statement, t
        ddl.append(statement)
    fixture = "\n".join(ddl) + "\n" + FIXTURE
    # Docker returns a new container ID. No host ports, no volume mounts,
    # no external DB host, no user secrets. Only synthetic data enters it.
    image_tag = os.environ.get("PLR_TEST_MYSQL_TAG", "8.4")
    assert image_tag in ("8.4", "8.0.46"), image_tag
    cid = invoke(["docker", "run", "-d", "--network", "none",
                  "-e", "MYSQL_ALLOW_EMPTY_PASSWORD=yes", "mysql:" + image_tag]).stdout.strip()
    assert re.fullmatch(r"[0-9a-f]{64}", cid)
    # The production-style schema name below exists ONLY in this fresh container.
    assert invoke(["docker", "inspect", "--format", "{{.HostConfig.NetworkMode}}", cid]).stdout.strip() == "none"
    def mysql(db=None, sql="", check=True):
        args = ["docker", "exec", "-i", cid, "mysql", "--no-defaults",
                "--batch", "--raw", "--default-character-set=utf8mb4", "-uroot"]
        if db:
            assert db == "acore_world" or re.fullmatch(r"plr_(?:rite_test|synthetic_wrong)_\w+", db), db
            args.append(db)
        return invoke(args, sql, check)
    def make(name):
        assert name == "acore_world" or re.fullmatch(r"plr_(?:rite_test|synthetic_wrong)_\w+", name)
        mysql(sql=f"CREATE DATABASE {name} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;")
        mysql(name, fixture)
        return name
    def snapshot(db):
        return invoke(["docker", "exec", cid, "mysqldump", "--no-defaults",
                       "-uroot", "--skip-comments", "--skip-dump-date", "--skip-lock-tables",
                       "--no-tablespaces", "--order-by-primary", "--skip-extended-insert",
                       "--no-create-info", "--skip-add-locks", "--skip-disable-keys",
                       "--skip-triggers", db, *TABLES]).stdout
    def rows(dump):
        return collections.Counter(x for x in dump.splitlines() if x.startswith("INSERT INTO "))
    def result(db, sql, expected_mode=None, affected=None, refusal=False):
        p = mysql(db, sql, check=False)
        if refusal:
            assert p.returncode != 0, p.stdout[-1000:]
            if expected_mode:
                assert expected_mode in p.stdout.splitlines(), (expected_mode, p.stdout[-1000:], p.stderr)
        else:
            assert p.returncode == 0, p.stderr[-4000:]
            if expected_mode:
                assert f"{expected_mode}\t{affected}\t1" in p.stdout.splitlines(), p.stdout[-2000:]
        return p
    def pass_case(case):
        print("PASS", case, flush=True)
    def installed(name):
        db = make(name)
        result(db, candidate, "INSTALL", 204)
        return db
    def unchanged(db, sql, mode=None, refusal=True):
        before = snapshot(db)
        result(db, sql, mode, 0 if not refusal else None, refusal)
        assert snapshot(db) == before, f"Persistent row drift: {db}"
    try:
        for _ in range(60):
            if mysql(sql="SELECT 1;", check=False).returncode == 0:
                # Initialization can briefly expose a socket before final server.
                time.sleep(2)
                if mysql(sql="SELECT 1;", check=False).returncode == 0:
                    break
            time.sleep(2)
        else:
            raise RuntimeError("Disposable MySQL failed to start")
        print(mysql(sql="SELECT VERSION(), @@sql_mode, @@completion_type;").stdout, flush=True)
        if image_tag == "8.0.46":
            actual_version = mysql(sql="SELECT VERSION();").stdout.splitlines()[-1]
            assert actual_version.split("-")[0] == "8.0.46", actual_version
        db = make("plr_rite_test_baseline")
        before = snapshot(db)
        p = result(db, preview)
        assert re.search(r"all_stages_passed_expected_1\n1\n", p.stdout), p.stdout[-2000:]
        assert snapshot(db) == before
        pass_case("T01 preview rollback")
        result(db, candidate, "INSTALL", 204)
        after = snapshot(db)
        added, removed = rows(after)-rows(before), rows(before)-rows(after)
        assert sum(added.values()) == 204 and sum(removed.values()) == 3, (sum(added.values()), sum(removed.values()))
        assert all(x.startswith(("INSERT INTO `creature_template`", "INSERT INTO `trainer_spell`")) for x in removed), removed
        pass_case("T02 install full snapshot delta")
        unchanged(db, candidate, "REPLAY", False)
        pass_case("T03/T04 replay and retry (no updater ledger in synthetic fixture)")
        db = installed("plr_rite_test_missing")
        mysql(db, "DELETE FROM item_template WHERE entry=91000;")
        unchanged(db, candidate, "REFUSE")
        pass_case("T05 missing owned row")
        db = installed("plr_rite_test_changed")
        mysql(db, "UPDATE quest_offer_reward SET RewardText='synthetic altered text' WHERE ID=91000;")
        unchanged(db, candidate, "REFUSE")
        pass_case("T06 equal count altered value")
        db = make("plr_rite_test_collision")
        mysql(db, "INSERT INTO item_template(entry,name) VALUES (91000,'synthetic collision');")
        unchanged(db, candidate, "REFUSE")
        pass_case("T07 reserved collision")
        db = make("plr_rite_test_price")
        mysql(db, "UPDATE trainer_spell SET MoneyCost=123456 WHERE TrainerId=37 AND SpellId=90068;")
        unchanged(db, candidate, "REFUSE")
        pass_case("T08 changed trainer price")
        db = installed("plr_rite_test_relation")
        mysql(db, "INSERT INTO creature_queststarter(id,quest) VALUES (3690,91099);")
        unchanged(db, candidate, "REFUSE")
        pass_case("T09 unexpected reserved relation")
        # Inject errors only into in-memory copies; no repository source mutation.
        captures = list(re.finditer(r"^SET @plr_world_affected := @plr_world_affected \+ @plr_rows;$", candidate, re.M))
        assert len(captures) == 24
        for idx in (0,23):
            db = make(f"plr_rite_test_error_{idx}")
            at = captures[idx].end()
            bad = candidate[:at] + "\nINSERT INTO plr_verify_guard VALUES (1);\n" + candidate[at:]
            unchanged(db, bad)
            pass_case(f"T10 injected SQL error after DML {idx+1}")
        db = make("plr_rite_test_gate")
        assert candidate.count("SET @plr_finish :=") == 1
        bad = candidate.replace("SET @plr_finish :=", "SET @plr_success := 0;\nSET @plr_finish :=")
        unchanged(db, bad)
        pass_case("T11 failed final gate")
        db = make("plr_synthetic_wrong_prefix")
        unchanged(db, candidate)
        pass_case("T12 wrong schema name")
        db = make("plr_rite_test_engine")
        mysql(db, "ALTER TABLE item_template ENGINE=MyISAM;")
        unchanged(db, candidate)
        pass_case("T13 nontransactional table")
        # Verify the exact review-only updater candidate under its intended schema
        # name, exclusively via docker exec in this isolated container.
        db = make("acore_world")
        before = snapshot(db)
        result(db, updater_candidate, "INSTALL", 204)
        after = snapshot(db)
        added, removed = rows(after)-rows(before), rows(before)-rows(after)
        assert sum(added.values()) == 204 and sum(removed.values()) == 3
        assert all(x.startswith(("INSERT INTO `creature_template`", "INSERT INTO `trainer_spell`")) for x in removed), removed
        pass_case("U01 intended schema install")
        unchanged(db, updater_candidate, "REPLAY", False)
        pass_case("U02 intended schema replay")
        wrong = make("plr_rite_test_updater_wrong_name")
        unchanged(wrong, updater_candidate)
        pass_case("U03 updater candidate wrong schema refusal")
        # Forward migration sequence against the already installed original chain.
        migration_dir = module / "data/sql/db-world"
        for name in ("01_plr_optional_breadcrumb", "02_plr_quest_title", "03_plr_preparations_dialogue"):
            result(db, (migration_dir / ("2026_12_15_" + name + ".sql")).read_text(encoding="utf-8"))
        assert mysql(db, "SELECT COUNT(*) FROM quest_template WHERE ID BETWEEN 91000 AND 91008 OR ID=91100;").stdout.splitlines()[-1] == "10"
        pass_case("P01 forward migrations 01-03")
        polish = (docs / "24_playthrough_polish_candidate.sql").read_text(encoding="utf-8")
        category = (docs / "25_quest_sort_candidate.sql").read_text(encoding="utf-8")
        before = snapshot(db)
        result(db, polish)
        assert mysql(db, "SELECT COUNT(*) FROM quest_request_items WHERE ID BETWEEN 91001 AND 91007;").stdout.splitlines()[-1] == "7"
        assert mysql(db, "SELECT id FROM creature_questender WHERE quest=91008;").stdout.splitlines()[-1] == "91000"
        assert mysql(db, "SELECT ActionMenuID FROM gossip_menu_option WHERE MenuID=1629 AND OptionID=90;").stdout.splitlines()[-1] == "31044"
        assert mysql(db, "SELECT COUNT(*) FROM conditions WHERE SourceTypeOrReferenceId=19 AND SourceEntry IN (91004,91005,91006);").stdout.splitlines()[-1] == "6"
        pass_case("P02 polish migration and targeted postconditions")
        unchanged(db, polish, refusal=False)
        pass_case("P03 polish replay")
        mysql(db, "UPDATE quest_template SET LogDescription='synthetic conflicting edit' WHERE ID=91008;")
        unchanged(db, polish)
        pass_case("P04 polish refuses drift")
        # Restore exactly the test value; only the disposable database is touched.
        mysql(db, "UPDATE quest_template SET LogDescription='Return to Elder Stonehoof at the tribal fire in Bloodhoof Village.' WHERE ID=91008;")
        unchanged(db, polish.replace("SET @polish_finish :=", "SET @polish_success := 0;\\nSET @polish_finish :="))
        pass_case("P05 polish failed final gate")
        old = snapshot(db)
        p = result(db, category)
        assert "1\\t10" in p.stdout.splitlines(), p.stdout
        new = snapshot(db)
        added, removed = rows(new)-rows(old), rows(old)-rows(new)
        assert sum(added.values()) == sum(removed.values()) == 10
        assert all(x.startswith("INSERT INTO `quest_template`") for x in list(added)+list(removed))
        pass_case("P06 category assignment exactly ten quest rows")
        unchanged(db, category, refusal=False)
        pass_case("P07 category replay")
        mysql(db, "INSERT INTO quest_template(ID,LogTitle,QuestSortID) VALUES (99999,'Synthetic category collision',-1000);")
        unchanged(db, category)
        pass_case("P08 category collision refusal")
        mysql(db, "DELETE FROM quest_template WHERE ID=99999;")
        mysql(db, "UPDATE quest_template SET QuestSortID=1 WHERE ID=91000;")
        unchanged(db, category)
        pass_case("P09 category drift refusal")
        unchanged(wrong, polish)
        unchanged(wrong, category)
        pass_case("P10 wrong schema refuses both migrations")
        print("SYNTHETIC DATABASE TESTS COMPLETE; current owner-world and native updater integration not tested", flush=True)
    finally:
        # Remove only the newly created disposable container from this run.
        invoke(["docker", "rm", "-f", cid], check=False)

if __name__ == "__main__":
    main()
