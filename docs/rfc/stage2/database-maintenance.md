# Stage 2 database maintenance

The owner requested the existing realm's normal Naxxramas Core SQL updater
instead of a manual seed. The private playtest branch includes
`data/sql/db-world/2026_12_22_00_rfc_stage2_boss_equipment.sql`.
The previously tested manual seed is now an alternative historical artifact;
do not run both. This change does not authorize a stable merge.

## First application

Keep game services stopped until a verified equivalent pre-RFC backup, the
matching compiled source, and the four verified server DBCs are in place.
Keep ordinary players and other project writers out of the maintenance window.
Confirm the client patch is backed up and matched before login.

The migration installs 25 new item_template rows, changes eight fields of
the exact 14148 preimage, and installs three spell_script_names rows in one
transaction. It preserves the five other original items and existing loot
tables. It needs the normal world updater enabled, the correct source
directory, and MySQL routine creation/execution/cleanup privileges and full
trigger metadata visibility. If a guard refuses, do not force the migration,
delete conflicting rows, or edit the updater ledger. A refused CALL may
leave its routine; review exact state before any cleanup or retry.

## Future maintenance and recovery

The updater records applied filenames and SQL hashes in the world updates
table. Unchanged migrations are skipped; they do not continuously enforce
item contents. Keep the original migration immutable once applied. If a
future update changes these records, compare the current effective database
and DBC state with the reviewed catalogue, all 138 expected item fields,
binding definitions and any later approved revisions. Back up the actual
pre-repair state. Review a new, versioned corrective migration targeting
only the confirmed owned fields/rows. Refuse ambiguity, collisions,
unexpected references or changes from another workstream. Do not use a
blanket DELETE/REPLACE or delete an updater ledger row to force old data.

The initial migration deliberately refuses a direct replay. This is safe
against an accidental manual second installation, but a crash after commit
and before updater ledger insertion requires reviewed reconciliation; no
automatic recovery of that window is claimed. DBC binary changes are not
restored by SQL, and must be merged against current client/server assets
using the separate record register and source delta. No automatic
per-startup repair has been implemented.

Keep the matched pre-test server/source/database/client backups until
gameplay acceptance. Actual installation, updater application, complete
installed-module compatibility and gameplay still require evidence. The
known Stage 6 incoming-proc blocker remains; first playtest is loot-only.
