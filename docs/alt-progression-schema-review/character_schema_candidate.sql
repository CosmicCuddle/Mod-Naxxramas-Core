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

-- Source: CosmicCuddle/mod-individual-progression @ c6b067b104d1e212366eb7303486b599b4540078
-- tests/db_harness/alt_forward_trust_schema_candidate.sql (blob 52bd3b7935282a10f88bd2a05ee7f88bc2f9ae4f)
-- CosmicCuddle: REVIEW CANDIDATE ONLY; fresh disposable synthetic MySQL 8.
-- DEV-00 #61 7876441987. Alternative to prior two-table candidate, NOT additive to it.
-- No live DDL, migration, backfill, seed rows, runtime writer or authority grant.
-- All mutations require reviewed typed CAS, protected transaction and exact readback.
CREATE TABLE ip_alt_trust_scope (
    scope_kind TINYINT UNSIGNED NOT NULL,
    scope_id INT UNSIGNED NOT NULL,
    account_id INT UNSIGNED NOT NULL,
    state TINYINT UNSIGNED NOT NULL,
    revision BIGINT UNSIGNED NOT NULL,
    natural_revision BIGINT UNSIGNED NOT NULL DEFAULT 0,
    allocation_domain BIGINT UNSIGNED NULL,
    audit_id VARBINARY(128) NOT NULL,
    reason VARBINARY(256) NOT NULL,
    changed_at BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (scope_kind,scope_id),
    UNIQUE KEY scope_owner (scope_kind,scope_id,account_id),
    CHECK ((scope_kind=0 AND scope_id=1 AND account_id=0 AND allocation_domain IS NOT NULL AND allocation_domain>0)
        OR (scope_kind=1 AND scope_id>0 AND account_id=scope_id AND allocation_domain IS NULL)
        OR (scope_kind=2 AND scope_id>0 AND account_id>0 AND allocation_domain IS NULL)),
    CHECK (scope_kind=2 OR natural_revision=0),
    CHECK (state IN (0,1) AND revision>0 AND changed_at>0),
    CHECK (OCTET_LENGTH(audit_id) BETWEEN 1 AND 128 AND OCTET_LENGTH(reason) BETWEEN 1 AND 256)
) ENGINE=InnoDB;

CREATE TABLE ip_alt_trust_generation (
    generation BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    character_guid INT UNSIGNED NOT NULL,
    account_id INT UNSIGNED NOT NULL,
    scope_kind TINYINT UNSIGNED NOT NULL DEFAULT 2,
    policy_version INT UNSIGNED NOT NULL,
    baseline_version INT UNSIGNED NOT NULL,
    baseline VARBINARY(2048) NOT NULL,
    commission_audit VARBINARY(128) NOT NULL,
    commissioned_at BIGINT UNSIGNED NOT NULL,
    state TINYINT UNSIGNED NOT NULL,
    revision BIGINT UNSIGNED NOT NULL,
    suspended_at BIGINT UNSIGNED NULL,
    suspend_audit VARBINARY(128) NULL,
    closed_at BIGINT UNSIGNED NULL,
    close_audit VARBINARY(128) NULL,
    live_guid INT UNSIGNED GENERATED ALWAYS AS (CASE WHEN state IN (0,1) THEN character_guid ELSE NULL END) STORED,
    UNIQUE KEY one_live_generation (live_guid),
    UNIQUE KEY generation_owner (character_guid,account_id,generation),
    UNIQUE KEY generation_policy (character_guid,account_id,generation,policy_version),
    CONSTRAINT trust_generation_scope FOREIGN KEY (scope_kind,character_guid,account_id)
        REFERENCES ip_alt_trust_scope(scope_kind,scope_id,account_id),
    CHECK (scope_kind=2 AND character_guid>0 AND account_id>0 AND policy_version>0 AND baseline_version>0),
    CHECK (OCTET_LENGTH(baseline) BETWEEN 1 AND 2048 AND OCTET_LENGTH(commission_audit) BETWEEN 1 AND 128),
    CHECK (commissioned_at>0 AND state IN (0,1,2) AND revision>0),
    CHECK ((suspended_at IS NULL AND suspend_audit IS NULL) OR
        (suspended_at IS NOT NULL AND suspended_at>=commissioned_at AND suspend_audit IS NOT NULL AND OCTET_LENGTH(suspend_audit)>0)),
    CHECK ((closed_at IS NULL AND close_audit IS NULL) OR
        (closed_at IS NOT NULL AND closed_at>=commissioned_at AND close_audit IS NOT NULL AND OCTET_LENGTH(close_audit)>0)),
    CHECK ((state=1 AND suspended_at IS NULL AND closed_at IS NULL)
        OR (state=0 AND suspended_at IS NOT NULL AND closed_at IS NULL)
        OR (state=2 AND closed_at IS NOT NULL AND (suspended_at IS NULL OR closed_at>=suspended_at)))
) ENGINE=InnoDB;

