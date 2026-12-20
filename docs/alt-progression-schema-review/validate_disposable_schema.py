#!/usr/bin/env python3
"""Validate reviewed DDL only on a fresh GitHub-hosted disposable runner."""
import os
import pathlib
import re
import subprocess
import sys

if os.environ.get("RUNNER_ENVIRONMENT") != "github-hosted" or os.environ.get("GITHUB_REPOSITORY") != "CosmicCuddle/azerothcore-wotlk" or os.environ.get("GITHUB_REF") != "refs/heads/test/alt-progression-disposable-mysql-20261216":
    raise SystemExit("Refuse: not the approved isolated workflow")
if len(sys.argv) != 2:
    raise SystemExit("Expected pinned Core checkout path")
core = pathlib.Path(sys.argv[1]).resolve()
workspace = pathlib.Path(os.environ["GITHUB_WORKSPACE"]).resolve()
assert core == workspace / "core"
assert subprocess.check_output(["git","-C",str(core),"rev-parse","HEAD"],text=True).strip() == "ddead98be68e5f489a8768f791693afc4c8e12b7"
directory = pathlib.Path(__file__).resolve().parent
assert directory.is_relative_to(workspace / "naxx")
ddl = (directory / "character_schema_candidate.sql").read_text()
preflight = (directory / "schema_preflight.sql").read_text()
def statements(text):
    return [s.strip() for s in re.sub(r"^\s*--[^\n]*$", "", text, flags=re.M).split(";") if s.strip()]
names = re.findall(r"^CREATE TABLE (\w+) \(", ddl, re.M)
assert len(names) == len(set(names)) == 27
create = statements(ddl)
queries = statements(preflight)
assert len(create) == 27 and len(queries) == 8
assert all(s.startswith("CREATE TABLE ") and "IF NOT EXISTS" not in s for s in create)
subprocess.run(["sudo","systemctl","start","mysql"],check=True)
root = ["sudo","mysql","--no-defaults","--protocol=socket","--socket=/var/run/mysqld/mysqld.sock","-uroot"]
if subprocess.run(root+["-N","-e","SELECT 1"],capture_output=True).returncode:
    root = ["env","MYSQL_PWD=root","mysql","--no-defaults","--protocol=socket","--socket=/var/run/mysqld/mysqld.sock","-uroot"]
def sql(query, schema=None, *, error=None):
    cmd=root+["--batch","--skip-column-names","--default-character-set=utf8mb4"]
    if schema:
        assert schema in ("ip_schema_review_clean","ip_schema_review_partial")
        cmd.append(schema)
    result=subprocess.run(cmd,input=query,text=True,capture_output=True,timeout=90)
    if error:
        assert result.returncode and re.search(r"ERROR "+str(error)+r"\b",result.stderr),result.stderr
        return ""
    if result.returncode:
        raise RuntimeError(result.stderr)
    return result.stdout.strip()
assert sql("SELECT SUBSTRING_INDEX(VERSION(),'.',2)")=="8.0"
assert sql("SELECT @@bind_address")=="127.0.0.1"
assert sql("SELECT @@SESSION.foreign_key_checks")=="1"
assert any(m in sql("SELECT @@SESSION.sql_mode").split(",") for m in ("STRICT_TRANS_TABLES","STRICT_ALL_TABLES"))
schema_files=sorted((core/"data/sql/base/db_characters").glob("*.sql"))
assert len(schema_files)>100
migrations=("2026_06_24_00.sql","2026_07_18_00.sql","2026_07_21_00.sql","2026_07_22_00.sql","2026_08_15_00.sql","2026_10_31_00.sql","2026_11_03_00.sql")
for schema in ("ip_schema_review_clean","ip_schema_review_partial"):
    assert sql("SELECT COUNT(*) FROM information_schema.SCHEMATA WHERE SCHEMA_NAME='"+schema+"'")=="0"
    sql("CREATE DATABASE "+schema+" CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci")
    assert sql("SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA=DATABASE()",schema)=="0"
    for path in schema_files:
        sql(path.read_text(),schema)
    assert sql("SELECT MAX(name) FROM updates",schema)=="2026_06_01_00.sql"
    for name in migrations:
        sql((core/"data/sql/updates/db_characters"/name).read_text(),schema)
    for i, query in enumerate(queries):
        result=sql(query,schema)
        if i in (1,2,3,4,6,7):
            assert not result,(i,result)
        elif i==0:
            assert result.split("\t")[0]==schema,result
        else:
            assert set(result.splitlines())=={"character_settings\tsource\tutf8mb4\tutf8mb4_unicode_ci","character_settings\tdata\tutf8mb4\tutf8mb4_unicode_ci"},result
    print("PASS clean preflight",schema,flush=True)

