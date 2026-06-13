# Workflow — new project

The cold-start sequence for a brand-new game on this Agent OS.

## Steps

1. **scaffolder** — set up Rojo (`default.project.json`), Wally (`wally.toml` +
   `wally install`), StyLua/Selene config, `aftman.toml` toolchain pins, and the
   `src/` folder structure. Confirm `bash scripts/verify.sh` is green on the
   empty template.
2. **librarian** — brief on constraints, decisions, preferences, and which human
   gates the project's concept triggers (core loop / genre / monetization model
   are human gates — get them decided first).
3. **gameplay-architect** — define the core loop, win/lose, progression, and the
   config module. Write `docs/game-design.md`.
4. **architect** — define technical service boundaries and the replication
   topology for the designed systems; produce the ordered task list.
5. **remote-architect** — define the remote surface in `docs/remotes.md`.
6. **world-architect** — decide Workspace structure and the `StreamingEnabled`
   setting (document in `preferences.md`); set part/triangle budgets.
7. **lighting-specialist** — lock the lighting technology in `preferences.md`
   *before* any world art begins.
8. **test-writer** — seed the first specs (AC → test, remote validation tests).
9. **implementer** — build to the task list and specs.
10. **verifier** — run the full gate stack; must be green.
11. **exploit-reviewer + moderation-safety-reviewer** — sign off.
12. **Human** — publishes to Studio / Creator Dashboard (never agent-automated).

## Pre-flight human gates (decide before step 3)

From constraints §15 — these block design:
- Core game loop concept and genre
- Monetization model (cosmetic-only vs pay-to-win spectrum)
- R6 / R15 / Rthro rig
- Framework adoption (Knit / Matter / Flamework / none)
- Lighting technology (affects all later world art)

Record each decision in `.context/decisions.md` before proceeding.

## Definition of "project initialized"

- `bash scripts/verify.sh` exits 0 on the empty template.
- `default.project.json` syncs cleanly in Rojo into a blank place.
- `docs/game-design.md` and `docs/remotes.md` exist (even if minimal).
- `preferences.md` records: framework, rig, streaming, lighting technology, budgets.
