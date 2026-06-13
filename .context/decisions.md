# Decisions — Architecture Decision Record (ADR) log

> Append-only. Each entry: date, decision, status, context, consequences.
> Seeded with the foundational decisions of this Agent OS. New ADRs are added
> by agents (docs-keeper) or humans; superseding an ADR means adding a new
> entry that marks the old one `Superseded`, never deleting history.

---

## ADR-0001 — Rojo over direct Studio editing
- **Date:** 2026-06-13
- **Status:** Accepted
- **Context:** Studio is great for art, physics, and testing, but storing the
  canonical script source inside `.rbxl` files makes version control, review,
  and collaboration nearly impossible.
- **Decision:** All source-controlled scripts live under `src/` and sync into
  Studio via Rojo (`default.project.json`). Studio is for testing, art, and
  physics tuning only — never the canonical script source.
- **Consequences:** Requires Rojo installed locally; `rojo serve` is part of the
  dev loop. CI lints/tests `src/` directly without opening Studio.

## ADR-0002 — Wally for package management
- **Date:** 2026-06-13
- **Status:** Accepted
- **Context:** Copy-pasting community modules into the repo makes upgrades and
  auditing painful and loses provenance.
- **Decision:** Dependencies are declared in `wally.toml` with pinned versions,
  installed into `Packages/` (git-ignored), and locked via `wally.lock` (committed).
- **Consequences:** `wally install` is a setup step. `wally.lock` must be
  committed (enforced by `scripts/schema-check.sh`).

## ADR-0003 — StyLua formatting, 2-space indent
- **Date:** 2026-06-13
- **Status:** Accepted
- **Context:** Hand-formatting debates waste time and produce noisy diffs.
- **Decision:** StyLua enforces formatting via `stylua.toml`: column width 100,
  Unix line endings, 2-space indent, AutoPreferDouble quotes, always-parens calls.
- **Consequences:** `stylua --check src/` is a Tier-1 gate. Format before commit.

## ADR-0004 — Selene with the `roblox` standard library
- **Date:** 2026-06-13
- **Status:** Accepted
- **Context:** Generic Lua linting misses Roblox-specific footguns and produces
  false positives on Roblox globals.
- **Decision:** Selene lints `src/` with `std = "roblox"`. Deny-level findings
  fail the gate.
- **Consequences:** `selene src/` is a Tier-1 gate.

## ADR-0005 — ProfileStore for persistence (default)
- **Date:** 2026-06-13
- **Status:** Accepted
- **Context:** Hand-rolled DataStore code repeatedly causes silent data loss
  (no session lock, lost updates, no BindToClose flush).
- **Decision:** Use ProfileStore (successor to ProfileService) as the default
  persistence layer. Hand-rolled DataStore code requires explicit justification
  in this log.
- **Consequences:** Session locking, BindToClose, and migration handling are
  delegated to a battle-tested library. datastore-specialist verifies usage.

<!-- New decisions are appended below this line. -->
