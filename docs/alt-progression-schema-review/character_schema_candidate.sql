-- CosmicCuddle — CHARACTER SERVICES / ALT PROGRESSION SCHEMA REVIEW ONLY.
-- NOT an updater migration. Do not execute on live databases or backups.
-- All source definitions retained verbatim, including development warnings.
-- MySQL 8.0.16+ (enforced CHECK), strict mode, InnoDB required.
-- DDL auto-commits: an incomplete run is not rollback-safe. No IF NOT EXISTS,
-- no DROP, no seed data, no fixture characters or receipt backfill.
-- Must validate exact schema/dependencies and migration recovery before promotion.
-- Source pins and blob identifiers in each section below.

-- Source: CosmicCuddle/mod-individual-progression @ caf84fe3f288d8fc878dda4a97337dbddb6790f9
-- tests/db_harness/alt_purchase_schema_candidate.sql (blob db378f0f2481ba34eb42f66343d191ae1229f9ba)
-- DISPOSABLE HARNESS SCHEMA CANDIDATE ONLY. Not an updater migration.
-- Do not execute on live acore_characters, a production backup or any
-- shared DB. No CREATE IF NOT EXISTS: schema collisions must fail.
-- Source: planner v3.9 p81; names/widths are provisional.
-- The Core ordering lease and exact write-log must be supplied separately.

CREATE TABLE ip_alt_reference (
    buyer_guid INT UNSIGNED PRIMARY KEY,
    mode TINYINT UNSIGNED NOT NULL,
    reference_guid INT UNSIGNED NULL,
    revision BIGINT UNSIGNED NOT NULL,
    CHECK (mode IN (0,1,2)),
    CHECK (revision > 0),
    CHECK ((mode = 1 AND reference_guid IS NOT NULL AND reference_guid <> 0 AND reference_guid <> buyer_guid)
        OR (mode IN (0,2) AND reference_guid IS NULL))
) ENGINE=InnoDB;

-- Immutable quote and pre-image for an operation. No expansion access bit
-- is stored here; the existing ip_paid_expansion row remains authoritative.
CREATE TABLE ip_alt_operation (
    operation_id BIGINT UNSIGNED PRIMARY KEY,
    buyer_guid INT UNSIGNED NOT NULL,
    buyer_account INT UNSIGNED NOT NULL,
    session_epoch BIGINT UNSIGNED NOT NULL,
    service TINYINT UNSIGNED NOT NULL,
    start_stage TINYINT UNSIGNED NOT NULL,
    target_stage TINYINT UNSIGNED NOT NULL,
    ceiling_stage TINYINT UNSIGNED NOT NULL,
    reference_guid INT UNSIGNED NOT NULL,
    reference_revision BIGINT UNSIGNED NOT NULL,
    state_revision BIGINT UNSIGNED NOT NULL,
    policy_revision BIGINT UNSIGNED NOT NULL,
    charge_copper INT UNSIGNED NOT NULL,
    before_money INT UNSIGNED NOT NULL,
    before_rewarded_mask INT UNSIGNED NOT NULL,
    before_purchased_mask INT UNSIGNED NOT NULL,
    before_travel_operation BIGINT UNSIGNED NOT NULL,
    before_expansion_raw VARBINARY(128) NULL,
    purchase_epoch INT UNSIGNED NOT NULL,
    UNIQUE KEY operation_owner (buyer_guid, operation_id),
    CHECK (operation_id > 0 AND buyer_guid > 0 AND buyer_account > 0 AND session_epoch > 0),
    CHECK (service BETWEEN 0 AND 4),
    CHECK (start_stage <= 18 AND target_stage <= 18 AND ceiling_stage <= 18),
    CHECK (charge_copper > 0 AND before_money >= charge_copper),
    CHECK (before_rewarded_mask <= 262143 AND before_purchased_mask <= 262143),
    CHECK ((before_purchased_mask & before_rewarded_mask) = before_purchased_mask),
    CHECK (state_revision > 0 AND policy_revision > 0 AND purchase_epoch > 0)
) ENGINE=InnoDB;

-- One unresolved operation per character across all services. No
-- auto-expiry. Slot deletion requires verified resolution + memory recovery.
CREATE TABLE ip_alt_active_operation (
    buyer_guid INT UNSIGNED PRIMARY KEY,
    operation_id BIGINT UNSIGNED NOT NULL UNIQUE,
    CONSTRAINT ip_alt_active_owner FOREIGN KEY (buyer_guid,operation_id)
        REFERENCES ip_alt_operation(buyer_guid,operation_id)
) ENGINE=InnoDB;