-- One occurrence per canonical fresh start, shared by eligible recipients.
-- The domain is explicitly audited outside the restored DB; sequence alone is NOT restore-safe.
-- request_key is stable trusted allocation/readback identity, not a client nonce.
CREATE TABLE ip_alt_trusted_occurrence (
    sequence_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    allocation_domain BIGINT UNSIGNED NOT NULL,
    request_key VARBINARY(128) NOT NULL,
    policy_version INT UNSIGNED NOT NULL,
    stage TINYINT UNSIGNED NOT NULL,
    event_kind TINYINT UNSIGNED NOT NULL,
    event_id INT UNSIGNED NOT NULL,
    canonical_route INT UNSIGNED NOT NULL,
    canonical_start VARBINARY(1024) NOT NULL,
    realm_revision BIGINT UNSIGNED NOT NULL,
    started_at BIGINT UNSIGNED NOT NULL,
    state TINYINT UNSIGNED NOT NULL,
    revision BIGINT UNSIGNED NOT NULL,
    terminal_at BIGINT UNSIGNED NULL,
    completion_proof VARBINARY(2048) NULL,
    invalidate_audit VARBINARY(128) NULL,
    UNIQUE KEY occurrence_request (allocation_domain,request_key),
    UNIQUE KEY occurrence_start (allocation_domain,policy_version,stage,event_kind,event_id,canonical_route,canonical_start),
    UNIQUE KEY occurrence_identity (allocation_domain,sequence_id,policy_version,stage,event_kind,event_id),
    CHECK (allocation_domain>0 AND OCTET_LENGTH(request_key) BETWEEN 1 AND 128 AND policy_version>0),
    CHECK (stage BETWEEN 1 AND 18 AND event_kind IN (0,1) AND event_id>0 AND canonical_route>0),
    CHECK (OCTET_LENGTH(canonical_start) BETWEEN 1 AND 1024 AND realm_revision>0 AND started_at>0 AND revision>0),
    CHECK ((state=0 AND terminal_at IS NULL AND completion_proof IS NULL AND invalidate_audit IS NULL)
        OR (state=1 AND terminal_at IS NOT NULL AND terminal_at>=started_at AND completion_proof IS NOT NULL AND OCTET_LENGTH(completion_proof)>0 AND invalidate_audit IS NULL)
        OR (state=2 AND terminal_at IS NOT NULL AND terminal_at>=started_at AND completion_proof IS NULL AND invalidate_audit IS NOT NULL AND OCTET_LENGTH(invalidate_audit)>0))
) ENGINE=InnoDB;