clean="ip_schema_review_clean"
partial="ip_schema_review_partial"
# An interrupted first DDL statement survives; never auto-repair.
sql(create[0]+";",partial)
assert sql(queries[1],partial).split("\t")[0]==names[0]
sql(ddl,partial,error=1050)
assert sql(queries[1],partial).split("\t")[0]==names[0]
assert sql("SELECT COUNT(*) FROM "+names[0],partial)=="0"
print("PASS partial migration collision and refusal",flush=True)

# Apply the exact consolidated package once. No fixtures or seed rows.
sql(ddl,clean)
listed=sql(queries[1],clean).splitlines()
assert len(listed)==27 and {r.split("\t")[0] for r in listed}==set(names)
assert all(r.split("\t")[1:]==["BASE TABLE","InnoDB"] for r in listed)
assert all(sql("SELECT COUNT(*) FROM "+n,clean)=="0" for n in names)
# Prove actual CHECK, FK and unique-key enforcement with rejected statements.
sql("INSERT INTO ip_alt_reference VALUES (22001,0,NULL,0)",clean,error=3819)
sql("INSERT INTO ip_alt_active_operation VALUES (22001,22001)",clean,error=1452)
sql("INSERT INTO ip_alt_reference VALUES (22001,0,NULL,1)",clean)
sql("INSERT INTO ip_alt_reference VALUES (22001,0,NULL,2)",clean,error=1062)
assert sql("SELECT revision FROM ip_alt_reference WHERE buyer_guid=22001",clean)=="1"
sql("DELETE FROM ip_alt_reference WHERE buyer_guid=22001",clean)
assert all(sql("SELECT COUNT(*) FROM "+n,clean)=="0" for n in names)
assert all(sql("SELECT COUNT(*) FROM "+n,clean)=="0" for n in ("characters","character_settings","character_queststatus","character_queststatus_rewarded"))
sql(ddl,clean,error=1050)
assert len(sql(queries[1],clean).splitlines())==27
# Focused six-table fixture already passed 50553184677. Only verify
# cross-package coexistence and partial-DDL detection here.
sql("INSERT INTO ip_alt_natural_authority(character_guid,account_id,generation,revision,revoked) VALUES (22002,1,1,1,0)",clean,error=1452)
# Scope exists but is suspended: this is metadata only, never a grant.
sql("INSERT INTO ip_alt_trust_scope(scope_kind,scope_id,account_id,state,revision,natural_revision,allocation_domain,audit_id,reason,changed_at) VALUES (0,1,0,0,1,0,90,'fixture','synthetic',100)",clean)
sql("INSERT INTO ip_alt_trust_scope(scope_kind,scope_id,account_id,state,revision,natural_revision,allocation_domain,audit_id,reason,changed_at) VALUES (2,22002,1,1,1,0,NULL,'fixture','synthetic',100)",clean)
sql("INSERT INTO ip_alt_trust_generation(generation,character_guid,account_id,policy_version,baseline_version,baseline,commission_audit,commissioned_at,state,revision) VALUES (1,22002,1,1,1,0xA1,'fixture',100,1,1)",clean)
assert sql("SELECT COUNT(*) FROM ip_alt_natural_authority",clean)=="0"
assert sql("SELECT COUNT(*) FROM ip_alt_natural_event",clean)=="0"
sql("DELETE FROM ip_alt_trust_generation WHERE generation=1; DELETE FROM ip_alt_trust_scope WHERE scope_id IN (1,22002)",clean)
assert all(sql("SELECT COUNT(*) FROM "+n,clean)=="0" for n in names)
# A partial trust-scope table must be detected before any DDL is attempted.
sql(create[names.index("ip_alt_trust_scope")]+";",partial)
assert {r.split("\t")[0] for r in sql(queries[1],partial).splitlines()}=={names[0],"ip_alt_trust_scope"}
# Both retained-intent tables must coexist with the full package.
# No FK to a potentially missing effect: the write-ahead record must
# survive even when no occurrence/attempt was allocated or committed.
for table, columns, values in (
    ("ip_alt_allocation_intent",
     "allocation_domain,request_key,canonical_start,character_guid,account_id,preparation_epoch,intent_payload,state",
     "91,'schema-review-allocation','schema-review-start',22002,1,7,'synthetic-only',0"),
    ("ip_alt_settlement_intent",
     "allocation_domain,attempt_id,occurrence_sequence,character_guid,account_id,preparation_epoch,request_key,canonical_start,intent_payload,state",
     "91,9991,9992,22002,1,7,'schema-review-settlement','schema-review-start','synthetic-only',0"),
):
    assert not sql("SELECT * FROM "+table,clean)
    sql("INSERT INTO "+table+"("+columns+") VALUES ("+values+")",clean)
    sql("INSERT INTO "+table+"("+columns+") VALUES ("+values+")",clean,error=1062)
    sql("UPDATE "+table+" SET state=2",clean,error=3819)
    sql("UPDATE "+table+" SET recovery_at=100,recovery_audit='audit'",clean,error=3819)
    sql("UPDATE "+table+" SET state=255",clean,error=3819)
    if table=="ip_alt_allocation_intent":
        sql("UPDATE "+table+" SET state=1",clean,error=3819)
        sql("UPDATE "+table+" SET state=2,recovery_at=100,recovery_audit='audit'",clean,error=3819)
        sql("UPDATE "+table+" SET state=2,recovery_at=100,recovery_audit='',occurrence_sequence=9992,attempt_id=9991",clean,error=3819)
        sql("UPDATE "+table+" SET state=2,recovery_at=100,recovery_audit='audit',occurrence_sequence=9992,attempt_id=9991",clean)
    else:
        sql("UPDATE "+table+" SET state=2,recovery_at=100,recovery_audit=''",clean,error=3819)
        sql("UPDATE "+table+" SET state=2,recovery_at=100,recovery_audit='audit'",clean)
    assert sql("SELECT state,recovery_at,HEX(recovery_audit) FROM "+table,clean)=="2\t100\t6175646974"
    # Fixture-only cleanup by hosted root; not a runtime recovery API.
    sql("DELETE FROM "+table,clean)
    sql(create[names.index(table)]+";",partial)
