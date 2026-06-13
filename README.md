# Roblox Agent OS

A Claude Code **agent operating system** tuned for **Roblox Studio / Luau**
development. It mirrors the structure of the original Agent OS but replaces the
web/PIPEDA risk model with Roblox's real risks: **server authority, exploit
prevention, child safety, DataStore correctness, mobile performance, and
visual/world craft**. You drive Claude Code as an orchestrator; it routes work to
25 specialist agents, enforces a tiered gate stack, and keeps the project
self-consistent with `.context/constraints.md`.

## Platform & compliance note

This pack is built around **Roblox's Terms of Use and Community Standards**, not
privacy law. The audience skews under 13, so the defaults assume a child is on
the other end: all user-typed text shown to others must pass
`TextService:FilterStringAsync`, no real-world personal data is collected, and
content stays within the declared maturity rating. *This is not legal/policy
advice — Roblox policy changes; verify current policy in the Creator Hub before a
public launch.*

## Coverage

| Area | Covered by |
|---|---|
| Code & tests (Luau, `--!strict`, TestEZ) | implementer, test-writer, verifier |
| Architecture & game systems | architect, gameplay-architect |
| Remote surface (typed contracts) | remote-architect (`docs/remotes.md`) |
| Exploit prevention / server authority | exploit-reviewer, anti-cheat-specialist |
| DataStore correctness | datastore-specialist |
| Moderation & child safety | moderation-safety-reviewer |
| Monetization (ToS-compliant) | monetization-specialist |
| Performance (mobile floor) | performance-watcher |
| UI / accessibility | ui-specialist |
| Characters / humanoids | character-specialist |
| Worlds / maps / streaming | world-architect, terrain-specialist |
| Lighting & visual atmosphere | lighting-specialist |
| Camera & cinematics | camera-specialist |
| NPCs & pathfinding | npc-specialist |
| Animation & tweens | animation-specialist |
| VFX & spatial audio | vfx-audio-specialist |
| Docs, ADRs, learning loop | docs-keeper, memory-curator |

## What's NOT covered

Game design, art / 3D modeling, animation rigging, audio composition, level-design
taste, anti-cheat hardware bans (Byfron/Hyperion), Roblox staff-side moderation
decisions, MicroProfiler trace interpretation, live ops / community management,
and competitive balance numbers. Agents guide, constrain, and clean up around
these — they do not author the assets or make the judgment calls. See
`KNOWN-GAPS.md`.

## The agent roster (25)

**Foundation (every task):** librarian, architect, scaffolder, test-writer,
implementer, verifier, docs-keeper, memory-curator.

**Always-on reviewers:** exploit-reviewer, moderation-safety-reviewer.

**Game specialists:** gameplay-architect, remote-architect, datastore-specialist,
monetization-specialist, performance-watcher, anti-cheat-specialist, ui-specialist,
character-specialist, world-architect, vfx-audio-specialist.

**Visual craft:** lighting-specialist, terrain-specialist, camera-specialist,
npc-specialist, animation-specialist.

Each agent follows the same 8-section shape: Discovery → Process →
Self-validation → Explicit handoffs → Hard rules → Anti-patterns → Output
format → Stop conditions.

## Human gates (constraints §15 — no agent decides these)

Publishing to production; age/maturity-rating changes; enabling third-party
HTTP/teleports/data egress; randomized paid-item design/odds/pricing; pricing or
economy rebalances; live DataStore schema migrations; wiping/bulk-mutating live
data; splitting/merging places; framework adoption; the R6/R15/Rthro rig choice;
core game-loop/genre/monetization-model decisions; permanent/extended bans; bulk
player actions.

## How the chain wires together

```
librarian → architect → (gameplay/remote/world/lighting/terrain/character/
  npc/camera/animation specialists, as the task requires)
  → test-writer → implementer → verifier
  → exploit-reviewer + moderation-safety-reviewer (always)
  → (anti-cheat / datastore / monetization / performance / ui specialists)
  → docs-keeper
```

See `workflows/orchestration.md` for the full routing and failure handling.

## The gate stack

`bash scripts/verify.sh` runs four tiers: **Static** (StyLua, Selene,
luau-analyze) → **Exploit audit** (`scripts/exploit-audit.sh`) → **Tests** (Lune)
→ **Schema check**. Tools not installed locally are skipped but run in CI
(`.github/workflows/`). A skipped *critical* gate is a FAIL, not a pass.

## Repo layout

```
.claude/agents/   25 specialist agents
.context/         constraints (load-bearing), preferences, decisions, patterns,
                  lessons, glossary, feedback-log
.github/workflows verify.yml, selene.yml
scripts/          verify.sh, exploit-audit.sh, schema-check.sh, run-tests.luau
workflows/        orchestration, new-project, start-task, before-shipping, weekly-review
playbooks/        incident-response, datastore-rollback
templates/        module, remote-handler, service, test
docs/             remotes, game-design, npcs, world-layout (generated contracts)
src/              shared / server / client (Rojo-synced)
default.project.json  wally.toml  stylua.toml  selene.toml  aftman.toml
CLAUDE.md         orchestrator guide (read first)
```

## Getting started

See `QUICKSTART.md`.