-- Recipient attempt states: 0 started, 1 credited pending atomic save, 2 settled, 3 invalidated.
-- Original owner and occurrence/event mapping enforced by FKs; state transitions and
-- actual source proof are checked by the future protected writer, not inferred from DDL.
CREATE TABLE ip_alt_trusted_attempt (
    attempt_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
    character_guid INT UNSIGNED NOT NULL,
    account_id INT UNSIGNED NOT NULL,
    generation BIGINT UNSIGNED NOT NULL,
    policy_version INT UNSIGNED NOT NULL,
    allocation_domain BIGINT UNSIGNED NOT NULL,
    occurrence_sequence BIGINT UNSIGNED NOT NULL,
    stage TINYINT UNSIGNED NOT NULL,
    event_kind TINYINT UNSIGNED NOT NULL,
    event_id INT UNSIGNED NOT NULL,
    preparation_epoch BIGINT UNSIGNED NOT NULL,
    generation_revision BIGINT UNSIGNED NOT NULL,
    realm_revision BIGINT UNSIGNED NOT NULL,
    account_revision BIGINT UNSIGNED NOT NULL,
    character_revision BIGINT UNSIGNED NOT NULL,
    fresh_start VARBINARY(2048) NOT NULL,
    started_at BIGINT UNSIGNED NOT NULL,
    state TINYINT UNSIGNED NOT NULL,
    revision BIGINT UNSIGNED NOT NULL,
    credit_proof VARBINARY(2048) NULL,
    credited_at BIGINT UNSIGNED NULL,
    terminal_at BIGINT UNSIGNED NULL,
    invalidate_audit VARBINARY(128) NULL,
    UNIQUE KEY occurrence_recipient (allocation_domain,occurrence_sequence,character_guid),
    UNIQUE KEY attempt_binding (attempt_id,character_guid,account_id,generation,allocation_domain,occurrence_sequence,stage,event_kind,event_id),
    CONSTRAINT trust_attempt_generation FOREIGN KEY (character_guid,account_id,generation,policy_version)
        REFERENCES ip_alt_trust_generation(character_guid,account_id,generation,policy_version),
    CONSTRAINT trust_attempt_occurrence FOREIGN KEY (allocation_domain,occurrence_sequence,policy_version,stage,event_kind,event_id)
        REFERENCES ip_alt_trusted_occurrence(allocation_domain,sequence_id,policy_version,stage,event_kind,event_id),
    CHECK (preparation_epoch>0 AND generation_revision>0 AND realm_revision>0 AND account_revision>0 AND character_revision>0),
    CHECK (OCTET_LENGTH(fresh_start) BETWEEN 1 AND 2048 AND started_at>0 AND revision>0),
    CHECK ((credit_proof IS NULL AND credited_at IS NULL) OR
        (credit_proof IS NOT NULL AND OCTET_LENGTH(credit_proof)>0 AND credited_at IS NOT NULL AND credited_at>=started_at)),
    CHECK ((state=0 AND credit_proof IS NULL AND terminal_at IS NULL AND invalidate_audit IS NULL)
        OR (state=1 AND credit_proof IS NOT NULL AND terminal_at IS NULL AND invalidate_audit IS NULL)
        OR (state=2 AND credit_proof IS NOT NULL AND terminal_at IS NOT NULL AND terminal_at>=credited_at AND invalidate_audit IS NULL)
        OR (state=3 AND terminal_at IS NOT NULL AND terminal_at>=started_at AND (credited_at IS NULL OR terminal_at>=credited_at)
            AND invalidate_audit IS NOT NULL AND OCTET_LENGTH(invalidate_audit)>0))
) ENGINE=InnoDB;

CREATE TABLE ip_alt_natural_authority (
    character_guid INT UNSIGNED NOT NULL,
    account_id INT UNSIGNED NOT NULL,
    generation BIGINT UNSIGNED NOT NULL,
    revision BIGINT UNSIGNED NOT NULL,
    revoked TINYINT UNSIGNED NOT NULL,
    revoked_at BIGINT UNSIGNED NULL,
    revoke_audit VARBINARY(128) NULL,
    PRIMARY KEY (character_guid,generation),
    UNIQUE KEY natural_owner (character_guid,account_id,generation),
    CONSTRAINT natural_generation_owner FOREIGN KEY (character_guid,account_id,generation)
        REFERENCES ip_alt_trust_generation(character_guid,account_id,generation),
    CHECK (revision>0),
    CHECK ((revoked=0 AND revoked_at IS NULL AND revoke_audit IS NULL)
        OR (revoked=1 AND revoked_at IS NOT NULL AND revoked_at>0 AND revoke_audit IS NOT NULL AND OCTET_LENGTH(revoke_audit)>0))
) ENGINE=InnoDB;

