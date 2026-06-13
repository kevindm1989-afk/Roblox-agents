# Workflow — before shipping

The checklist before any publish to the live universe. The human owns the publish
step; agents make sure everything below is true first.

## Pre-ship checklist

- [ ] **Gate stack green** — all tiers: StyLua, Selene, luau-analyze, tests,
      exploit-audit, schema-check (`bash scripts/verify.sh` exits 0; CI green).
- [ ] **exploit-reviewer** signed off on all new/changed remotes (validated
      against `docs/remotes.md`).
- [ ] **moderation-safety-reviewer** signed off on all user-text paths
      (everything displayed to others is filtered).
- [ ] **anti-cheat-specialist** signed off on any movement/combat systems.
- [ ] **datastore-specialist** signed off on any schema changes (and a live
      migration, if any, is human-approved).
- [ ] **monetization-specialist** signed off on any new purchasables
      (ProcessReceipt idempotent; entitlements server-side).
- [ ] **performance-watcher** signed off — no regressions vs `preferences.md`
      budgets (part/triangle counts, particle rate, post-processing, NPC density).
- [ ] **ui-specialist** signed off on any new/changed UI screens.
- [ ] **character-specialist** signed off on any character/humanoid changes.
- [ ] **world-architect** signed off on any new map areas or place changes.
- [ ] **lighting-specialist** signed off on any visual-atmosphere changes.
- [ ] **terrain-specialist** signed off on any terrain/world-layout changes.
- [ ] **camera-specialist** / **npc-specialist** / **animation-specialist** /
      **vfx-audio-specialist** signed off on their respective changes.
- [ ] **docs/** contracts in sync with the shipped code.
- [ ] **No unresolved human gate** (constraints §15).
- [ ] **Human reviewed and approved the PR.**
- [ ] **Human published from Creator Dashboard** (never agent-automated).

## Human gates that block a public ship

From constraints §15:
- Publishing to the public/production universe (the publish itself).
- Any age/maturity-rating change.
- Enabling third-party HTTP / teleports / external data egress.
- A live DataStore schema migration; any bulk live-data mutation.
- Randomized paid-item design/odds/pricing; economy rebalance.

If any of these apply and aren't human-approved, the ship is blocked.
