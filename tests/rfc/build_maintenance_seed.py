#!/usr/bin/env python3
"""Render a separately reviewed backup-first realm candidate. Never execute it."""
import hashlib
import sys
from pathlib import Path
from zipfile import ZipFile
from build_playtest_seed import HASHES, extract

SCHEMA = "acore_world"
TOKEN = "RFC_STAGE2_APPROVED_MAINTENANCE"
BACKUP_PATTERN = "^/root/CosmicCuddle-Backups/(Pre-RFC-Stage2-[0-9]{4}-[0-9]{2}-[0-9]{2}_[0-9]{2}-[0-9]{2}-[0-9]{2}|Pre-CharacterServices-2026-12-22_12-37-44)$"

def render(insert, cuffs, binding):
    statements = tuple(x.strip() for x in (insert, cuffs, binding))
    if tuple(hashlib.sha256(x.encode()).hexdigest() for x in statements) != HASHES:
        raise ValueError("Unreviewed SQL body")
    return """-- REVIEW ONLY: no execution approval is contained in this file.
-- Existing realm, stopped game services and all other writers.
-- Verified equivalent pre-RFC four-database/server/source/client backup required.
-- The one owner-approved earlier backup is accepted only after baseline verification.
-- Use a dedicated non-force session with full trigger metadata visibility.
-- Operator confirmations are intentionally NOT set by this file.
-- The backup path is an operator attestation, not a filesystem verification.
SET SESSION sql_mode='STRICT_ALL_TABLES,NO_ENGINE_SUBSTITUTION';
SET SESSION completion_type=0;
DELIMITER //
CREATE PROCEDURE acore_world.rfc_stage2_maintenance_seed()
SQL SECURITY INVOKER
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    IF COALESCE(BINARY DATABASE(), '') <> BINARY 'acore_world'
       OR COALESCE(BINARY @rfc_stage2_maintenance_confirmation, '') <> BINARY 'RFC_STAGE2_APPROVED_MAINTENANCE'
       OR NOT REGEXP_LIKE(COALESCE(@rfc_stage2_verified_backup, ''), '""" + BACKUP_PATTERN + """', 'c') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='maintenance and verified backup confirmation required';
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
    IF (SELECT COUNT(*) FROM item_template
        WHERE entry IN (14145,14147,14149,14150,14151)
        AND Quality=2 AND bonding=1 AND stackable=1) <> 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='preserved legacy item guard refused';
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
    SELECT 'RFC_STAGE2_MAINTENANCE_SEED_COMMITTED' AS outcome, 25 AS items, 1 AS cuffs, 3 AS bindings;
END//
DELIMITER ;
CALL acore_world.rfc_stage2_maintenance_seed();
DROP PROCEDURE acore_world.rfc_stage2_maintenance_seed;
"""

if __name__ == "__main__":
    with ZipFile(Path(sys.argv[1])) as z:
        text = render(*(extract(z.read("sql/" + name + ".fixture.sql")) for name in
                        ("boss-items", "cuffs-forward", "boss-area-bindings")))
    output = Path(sys.argv[2])
    with output.open("x", encoding="utf-8", newline="\n") as f:
        f.write(text)
    print(hashlib.sha256(output.read_bytes()).hexdigest())
