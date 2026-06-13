# NPCs

> **Owned by the npc-specialist.** Defines each NPC type's state machine and path
> recomputation interval before implementation (constraints §19).

## Per NPC type

### _ExampleGuard_
- **States:** Idle → Patrol → Chase → Attack → Flee
- **Transitions:** _(trigger → from → to)_
- **Path recompute interval:** _e.g. 0.5s (fast) / 2s (slow)_
- **NoPath handling:** _what it does when no path is found (never freeze/error)_
- **Pathfinding:** PathfindingService / audited package (no hardcoded waypoints)
- **Cleanup:** Trove owns all connections; released on removal
- **Authority:** server-side logic; client interpolates toward server position

## Density budget
- Max concurrent navigating NPCs: _see `preferences.md`_ (benchmark before raising)

_Add one section per NPC type._
