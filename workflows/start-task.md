# Workflow — start a task

The per-task loop once the project exists.

## Steps

1. **librarian briefs** — active constraints, relevant decisions/patterns, and
   the human gates this specific task triggers.
2. **Route to specialists** by task type (see `orchestration.md` routing table).
   Design-before-code: ensure the relevant design doc exists
   (`docs/game-design.md`, `docs/remotes.md`, `docs/world-layout.md`, `docs/npcs.md`).
3. **test-writer** writes specs (AC → test 1:1; validation tests for any remote).
4. **implementer builds** to the specs and the contract; runs StyLua/Selene locally.
5. **verifier runs gates** — `bash scripts/verify.sh` must be green.
6. **exploit-reviewer + moderation-safety-reviewer sign off** (always, parallel),
   plus the specialist reviewer(s) for the system touched.
7. **docs-keeper** syncs module headers, contracts, ADRs, changelog.
8. **Human merges** the PR.

## Failure handling

- Reviewer FAIL → implementer fixes with the specific findings → re-run verifier
  + the failing reviewer. Repeat until green.
- Human gate triggered → STOP, surface to human, resume after the decision is
  recorded in `decisions.md`.

## During the task

- Append course-corrections and "do it this way next time" notes to
  `.context/feedback-log.md`. The memory-curator turns durable signal into a PR
  later — don't edit `patterns.md`/`lessons.md` by hand mid-task.

## Definition of done

- Every acceptance criterion has a passing test.
- Gate stack green (all installed tiers; CI covers the rest).
- Required reviewers signed off (always-on + system specialists).
- Docs/contracts in sync.
- No triggered human gate left unresolved.
