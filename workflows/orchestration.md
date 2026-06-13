# Orchestration — the chain for a typical task

The orchestrator (see `CLAUDE.md`) routes every task through the relevant
specialists in this order. Steps in parentheses run only if the task touches them.

```
librarian
  → architect
  → gameplay-architect        (if new game system)
  → remote-architect          (if remotes involved)
  → terrain-specialist        (if world/map building)
  → lighting-specialist       (if lighting / visual atmosphere)
  → world-architect           (if asset / place / streaming structure)
  → character-specialist      (if character / humanoid work)
  → npc-specialist            (if NPC / pathfinding)
  → camera-specialist         (if custom camera / cutscene)
  → animation-specialist      (if animations or tweens)
  → test-writer
  → implementer
  → verifier
  → exploit-reviewer + moderation-safety-reviewer   (parallel, ALWAYS)
  → anti-cheat-specialist     (if movement / position / combat)
  → datastore-specialist      (if persistence involved)
  → monetization-specialist   (if purchases involved)
  → performance-watcher + vfx-audio-specialist      (if VFX / audio / asset work)
  → ui-specialist             (if any UI touched)
  → docs-keeper
```

## Design-before-code gates

Some specialists must produce a document **before** implementation begins:

- **gameplay-architect** → `docs/game-design.md` (core loop, config outline)
- **remote-architect** → `docs/remotes.md` (the contract exploit-reviewer audits)
- **terrain-specialist** → `docs/world-layout.md` (grey-box + height plan)
- **npc-specialist** → `docs/npcs.md` (states + recompute intervals)

If the design doc for an in-scope area doesn't exist, the implementer does not start.

## Always-on reviewers

`exploit-reviewer` and `moderation-safety-reviewer` run on **every** ship, in
parallel, even if the task didn't obviously touch their area. They are the last
line before merge.

## Failure routing

- Any reviewer returns **FAIL** → back to **implementer** with the specific
  findings and required fixes. Re-run verifier and the failed reviewer after the fix.
- A **human gate** is triggered (constraints §15) → STOP, surface it to the human,
  resume only after the decision is made and recorded in `decisions.md`.
- A **capability gap** (no agent covers it) → flag per the protocol in `CLAUDE.md`.

## Quick routing table

| Task type | Specialists (beyond the always-on reviewers) |
|---|---|
| New game system | gameplay-architect → architect → remote-architect |
| New remote | remote-architect → exploit-reviewer → (anti-cheat if movement) |
| Persistence change | datastore-specialist |
| Map / world area | terrain-specialist → world-architect → lighting-specialist → performance-watcher |
| UI screen | ui-specialist → (animation-specialist for tweens) |
| Character / humanoid | character-specialist → anti-cheat-specialist |
| NPC | npc-specialist → performance-watcher |
| Camera / cutscene | camera-specialist → lighting-specialist |
| VFX / audio | vfx-audio-specialist → performance-watcher |
| Purchase / pass | monetization-specialist → datastore-specialist |