assert {r.split("\t")[0] for r in sql(queries[1],partial).splitlines()}=={names[0],"ip_alt_trust_scope","ip_alt_allocation_intent","ip_alt_settlement_intent"}
assert all(sql("SELECT COUNT(*) FROM "+n,clean)=="0" for n in names)
print("PASS exact 27-table schema, retained intent constraints, partial collision refusal, empty authority, CHECK/FK/unique enforcement; no character data or seeds",flush=True)

# Synthetic-only commissioning acceptance. No actual character names or
# records are copied, no disposition of the owner's legacy cohort.
commission=(directory/"commission_unpaid_receipt_candidate.sql").read_text()
sql("""
INSERT INTO characters(guid,account,name,race,class,gender,level,money,taximask,innTriggerId,online)
VALUES (23001,1,'ReviewA',1,1,0,60,1234567,'',0,0),
       (23002,1,'ReviewB',1,1,0,27,1234567,'',0,0),
       (23003,1,'ReviewC',1,1,0,60,1234567,'',0,0),
       (23004,1,'ReviewD',1,1,0,60,1234567,'',0,1);
INSERT INTO character_queststatus_rewarded(guid,quest,active)
VALUES (23001,66001,1),(23002,66008,1),(23003,66001,1);
INSERT INTO character_settings(guid,source,data)
VALUES (23003,'IP_PAID_EXPANSION','preserve exact historical bytes '),
       (23001,'schema_review_unrelated','unrelated payload');
""",clean)
def snapshot():
    return tuple(sql("SELECT * FROM "+n+" ORDER BY "+key,clean)
                 for n,key in (("characters","guid"),("character_queststatus","guid,quest"),
                               ("character_queststatus_rewarded","guid,quest")))
before=snapshot()
other=sql("SELECT guid,HEX(source),HEX(data) FROM character_settings ORDER BY guid,source",clean)
def commission_one(guid=23001,account=1,level=60,money=1234567,mask=1,review=True):
    # all inputs are fixed synthetic integers; never interpolate owner data.
    params=(f"SET @commission_guid={guid},@commission_account={account},"
            f"@commission_race=1,@commission_class=1,@commission_level={level},"
            f"@commission_money={money},@commission_marker_mask={mask},"
            "@commission_review="+("'SYNTHETIC-REVIEW-ONLY'" if review else "NULL")+";")
    return sql(params+"START TRANSACTION;"+commission+"SELECT ROW_COUNT(); COMMIT;",clean)
assert commission_one(review=False)=="0"
assert commission_one(account=2)=="0"
assert commission_one(money=1234568)=="0"
assert commission_one(mask=0)=="0"
assert commission_one(guid=23002,level=27,mask=128)=="0"
assert commission_one(guid=23003)=="0"
assert commission_one(guid=23004,mask=0)=="0"
assert sql("SELECT guid,HEX(source),HEX(data) FROM character_settings ORDER BY guid,source",clean)==other
assert commission_one()=="1"
assert commission_one()=="0"
assert sql("SELECT HEX(data) FROM character_settings WHERE guid=23001 AND BINARY source=BINARY 'ip_paid_expansion'",clean)=="30203020302031203020302030203020"
assert sql("SELECT guid,HEX(source),HEX(data) FROM character_settings WHERE NOT (guid=23001 AND BINARY source=BINARY 'ip_paid_expansion') ORDER BY guid,source",clean)==other
assert snapshot()==before
assert all(sql("SELECT COUNT(*) FROM "+n,clean)=="0" for n in names)
print("PASS synthetic individual unpaid receipt: exact bytes, stale/online/anomalous/existing refusal, replay refusal, no money/stage/other data change",flush=True)
# No cleanup against other schemas. Hosted runner is discarded.
