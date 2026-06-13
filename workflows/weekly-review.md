# Workflow — weekly review

A lightweight recurring cadence to keep the project healthy and the Agent OS
sharp. Run roughly weekly, or after any intense build sprint.

## Steps

1. **memory-curator** reads `.context/feedback-log.md` since the last review and
   proposes durable additions/prunings to `patterns.md` and `lessons.md` as a PR
   titled `Memory update: YYYY-MM-DD`. Biases toward pruning. Never touches
   `constraints.md`.
2. **performance-watcher** spot-checks current budgets against `preferences.md` —
   has anything crept over (part counts, post-processing, NPC density)? File
   findings.
3. **docs-keeper** audits `docs/` against the code — any contract drift in
   `remotes.md`, `game-design.md`, `npcs.md`, `world-layout.md`? Fix or flag.
4. **librarian** reviews the human-gate log — any decisions made informally that
   should be recorded as ADRs in `decisions.md`?
5. **Capability-gap scan** — did any task this week hit "no agent covers this"?
   If a recurring, well-bounded need emerged, propose an agent per the protocol
   in `CLAUDE.md` (human approves). One-offs don't justify a new agent.

## Outputs

- One `Memory update: YYYY-MM-DD` PR (or an explicit "nothing durable this week").
- A short note in `feedback-log.md` recording the review happened.
- Any new ADRs appended to `decisions.md` (by docs-keeper, human-approved).

## Anti-patterns

- Letting `patterns.md`/`lessons.md` grow unbounded — pruning is the point.
- Editing `constraints.md` during review (only humans, only on explicit request).
- Adding agents for one-off needs.
