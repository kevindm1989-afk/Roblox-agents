# Known gaps — what this Agent OS does NOT do

Honest boundaries. These are out of scope by design, or hard model ceilings. The
agents guide, constrain, and clean up around them — they do not replace the human
judgment or asset creation involved.

## Game design is a human job
Agents enforce config-module discipline, server authority, and state-machine
structure — but the core loop, genre, and "is this fun" judgment are yours
(constraints §15). The gameplay-architect designs *within* your decision.

## Art, 3D modeling, animation rigging, audio composition — out of scope
Agents guide cleanup, lifecycle, and performance constraints (track cleanup, sound
cleanup, triangle budgets, PBR placement). They **do not create assets**: no
modeling, no rigging, no keyframe animation, no music/SFX authoring. The
animation-specialist can tell you anticipation/follow-through is missing; it
cannot author the curve.

## Anti-cheat hardware layer (Byfron / Hyperion) — opaque
Agents flag patterns that commonly trip client-side protection and enforce
server-side sanity checks (constraints §11). They **cannot audit or predict
Hyperion's decisions** — that layer is closed and Roblox-controlled.

## Roblox-side moderation decisions — not controllable
Agents reduce risk via `TextService` filtering and Community Standards compliance
(constraints §2). They **cannot control or appeal staff moderation decisions** on
your experience or assets.

## Physics tuning from MicroProfiler traces — human reads the trace
Agents set up the profiling workflow and enforce budgets (constraints §4). Reading
a MicroProfiler trace and making the physics/tuning call is a human task — the
performance-watcher frames the question; you read the numbers.

## Live ops, community management, Discord — out of scope
Update cadence, community moderation, social channels, and player support are not
modeled here.

## Competitive balance numbers — human judgment
Agents enforce that all tunables live in the config module so balance changes
never touch logic (constraints §9). The **values themselves** — how much damage,
how long a cooldown, what a reward is worth — are a human judgment call.

## Headless test execution is partial
`scripts/run-tests.luau` discovers `*.spec.luau` specs but the shipped shim does
not yet *execute* TestEZ headlessly. Wire `run-in-roblox` or a Lune↔TestEZ bridge
for full CI test execution; until then, run specs in Studio (TestEZ in Run mode).

## Package versions are starting points
`wally.toml` and `aftman.toml` pin sensible versions, but tool/package releases
move fast. Verify current versions on wally.run / the tools' repos before relying
on them for a launch.