CREATE TABLE ip_alt_natural_event (
    character_guid INT UNSIGNED NOT NULL,
    account_id INT UNSIGNED NOT NULL,
    generation BIGINT UNSIGNED NOT NULL,
    ordinal BIGINT UNSIGNED NOT NULL,
    stage TINYINT UNSIGNED NOT NULL,
    event_kind TINYINT UNSIGNED NOT NULL,
    event_id INT UNSIGNED NOT NULL,
    origin_version INT UNSIGNED NOT NULL,
    origin_key VARBINARY(128) NOT NULL,
    observed_at BIGINT UNSIGNED NOT NULL,
    attempt_id BIGINT UNSIGNED NOT NULL,
    allocation_domain BIGINT UNSIGNED NOT NULL,
    occurrence_sequence BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (character_guid,generation,ordinal),
    UNIQUE KEY natural_milestone (character_guid,generation,stage,event_kind,event_id),
    UNIQUE KEY natural_origin (character_guid,origin_version,origin_key),
    UNIQUE KEY natural_recipient_attempt (attempt_id),
    CONSTRAINT natural_event_owner FOREIGN KEY (character_guid,account_id,generation)
        REFERENCES ip_alt_natural_authority(character_guid,account_id,generation),
    CONSTRAINT natural_event_attempt FOREIGN KEY (attempt_id,character_guid,account_id,generation,allocation_domain,occurrence_sequence,stage,event_kind,event_id)
        REFERENCES ip_alt_trusted_attempt(attempt_id,character_guid,account_id,generation,allocation_domain,occurrence_sequence,stage,event_kind,event_id),
    CHECK (ordinal BETWEEN 1 AND 18 AND stage BETWEEN 1 AND 18 AND event_kind IN (0,1) AND event_id>0),
    CHECK (origin_version=1 AND observed_at>0 AND OCTET_LENGTH(origin_key)=26),
    CHECK (CAST(HEX(origin_key) AS BINARY)=CAST(CONCAT('49504E31',LPAD(HEX(allocation_domain),16,'0'),
        LPAD(HEX(occurrence_sequence),16,'0'),LPAD(HEX(event_kind),2,'0'),LPAD(HEX(stage),2,'0'),LPAD(HEX(event_id),8,'0')) AS BINARY))
) ENGINE=InnoDB;