-- Exact Core write identity is required. Outcome is written only after
-- proof; this row is a reconciliation record, not an entitlement.
CREATE TABLE ip_alt_resolution (
    operation_id BIGINT UNSIGNED PRIMARY KEY,
    buyer_guid INT UNSIGNED NOT NULL,
    outcome TINYINT UNSIGNED NOT NULL,
    write_sequence BIGINT UNSIGNED NOT NULL,
    write_fence BIGINT UNSIGNED NOT NULL,
    write_token VARBINARY(64) NOT NULL,
    CONSTRAINT ip_alt_resolution_owner FOREIGN KEY (buyer_guid,operation_id)
        REFERENCES ip_alt_operation(buyer_guid,operation_id),
    CHECK (outcome IN (1,2)),
    CHECK (write_fence > 0 AND OCTET_LENGTH(write_token) > 0)
) ENGINE=InnoDB;

CREATE TABLE ip_alt_travel (
    buyer_guid INT UNSIGNED PRIMARY KEY,
    operation_id BIGINT UNSIGNED NOT NULL UNIQUE,
    version INT UNSIGNED NOT NULL,
    CONSTRAINT ip_alt_travel_owner FOREIGN KEY (buyer_guid,operation_id)
        REFERENCES ip_alt_operation(buyer_guid,operation_id),
    CHECK (version = 1)
) ENGINE=InnoDB;

-- Separate provenance evidence. Natural and audited legacy evidence
-- require their own reviewed authoritative writer; no backfill from raw
-- rewarded markers alone. Purchased evidence binds the exact operation.
-- No FK to characters: retain history through lifecycle review; do not
-- silently transfer ownership or make deleted GUIDs eligible.
CREATE TABLE ip_alt_purchased_milestone (
    buyer_guid INT UNSIGNED NOT NULL,
    stage TINYINT UNSIGNED NOT NULL,
    operation_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (buyer_guid,stage),
    CONSTRAINT ip_alt_milestone_owner FOREIGN KEY (buyer_guid,operation_id)
        REFERENCES ip_alt_operation(buyer_guid,operation_id),
    CHECK (stage BETWEEN 1 AND 7)
) ENGINE=InnoDB;

-- Explicit owner-approved legacy baseline. No automatic population.
-- This is NOT current IP progression or a purchase entitlement.
-- ceiling is independently reviewed reference eligibility; earned_final_mask
-- is separate proof of actual final boss completion (1=Vanilla, 2=TBC).
-- Reference approval alone never implies either earned final milestone.
CREATE TABLE ip_alt_legacy_authorization (
    character_guid INT UNSIGNED PRIMARY KEY,
    account_id INT UNSIGNED NOT NULL,
    ceiling TINYINT UNSIGNED NOT NULL,
    earned_final_mask TINYINT UNSIGNED NOT NULL DEFAULT 0,
    audit_reference VARBINARY(128) NOT NULL,
    revision BIGINT UNSIGNED NOT NULL,
    approved_at BIGINT UNSIGNED NOT NULL,
    revoked TINYINT UNSIGNED NOT NULL DEFAULT 0,
    CHECK (character_guid > 0 AND account_id > 0),
    CHECK (ceiling BETWEEN 1 AND 18 AND earned_final_mask BETWEEN 0 AND 3),
    CHECK ((earned_final_mask & 1) = 0 OR ceiling >= 7),
    CHECK ((earned_final_mask & 2) = 0 OR ceiling >= 13),
    CHECK (OCTET_LENGTH(audit_reference) BETWEEN 1 AND 128),
    CHECK (revision > 0 AND approved_at > 0 AND revoked IN (0,1))
) ENGINE=InnoDB;

-- Fresh observed events saved with the normal character transaction.
-- Diagnostic evidence ONLY: do not use these rows as earned authority until
-- event origin, GM intervention and lifecycle verification are reviewed.
-- No import from existing hidden markers or v1 observation settings.
CREATE TABLE ip_alt_event_observation (
    character_guid INT UNSIGNED NOT NULL,
    account_id INT UNSIGNED NOT NULL,
    stage TINYINT UNSIGNED NOT NULL,
    event_kind TINYINT UNSIGNED NOT NULL,
    event_id INT UNSIGNED NOT NULL,
    observed_at BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (character_guid,account_id,stage,event_kind,event_id),
    CHECK (character_guid>0 AND account_id>0 AND stage BETWEEN 1 AND 18),
    CHECK (event_kind IN (0,1) AND event_id>0 AND observed_at>0)
) ENGINE=InnoDB;

