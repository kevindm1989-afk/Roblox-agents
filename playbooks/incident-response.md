# Playbook — incident response

For live incidents: an exploit in the wild, data corruption, an unexpected ban
wave, or crashes. Move fast, but never make an irreversible live-data change
without the human gate.

## 1. Classify

Identify which kind of incident this is:
- **Client exploit** — players gaining currency/items/abilities they shouldn't.
- **DataStore corruption / loss** — players reporting lost progress.
- **Unexpected ban/kick wave** — anti-cheat false-positives.
- **Crash / instability** — servers dying, memory climb, hangs.

## 2. Ranked hypotheses

For each plausible cause, write a row:

| Mechanism | Evidence for | Evidence against | Cheapest test |
|---|---|---|---|

Pick the cheapest test that discriminates between the top hypotheses. Confirm the
mechanism before you change anything.

## 3. Respond by class

**Client exploit**
1. Identify the abused Remote (cross-check `docs/remotes.md`).
2. Pull or gate the Remote server-side (flip a feature flag / reject the action).
3. exploit-reviewer designs the server-side patch (add the missing validation
   layer); implementer applies it via `src/` + Rojo.
4. anti-cheat-specialist adds detection/logging if the abuse passed basic validation.
5. Ship the patch through the normal gate stack; publish (human).

**DataStore corruption / loss**
1. **STOP writes immediately** — flip the kill-switch flag so the server stops
   persisting (players get a "service unavailable" message; no data written).
2. Assess scope: how many players, which fields, which schema version.
3. datastore-specialist leads. If a backup/version history exists, plan a restore.
4. **Restoring or mutating live data is a human gate (§15)** — get approval.
5. See `playbooks/datastore-rollback.md` for schema-migration-specific recovery.

**Ban/kick wave (false positives)**
1. anti-cheat-specialist reviews the detection threshold and logs.
2. Loosen/disable the offending check (it's server-side; ship the change).
3. **No automated reinstatement of bans** — human reviews the log and decides.

**Crash / instability**
1. performance-watcher checks for leaked connections, unbounded loops, memory climb.
2. Identify the regressing change (recent ship?). Roll forward a fix via `src/`.
3. If it's a per-spawn connection leak, the fix is a Trove cleanup path.

## 4. After the incident

- Append a `feedback-log.md` entry: what happened, root cause, the guardrail added.
- memory-curator proposes a `lessons.md` entry (via PR) so it can't recur silently.
- docs-keeper updates any contract that changed.

## Hard rules

- Never mutate or wipe live player data without the human gate (§15).
- Never auto-reinstate or auto-issue bans — agents flag, humans decide.
- Patches still go through the gate stack — speed does not skip review.