-- Source: CosmicCuddle/azerothcore-wotlk @ e6924eafd68094d06aee595b8c43e567a7eb868d
-- Path: tests/character_services/alt_allocation_intent_candidate.sql
-- Git blob: 7d303ce6b1826dab2f7751ca6735321a88f81df6
-- DISPOSABLE TEST CANDIDATE ONLY. No production migration or activation.
-- Retained native allocation intent, NOT an entitlement or payment ledger.
CREATE TABLE ip_alt_allocation_intent (
    allocation_domain BIGINT UNSIGNED NOT NULL,
    request_key VARBINARY(128) NOT NULL,
    canonical_start VARBINARY(1024) NOT NULL,
    character_guid INT UNSIGNED NOT NULL,
    account_id INT UNSIGNED NOT NULL,
    preparation_epoch BIGINT UNSIGNED NOT NULL,
    intent_payload MEDIUMBLOB NOT NULL,
    state TINYINT UNSIGNED NOT NULL,
    occurrence_sequence BIGINT UNSIGNED NULL,
    attempt_id BIGINT UNSIGNED NULL,
    recovery_at BIGINT UNSIGNED NULL,
    recovery_audit VARBINARY(128) NULL,
    PRIMARY KEY (allocation_domain,request_key),
    UNIQUE KEY allocation_intent_start (allocation_domain,canonical_start),
    KEY allocation_intent_pending_owner (state,character_guid,account_id),
    CHECK (allocation_domain>0 AND character_guid>0 AND account_id>0 AND preparation_epoch>0),
    CHECK (OCTET_LENGTH(request_key) BETWEEN 1 AND 128 AND OCTET_LENGTH(canonical_start) BETWEEN 1 AND 1024),
    CHECK (OCTET_LENGTH(intent_payload) BETWEEN 1 AND 16384),
    -- State 1 is original acknowledged allocation only. State 2 is an
    -- independently audited, uncredited terminal invalidation, never ack.
    CHECK ((state=0 AND occurrence_sequence IS NULL AND attempt_id IS NULL AND recovery_at IS NULL AND recovery_audit IS NULL) OR
           (state=1 AND occurrence_sequence IS NOT NULL AND occurrence_sequence>0 AND attempt_id IS NOT NULL AND attempt_id>0
             AND recovery_at IS NULL AND recovery_audit IS NULL) OR
           (state=2 AND occurrence_sequence IS NOT NULL AND occurrence_sequence>0 AND attempt_id IS NOT NULL AND attempt_id>0
             AND recovery_at IS NOT NULL AND recovery_at>0 AND recovery_audit IS NOT NULL AND OCTET_LENGTH(recovery_audit) BETWEEN 1 AND 128))
) ENGINE=InnoDB;

-- Source: CosmicCuddle/azerothcore-wotlk @ e6924eafd68094d06aee595b8c43e567a7eb868d
-- Path: tests/character_services/alt_settlement_intent_candidate.sql
-- Git blob: 54f4c8d54ae3bd834c5f39733cc3c3c3dff8e2c0
-- DISPOSABLE TEST CANDIDATE ONLY; never run on production.
-- Retained exact terminal settlement intent; no entitlement or payment ledger.
-- Production migration ownership/review and full recovery remain outstanding.
CREATE TABLE ip_alt_settlement_intent (
    allocation_domain BIGINT UNSIGNED NOT NULL,
    attempt_id BIGINT UNSIGNED NOT NULL,
    occurrence_sequence BIGINT UNSIGNED NOT NULL,
    character_guid INT UNSIGNED NOT NULL,
    account_id INT UNSIGNED NOT NULL,
    preparation_epoch BIGINT UNSIGNED NOT NULL,
    request_key VARBINARY(128) NOT NULL,
    canonical_start VARBINARY(1024) NOT NULL,
    intent_payload MEDIUMBLOB NOT NULL,
    state TINYINT UNSIGNED NOT NULL,
    recovery_at BIGINT UNSIGNED NULL,
    recovery_audit VARBINARY(128) NULL,
    PRIMARY KEY (allocation_domain,attempt_id),
    KEY settlement_intent_pending (state,character_guid),
    CHECK (allocation_domain>0 AND attempt_id>0 AND occurrence_sequence>0),
    CHECK (character_guid>0 AND account_id>0 AND preparation_epoch>0),
    CHECK (OCTET_LENGTH(request_key) BETWEEN 1 AND 128 AND OCTET_LENGTH(canonical_start) BETWEEN 1 AND 1024),
    CHECK (OCTET_LENGTH(intent_payload) BETWEEN 1 AND 16384),
    -- 2 means independently audited committed effect, not original ACK.
    CHECK ((state IN (0,1) AND recovery_at IS NULL AND recovery_audit IS NULL) OR
           (state=2 AND recovery_at IS NOT NULL AND recovery_at>0 AND recovery_audit IS NOT NULL
             AND OCTET_LENGTH(recovery_audit) BETWEEN 1 AND 128))
) ENGINE=InnoDB;