-- Source: CosmicCuddle/azerothcore-wotlk @ cdb7d168b009996001b33ee9773c8ebb763dd400
-- tests/character_services/managed_character_admission_candidate.sql (blob 6220fd739994fb43b55c3ec182526e4d021e63dd)
-- DEVELOPMENT CANDIDATE ONLY. Loaded by disposable MySQL workflow.
-- Not an updater migration. Requires strict SQL mode and MySQL 8.0.16+
-- (enforced CHECK constraints). Never apply to production or backups.
-- One active durable owner per character; immutable epoch and retirement.
CREATE TABLE cosmic_character_owner_epoch (
    epoch BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    guid INT UNSIGNED NOT NULL,
    account_id INT UNSIGNED NOT NULL,
    claim_token BINARY(16) NOT NULL UNIQUE,
    UNIQUE KEY owner_identity (guid,account_id,epoch),
    CHECK (guid>0 AND account_id>0)
) ENGINE=InnoDB;
CREATE TABLE cosmic_character_owner_active (
    guid INT UNSIGNED NOT NULL PRIMARY KEY,
    account_id INT UNSIGNED NOT NULL,
    epoch BIGINT UNSIGNED NOT NULL UNIQUE,
    revision BIGINT UNSIGNED NOT NULL,
    CONSTRAINT cosmic_owner_active_identity FOREIGN KEY (guid,account_id,epoch)
        REFERENCES cosmic_character_owner_epoch(guid,account_id,epoch),
    CHECK (revision>0)
) ENGINE=InnoDB;
CREATE TABLE cosmic_character_owner_release (
    epoch BIGINT UNSIGNED NOT NULL PRIMARY KEY,
    guid INT UNSIGNED NOT NULL,
    account_id INT UNSIGNED NOT NULL,
    final_revision BIGINT UNSIGNED NOT NULL,
    CONSTRAINT cosmic_owner_release_identity FOREIGN KEY (guid,account_id,epoch)
        REFERENCES cosmic_character_owner_epoch(guid,account_id,epoch),
    CHECK (final_revision>0)
) ENGINE=InnoDB;

-- Narrow money-only save journal; NOT a full character-save replacement.
CREATE TABLE cosmic_character_money_save (
    save_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
    guid INT UNSIGNED NOT NULL,
    account_id INT UNSIGNED NOT NULL,
    epoch BIGINT UNSIGNED NOT NULL,
    prior_revision BIGINT UNSIGNED NOT NULL,
    settled_revision BIGINT UNSIGNED NOT NULL,
    claim_token BINARY(16) NOT NULL,
    outcome TINYINT UNSIGNED NOT NULL,
    before_money INT UNSIGNED NOT NULL,
    requested_money INT UNSIGNED NOT NULL,
    UNIQUE KEY owner_save_revision (epoch,prior_revision),
    CONSTRAINT cosmic_money_save_identity FOREIGN KEY (guid,account_id,epoch)
        REFERENCES cosmic_character_owner_epoch(guid,account_id,epoch),
    CHECK (save_id>0 AND prior_revision>0 AND settled_revision=prior_revision+1 AND outcome IN (1,2))
) ENGINE=InnoDB;
CREATE TABLE cosmic_character_money_save_check (
    save_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
    ok TINYINT UNSIGNED NOT NULL,
    CONSTRAINT cosmic_money_save_check_identity FOREIGN KEY (save_id)
        REFERENCES cosmic_character_money_save(save_id),
    CHECK (ok=1)
) ENGINE=InnoDB;

-- DEVELOPMENT ONLY: separate full-character transaction marker. A successful
-- marker proves atomic transaction commit, not independent hook/pet writers
-- or exact recovery of all live dirty state. Never install as a migration.
CREATE TABLE cosmic_character_full_save (
    save_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
    guid INT UNSIGNED NOT NULL,
    account_id INT UNSIGNED NOT NULL,
    epoch BIGINT UNSIGNED NOT NULL,
    prior_revision BIGINT UNSIGNED NOT NULL,
    settled_revision BIGINT UNSIGNED NOT NULL,
    claim_token BINARY(16) NOT NULL,
    before_money INT UNSIGNED NOT NULL,
    requested_money INT UNSIGNED NOT NULL,
    boss_observation VARBINARY(220) NULL,
    quest_observation VARBINARY(220) NULL,
    ok TINYINT UNSIGNED NOT NULL,
    UNIQUE KEY owner_full_save_revision (epoch,prior_revision),
    CONSTRAINT cosmic_full_save_identity FOREIGN KEY (guid,account_id,epoch)
        REFERENCES cosmic_character_owner_epoch(guid,account_id,epoch),
    CHECK (save_id>0 AND prior_revision>0 AND settled_revision=prior_revision+1 AND ok IN (0,1))
) ENGINE=InnoDB;

