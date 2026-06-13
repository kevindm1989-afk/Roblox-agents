# Playbook — DataStore rollback (schema migration gone wrong)

When a schema migration corrupts or mis-shapes live player data. The goal is to
stop the bleeding, understand the damage, and recover without making it worse.
Every live-data action here is a **human gate (§15)**.

## 1. Enable the kill switch

- Flip the persistence kill-switch flag: the server stops writing profiles and
  shows players a "service temporarily unavailable" message.
- This prevents the bad migration from corrupting more profiles on each load.
- Confirm: no further writes are happening (check logs).

## 2. Identify the bad schema version

- Determine which schema version the bad migration introduced.
- Identify the symptom: missing field, wrong type, dropped sub-table, etc.
- Scope it: which players are affected (everyone who loaded post-migration vs a
  subset).

## 3. Deploy a tolerant read path

- datastore-specialist writes a read path that **handles both the old and the new
  schema** — it can read a pre-migration profile and a (possibly broken)
  post-migration profile without erroring or wiping.
- This buys time and stops further data loss while the decision is made.
- Ship this read-path change through the normal gate stack.

## 4. Human decides: forward-fix or rollback

This is the human gate. Two paths:

- **Forward-fix:** write a corrective migration that repairs the broken field
  from whatever sound data remains. Preferred when the original data is recoverable.
- **Rollback:** restore profiles from backup / DataStore version history to the
  pre-migration state, accepting the loss of any progress since the migration.

The human chooses based on scope, recoverability, and how much progress is at risk.

## 5. Verify in a private test place, then resume

- Apply the chosen fix in a **private test place** with copies of affected
  profiles (never test on live data).
- datastore-specialist verifies: the unhappy paths (load failure, throttle,
  double login, version mismatch) all behave, and no field is silently dropped.
- Only after verification: **disable the kill switch** and resume writes.
- Monitor the first wave of loads/saves closely.

## 6. After recovery

- `feedback-log.md` entry + a `lessons.md` proposal (memory-curator PR): what the
  migration got wrong and the guardrail (a migration test, a staged rollout).
- docs-keeper records the schema version history in `decisions.md`.

## Hard rules

- Migrations against live data, restores, and bulk mutations are human gates (§15).
- Never test a fix against live profiles — use copies in a private place.
- Never resume writes until the fix is verified.
- Schema versions are append-only history; record them in `decisions.md`.
