#!/usr/bin/env python3
"""Render the reviewed SQL as an explicitly clone-only seed. Never execute it."""
import hashlib
import sys
from pathlib import Path
from zipfile import ZipFile

SCHEMA = "rfc_stage2_playtest_world"
TOKEN = "RFC_STAGE2_ISOLATED_CLONE_ONLY"
HASHES = (
    "88072dc111d86811813cefabe7a66e6d50ef884ce401a5b28c45e6d0886c6b45",
    "ade0b680ff4985bfcd432c4a5c7492fcf5a467beebbe643415ed66b9f25af47f",
    "c9e1159426e64d539c943536ac718560e07daf28fd7326edce5a84a0353fcab7",
)
def render(insert, cuffs, binding):
    statements = tuple(x.strip() for x in (insert, cuffs, binding))
    if tuple(hashlib.sha256(x.encode()).hexdigest() for x in statements) != HASHES:
        raise ValueError("Unreviewed SQL body")
    # Qualified routine name selects only the proposed disposable schema.
    # The caller must supply the confirmation in the same fresh session.
    # A non-force client is required; the routine is intentionally not replaced.
    return """-- REVIEW ONLY: not approved for execution.
-- Dedicated stopped clone only; never use an installed realm database.
-- Use a fresh, non-force client with grants limited to the clone.
-- Explicit session confirmation is required; not supplied by this file.
SET SESSION sql_mode='STRICT_ALL_TABLES,NO_ENGINE_SUBSTITUTION';
DELIMITER //
CREATE PROCEDURE rfc_stage2_playtest_world.rfc_stage2_seed()
SQL SECURITY INVOKER
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    IF BINARY DATABASE() <> BINARY 'rfc_stage2_playtest_world'
       OR COALESCE(BINARY @rfc_stage2_clone_confirmation, '') <> BINARY 'RFC_STAGE2_ISOLATED_CLONE_ONLY' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='clone confirmation required';
    END IF;
    IF (SELECT COUNT(*) FROM information_schema.TABLES
        WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME IN
        ('item_template','spell_script_names','spell_dbc','spellcategory_dbc')
        AND ENGINE='InnoDB') <> 4
       OR EXISTS (SELECT 1 FROM information_schema.TRIGGERS
        WHERE TRIGGER_SCHEMA=DATABASE() AND EVENT_OBJECT_TABLE IN
        ('item_template','spell_script_names')) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='schema or trigger guard refused';
    END IF;
    START TRANSACTION;
    IF EXISTS (SELECT 1 FROM spellcategory_dbc WHERE ID=65000)
       OR EXISTS (SELECT 1 FROM spell_dbc WHERE Category=65000 OR ID IN
        (90100,90101,90102,90103,90104,90105,90106,90109,90110,90111,90112,90113)) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='spell override collision';
    END IF;
""" + statements[0] + """
    IF ROW_COUNT() <> 25 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='item guard refused';
    END IF;
""" + statements[1] + """
    IF ROW_COUNT() <> 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Cuffs guard refused';
    END IF;
""" + statements[2] + """
    IF ROW_COUNT() <> 3 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='binding guard refused';
    END IF;
    COMMIT;
    SELECT 'RFC_STAGE2_CLONE_SEED_COMMITTED' AS outcome, 25 AS items, 1 AS cuffs, 3 AS bindings;
END//
DELIMITER ;
CALL rfc_stage2_playtest_world.rfc_stage2_seed();
DROP PROCEDURE rfc_stage2_playtest_world.rfc_stage2_seed;
"""

def extract(raw):
    text = raw.decode("utf-8")
    return text.split("START TRANSACTION;", 1)[1].split("SELECT ROW_COUNT()", 1)[0].strip()

def from_zip(path):
    with ZipFile(path) as z:
        return render(*(extract(z.read("sql/" + name + ".fixture.sql")) for name in
                        ("boss-items", "cuffs-forward", "boss-area-bindings")))

if __name__ == "__main__":
    output = Path(sys.argv[2])
    with output.open("x", encoding="utf-8", newline="\n") as f:
        f.write(from_zip(Path(sys.argv[1])))
    print(hashlib.sha256(output.read_bytes()).hexdigest())