-- Disposable-only journal for free automatic/unlink changes. No gold,
-- progression, travel or entitlement writes are part of this operation.
CREATE TABLE cosmic_character_reference_change (
    operation_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
    guid INT UNSIGNED NOT NULL,
    account_id INT UNSIGNED NOT NULL,
    epoch BIGINT UNSIGNED NOT NULL,
    prior_revision BIGINT UNSIGNED NOT NULL,
    settled_revision BIGINT UNSIGNED NOT NULL,
    claim_token BINARY(16) NOT NULL,
    prior_preference_revision BIGINT UNSIGNED NOT NULL,
    prior_mode TINYINT UNSIGNED NOT NULL,
    prior_reference INT UNSIGNED NOT NULL,
    requested_mode TINYINT UNSIGNED NOT NULL,
    ok TINYINT UNSIGNED NOT NULL,
    UNIQUE KEY owner_reference_revision (epoch,prior_revision),
    CONSTRAINT cosmic_reference_change_identity FOREIGN KEY (guid,account_id,epoch)
        REFERENCES cosmic_character_owner_epoch(guid,account_id,epoch),
    CHECK (operation_id>0 AND prior_revision>0 AND settled_revision=prior_revision+1 AND requested_mode IN (0,2) AND ok IN (0,1))
) ENGINE=InnoDB;

-- Source: CosmicCuddle/mod-individual-progression @ c2be014bc1a07b6fec2f9d7806625f682c920db0
-- tests/db_harness/alt_managed_purchase_schema_candidate.sql (blob 2cbafb44e8569aab2bc8643a136c818255c08fa3)
-- DEVELOPMENT CANDIDATE ONLY. Requires existing ip_alt candidate schema and Core managed ownership candidate.
-- Disposable MySQL, strict mode, InnoDB and enforced CHECK constraints. Not an updater migration.
CREATE TABLE ip_alt_managed_assertion (
    operation_id BIGINT UNSIGNED NOT NULL,
    phase TINYINT UNSIGNED NOT NULL,
    ok TINYINT UNSIGNED NOT NULL,
    PRIMARY KEY (operation_id, phase),
    CHECK (ok = 1)
) ENGINE=InnoDB;

CREATE TABLE ip_alt_managed_reserved_fence (
    operation_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
    buyer_guid INT UNSIGNED NOT NULL,
    account_id INT UNSIGNED NOT NULL,
    lease_epoch BIGINT UNSIGNED NOT NULL,
    reserved_revision BIGINT UNSIGNED NOT NULL,
    claim_token BINARY(16) NOT NULL,
    CONSTRAINT ip_alt_managed_reserved_operation FOREIGN KEY (buyer_guid,operation_id)
        REFERENCES ip_alt_operation(buyer_guid,operation_id),
    CONSTRAINT ip_alt_managed_reserved_epoch FOREIGN KEY (buyer_guid,account_id,lease_epoch)
        REFERENCES cosmic_character_owner_epoch(guid,account_id,epoch),
    CHECK (reserved_revision > 1)
) ENGINE=InnoDB;

-- Positive proof that an unreserved operation was cancelled at its original
-- lease revision. Separate from a reserved purchase's resolution journal.
CREATE TABLE ip_alt_managed_cancel (
    operation_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
    buyer_guid INT UNSIGNED NOT NULL,
    account_id INT UNSIGNED NOT NULL,
    lease_epoch BIGINT UNSIGNED NOT NULL,
    original_revision BIGINT UNSIGNED NOT NULL,
    cancelled_revision BIGINT UNSIGNED NOT NULL,
    claim_token BINARY(16) NOT NULL,
    before_money INT UNSIGNED NOT NULL,
    before_rewarded_mask INT UNSIGNED NOT NULL,
    before_purchased_mask INT UNSIGNED NOT NULL,
    before_travel_operation BIGINT UNSIGNED NOT NULL,
    before_expansion_raw BLOB NULL,
    CONSTRAINT ip_alt_managed_cancel_epoch FOREIGN KEY (buyer_guid,account_id,lease_epoch)
        REFERENCES cosmic_character_owner_epoch(guid,account_id,epoch),
    CHECK (original_revision > 0 AND cancelled_revision = original_revision + 1)
) ENGINE=InnoDB;

