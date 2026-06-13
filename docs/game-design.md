# Game design

> **Owned by the gameplay-architect.** Must exist before any game system is coded
> (constraints §9). Defines what the game *is* at a systems level.

## Core loop
_The repeating sequence the player engages with. Steps:_
1. …

## Win / lose conditions
_What ends a round/session and how._

## Player progression
_How the player advances over sessions (and what persists — see datastore-specialist)._

## State machines
_For every system with 3+ states, list states + transitions (text or mermaid)._

```
Lobby → Loading → InRound → RoundEnd → Lobby
```

## Config surface
_Every tuneable value lives in `src/shared/Config.luau`. List them here with
default and range so balance changes never touch logic._

| Value | Default | Range | System |
|---|---|---|---|
| _ExampleCooldown_ | 0.25s | 0.1–1.0s | Action |

## Server authority
_Which outcomes the server owns (currency, score, win condition, ownership)._

## Human gates (constraints §15)
_Core loop / genre / monetization model decisions recorded in `decisions.md`._