CREATE TABLE ip_alt_managed_effect (
    operation_id BIGINT UNSIGNED NOT NULL PRIMARY KEY,
    buyer_guid INT UNSIGNED NOT NULL,
    account_id INT UNSIGNED NOT NULL,
    lease_epoch BIGINT UNSIGNED NOT NULL,
    reserved_revision BIGINT UNSIGNED NOT NULL,
    effect_revision BIGINT UNSIGNED NOT NULL,
    claim_token BINARY(16) NOT NULL,
    CONSTRAINT ip_alt_managed_effect_operation FOREIGN KEY (buyer_guid,operation_id)
        REFERENCES ip_alt_operation(buyer_guid,operation_id),
    CONSTRAINT ip_alt_managed_effect_epoch FOREIGN KEY (buyer_guid,account_id,lease_epoch)
        REFERENCES cosmic_character_owner_epoch(guid,account_id,epoch),
    CHECK (reserved_revision > 0 AND effect_revision = reserved_revision + 1)
) ENGINE=InnoDB;

-- Source: CosmicCuddle/mod-individual-progression @ 2309b794c1dee1d700097803c7a8e356ec6d3eb6
-- tests/db_harness/alt_natural_authority_schema_candidate.sql (blob e4a28d5485c994adf6bb4a02bc5d19a656bbfc69)
-- DISPOSABLE TEST CANDIDATE ONLY. NEVER EXECUTE ON PRODUCTION.
-- Separate certified natural evidence, CSA-COD-001 / MA2.
-- DEV-00 #61 comment 7874656099 authorizes isolated fresh hosted MySQL only.
-- Not a world/characters updater migration. No production fixture registration.
-- No backfill, runtime writer, authority grant or historical commissioning.
-- Requires matching strict InnoDB/CHECK support and reviewed producer proof.
--
-- One immutable original account binding per GUID. Retain through deletion;
-- exact active owner is independently checked by each future reader/writer.
-- No cascade from characters, and no cross-account migration in this release.
CREATE TABLE ip_alt_natural_authority (
    character_guid INT UNSIGNED NOT NULL PRIMARY KEY,
    account_id INT UNSIGNED NOT NULL,
    revision BIGINT UNSIGNED NOT NULL,
    revoked TINYINT UNSIGNED NOT NULL DEFAULT 0,
    UNIQUE KEY natural_owner (character_guid, account_id),
    CHECK (character_guid > 0 AND account_id > 0),
    CHECK (revision > 0 AND revoked IN (0,1))
) ENGINE=InnoDB;

-- Only certified origins, not generic observations. Ordinal is the immutable
-- per-character append sequence, separate from head authority revision.
-- Application must enforce contiguous ordinals, <=18 rows, exact canonical
-- mapping, positive owner/marker/source reward proof and revision CAS.
-- Distinct eligible recipients may share the same canonical encounter key.
CREATE TABLE ip_alt_natural_event (
    character_guid INT UNSIGNED NOT NULL,
    account_id INT UNSIGNED NOT NULL,
    ordinal BIGINT UNSIGNED NOT NULL,
    stage TINYINT UNSIGNED NOT NULL,
    event_kind TINYINT UNSIGNED NOT NULL,
    event_id INT UNSIGNED NOT NULL,
    origin_version INT UNSIGNED NOT NULL,
    origin_key VARBINARY(128) NOT NULL,
    observed_at BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (character_guid, ordinal),
    UNIQUE KEY natural_milestone (character_guid,stage,event_kind,event_id),
    UNIQUE KEY natural_origin (character_guid,origin_version,origin_key),
    CONSTRAINT ip_alt_natural_event_owner FOREIGN KEY (character_guid,account_id)
        REFERENCES ip_alt_natural_authority(character_guid,account_id),
    CHECK (ordinal BETWEEN 1 AND 18),
    CHECK (stage BETWEEN 1 AND 18 AND event_kind IN (0,1) AND event_id > 0),
    CHECK (origin_version > 0 AND OCTET_LENGTH(origin_key) BETWEEN 1 AND 128 AND observed_at > 0)
) ENGINE=InnoDB;
