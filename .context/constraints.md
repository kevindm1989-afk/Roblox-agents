# Constraints — the non-negotiable shape of this project

> This file is the load-bearing equivalent of the original Agent OS
> `constraints.md`. In the web pack, that file encoded **Canadian privacy law
> (PIPEDA/PHIPA)** and drove the privacy/security reviewers. On Roblox, privacy
> law is *not* the dominant risk — the dominant risks are **client trust,
> exploitation, child safety, and platform compliance**. Those are encoded here.
>
> **Never auto-edit this file via the learning loop.** It changes only by
> explicit human request.

---

## 1. Server authority is absolute (the #1 rule)

The Roblox client is fully untrusted. An exploiter controls their own client
completely: they can call any `RemoteEvent`/`RemoteFunction` with any arguments,
at any rate, read any value replicated to them, and run arbitrary Luau in their
own context.

**Hard rules:**

- **The server is the single source of truth** for currency, inventory, stats,
  progression, ownership, position-authority for anything that matters, and any
  outcome that affects other players.
- **Every `RemoteEvent`/`RemoteFunction` handler on the server validates
  everything:** the player is allowed to do this, the arguments are the right
  *type*, within the right *range*, refer to objects the player legitimately
  owns/can-reach, and the action passes a *rate limit* and a *cooldown*.
- **Never trust a value the client sends about itself** (its score, its money,
  "I bought this", "I killed that"). The client may *request*; the server
  *decides* and *replicates the result back*.
- **Never put the decision logic on the client** for anything an exploiter would
  want to cheat. Client code is for input, prediction, and presentation only.
- `RemoteFunction` invoked **by** the client and yielding on the server is a
  denial-of-service vector — prefer `RemoteEvent` round-trips or bounded,
  non-yielding `OnServerInvoke`.

Any agent that produces a client-trusting handler **fails the exploit gate**
(`scripts/exploit-audit.sh`).

---

## 2. Child-safety & platform compliance (the #2 rule)

Roblox's audience skews under 13. Assume a child is on the other end unless the
experience is explicitly age-gated. This shapes content, chat, and data.

**Hard rules:**

- **All user-generated text that will be shown to anyone must pass
  `TextService:FilterStringAsync`** (and be re-filtered per recipient where the
  API requires it). This includes names of pets/bases/teams, sign text, custom
  emotes — anything a player can type. Unfiltered display of user text is a
  Community Standards violation and an automatic moderation-gate failure.
- **No collection of real-world personal information.** Do not ask for or store
  real names, ages, emails, addresses, social handles, photos, or off-platform
  contact info. Do not build flows that push players to off-platform services.
- **No content that violates Roblox Community Standards:** no real-world gambling
  mechanics (see §5), no romantic/dating content, no depictions that sexualize
  minors, no extremist content, no instructions for real-world harm, no
  scary/graphic content beyond what the experience's age rating permits.
- **Respect the maturity/age rating.** Content must match the rating declared in
  Creator Dashboard. If a feature would push the rating up, that is a human
  decision, not an agent decision.
- **No dark patterns aimed at children** (fake scarcity timers tied to spend,
  manipulative "your pet will die" pressure, etc.).

Anything touching chat, naming, or user text routes through the
**moderation-safety-reviewer** before shipping.

---

## 3. DataStore correctness (the #3 rule — where data is silently lost)

`DataStoreService` is the persistence layer and it has sharp edges that cause
*silent data loss* if ignored.

**Hard rules:**

- **Session locking.** A profile must not be writable by two servers at once
  (player rejoins fast, teleports between places, server migration). Use a
  session-lock pattern (or adopt **ProfileService / ProfileStore**, the
  community standard — strongly preferred over hand-rolled DataStore code).
- **Throttling is real.** Respect request budgets; batch and debounce writes;
  never write on every change. Coalesce to periodic autosave + save-on-leave +
  `BindToClose` flush.
- **`BindToClose`** must flush all dirty profiles on server shutdown, with a
  bounded wait.
- **Never overwrite on read failure.** If a load fails or returns `nil`
  unexpectedly, the player gets a *do-not-save* flag, not a fresh wiped profile.
- **Schema migrations are explicit and versioned.** Every profile carries a
  schema version; loads run forward-migrations; never assume a field exists.
- **`UpdateAsync`, not `GetAsync` + `SetAsync`,** for any read-modify-write to
  avoid lost updates across servers.
- **Test the unhappy paths:** load failure, throttle, mid-save shutdown, double
  login, version mismatch.

All persistence work routes through the **datastore-specialist**.

---

## 4. Performance budget (mobile is the floor, not the ceiling)

Most Roblox sessions are on phones and low-end devices. Design to the floor.

**Hard rules / budgets (tune per project in `preferences.md`):**

- **Server frame budget:** server step should stay well under one frame; no
  unbounded per-frame loops over all players/parts. No `while true do ... end`
  without a `task.wait()` and a clear exit.
- **Replication discipline:** don't replicate what clients don't need. Avoid
  large `Instance` trees streamed to every client; use `StreamingEnabled` and
  per-player relevance.
- **Memory:** clean up connections (`:Disconnect()`), destroyed instances, and
  `task`/`thread` references. A leaked `RBXScriptConnection` per spawn is a
  guaranteed memory climb. Prefer `Trove`/`Maid`/`Janitor` for lifecycle.
- **Instance count:** prefer pooling for frequently spawned objects
  (projectiles, pickups). Don't `Instance.new` in a hot loop.
- **Client:** target 60 FPS on mid-tier mobile; offload heavy work off the
  render step; never block with synchronous loops on `RenderStepped`.

The **performance-watcher** reviews against these.

---

## 5. Monetization must be ToS-compliant

- Sell **Game Passes** (permanent) and **Developer Products** (consumable) via
  `MarketplaceService`. **Validate every purchase on the server**
  (`ProcessReceipt` must be idempotent and grant exactly once — it can fire
  multiple times).
- **No real-money gambling or loot mechanics that violate Roblox's paid
  random-item rules.** If randomized rewards are involved, follow Roblox's
  current paid-random-item policy (odds disclosure / restrictions). When in
  doubt, this is a **human gate**, not an agent decision.
- **No off-platform payment**, no soliciting Robux/cash outside Roblox systems,
  no "trade me Robux for X" flows.
- Currency and entitlements are **server-authoritative** (see §1). The client
  showing "you own this" is cosmetic; the server enforces it.

Monetization features route through the **monetization-specialist**.

---

## 6. Engineering baseline

- **Language:** Luau, strict typing where practical (`--!strict` at the top of
  new modules; at minimum `--!nonstrict`). New code is type-annotated.
- **Style:** enforced by **StyLua** (`stylua.toml`). No hand-formatting debates.
- **Lint:** enforced by **Selene** (`selene.toml`) with the `roblox` standard
  library. Selene findings at deny-level fail the gate.
- **Analysis:** **luau-lsp analyze** (or Roblox's `luau-analyze`) must pass with
  no errors against generated Roblox API types.
- **Structure:** code lives under `src/` and syncs into Studio via **Rojo**
  (`default.project.json`). No editing logic directly in Studio for anything
  that should be source-controlled — Studio is for testing, art, and physics
  tuning, not for the canonical script source.
- **Dependencies:** managed by **Wally** (`wally.toml`). Pin versions. Prefer
  audited community packages (ProfileService/ProfileStore, Knit/Matter/Flamework
  if a framework is adopted, Trove/Janitor, TestEZ/Jest-Lua) over re-inventing.
- **Tests:** **TestEZ** or **Jest-Lua**, runnable headless in CI (via Lune or
  `run-in-roblox`). New systems ship with tests; remote handlers ship with
  validation tests.

---

## 7. Secrets handling

- **No API keys, place secrets, or `DataStore` keys in client code.** Anything a
  client can read is public.
- **HttpService** calls live server-side only; keys come from secure storage,
  never committed. Use Roblox's **Secrets** (`HttpService` open-cloud secrets)
  where available rather than hardcoding.
- Never commit `.ROBLOSECURITY` cookies, Open Cloud API keys, or `*.rbxl` files
  containing embedded credentials. See `.gitignore`.

---

## 9. Game systems & architecture

Games are made of interacting systems. Uncontrolled coupling between systems
is the primary source of bugs that are hard to reproduce and impossible to test.

**Hard rules:**

- **Every game system is a self-contained module** with a defined interface.
  Systems communicate through events or explicit API calls — never by reaching
  into each other's internals or reading `_G` / shared tables directly.
- **The game loop is server-authoritative.** Round start, round end, score,
  win condition, and state transitions are decided on the server and replicated.
  The client shows state; it does not own it.
- **State machines for anything with phases.** Rounds, lobby, loading, cutscenes,
  combat states — use an explicit state machine rather than flag soup
  (`if isInRound and not isDead and not isLoading`). The state machine is
  testable; flag soup is not.
- **No magic numbers in game logic.** All tunable values (speed, damage, cooldown
  duration, spawn intervals, currency rewards) live in a single config module
  (e.g. `shared/Config.luau`) or in a `preferences.md`-documented table. Never
  hardcode `50` for damage in the middle of a combat function.
- **Balance changes are config changes, not code changes.** Tuning a number
  should never require touching logic. The config module is the only place
  numbers live.
- **Decouple gameplay logic from Roblox Instance hierarchy.** A damage system
  should not depend on knowing that the health bar is inside
  `PlayerGui.HUD.HealthFrame`. Separate the data (Humanoid.Health) from the
  display (UI module subscribes to a signal).

All new game systems route through the **gameplay-architect** before
implementation begins.

---

## 10. Asset & content standards (the polygon/part budget)

Assets that look fine in Studio can destroy mobile frame rate in production.
Every asset decision is also a performance decision.

**Hard rules / budgets (tune per project in `preferences.md`):**

- **Part count:** total Workspace Part/MeshPart/SpecialMesh count should be
  reviewed before any new map area ships. Set a per-game budget in
  `preferences.md`. Parts that are never visible to players must be anchored,
  `CanCollide false`, and `CastShadow false` at minimum — ideally removed.
- **Triangle budget:** individual character meshes ≤ 5 000 tris; environment
  hero props ≤ 10 000 tris; background/filler props ≤ 2 000 tris. These are
  defaults — override in `preferences.md` for your genre.
- **Texture resolution:** UI textures power-of-two, ≤ 1024×1024 for most assets.
  No 4K textures on in-world objects visible only at distance. Use `SurfaceAppearance`
  and LOD where supported.
- **Streaming:** `Workspace.StreamingEnabled = true` for any open-world or
  large-map experience. Set `StreamingMinRadius` and `StreamingTargetRadius`
  appropriate to the map scale. Never assume a part exists on the client if
  streaming is on.
- **Audio:** Sound instances must be destroyed or pooled when done — do not
  leave `Sound` instances parented to the Workspace or a dying Part. Master
  volume controlled through `SoundService`; individual sounds have `Volume ≤ 0.8`
  by default to allow headroom. No sounds that auto-play on the server and
  replicate unnecessarily.
- **Particles:** `ParticleEmitter.Enabled = false` when not in use. Particle
  systems with `Rate > 50` require **performance-watcher** sign-off.
- **Animations:** `AnimationTrack:Stop()` and `:Destroy()` when done. Do not
  accumulate playing `AnimationTrack` references on a character that is being
  reused.
- **Unions:** minimize use of CSG Unions in performance-critical areas; prefer
  MeshParts baked in an external tool.

All new map areas and asset pipelines route through the **world-architect**.

---

## 11. Anti-cheat & abuse prevention (server-side sanity layer)

§1 covers remote validation. This section covers the second layer:
detecting and responding to cheating behaviour that passes the basic type/range
validation.

**Hard rules:**

- **Position sanity checking.** If your game cares about where a player is
  (obby completion, zone triggers, capture-the-flag), the server must confirm
  the position is reachable — not just trust the client's character position.
  Use server-side magnitude checks between last-known position and claimed
  position, with a generous-but-bounded threshold to account for latency.
- **Speed sanity checking.** If a character travels an impossible distance in
  one server tick, flag it. The threshold is `character WalkSpeed × elapsed time
  × latency_multiplier`. Exceeding it triggers a warning; repeated violations
  trigger a kick.
- **Action rate sanity checking.** Beyond per-remote rate limits (§1), track
  action rates across remotes. A player firing 10 "use item" remotes/second
  across different items is still cheating even if each individual remote has
  its own cooldown.
- **Kick is a last resort, not a first response.** Prefer: warn (log the
  incident server-side), then throttle (stop processing that remote for the
  player), then kick. Bans require human review — no agent-automated permanent
  bans.
- **Log, don't just kick.** Every exploit detection event must be logged
  (player UserId, action, detected value, threshold, timestamp). This log is
  the evidence base for human review.
- **No client-side anti-cheat logic.** An exploiter can disable it. Client-side
  checks are cosmetic; the server is the authority.

All anti-cheat systems route through the **exploit-reviewer** for design
review and the **anti-cheat-specialist** for implementation review.

---

## 12. UI/UX & accessibility standards

The Roblox audience plays across vastly different screen sizes: 1080p PC,
iPad, small Android phones. UI must work on all of them.

**Hard rules:**

- **Scale, not pixel offsets.** All `UISizeConstraint`, `UIPadding`, and
  `UIGridLayout` values use `Scale` (0–1) or `Offset` only where truly needed
  (e.g. minimum touch target sizes). Never design a UI that only works at one
  resolution.
- **Touch targets ≥ 44 × 44 pixels** in absolute terms on mobile. Buttons
  smaller than this are inaccessible. Use `UISizeConstraint.MinSize` to enforce.
- **Safe area insets.** On mobile, account for the Roblox top bar and bottom
  safe area. Use `GuiService:GetGuiInset()` and anchor UI away from the edges
  accordingly.
- **Portrait and landscape.** If the game supports both orientations, every
  screen must be tested in both. Use `workspace.CurrentCamera.ViewportSize`
  to respond to orientation changes; do not hardcode portrait-only layouts.
- **Colour contrast.** Text on background must meet at minimum 3:1 contrast
  ratio (AA Large). White text on light backgrounds and black text on dark
  backgrounds are instant failures.
- **No inaccessible information.** Do not convey information through colour
  alone (e.g. "red = danger, green = safe" with no other indicator).
- **Loading states.** Every async operation the player waits for (data loading,
  teleport, match finding) must have a visible loading indicator. Blank screens
  with no feedback are a UX failure.
- **Error states.** If data fails to load, show a human-readable message and
  a retry option — not a silent broken UI.

All UI routes through the **ui-specialist** before shipping.

---

## 13. Character, physics & humanoid

Character code is some of the most footgun-dense in Roblox. Humanoid events
fire on both server and client; physics ownership shifts; ragdolls break
animations; re-spawns leak connections.

**Hard rules:**

- **`CharacterAdded` connections must be cleaned up.** If you connect to
  `CharacterAdded` you must also handle disconnect on `CharacterRemoving` or
  player leave. A connection per spawn that is never disconnected will climb
  indefinitely.
- **`Humanoid.Died` fires on both sides** — do not duplicate reward logic by
  triggering it on the client and the server. Death rewards and consequences are
  server-side only.
- **Never set `Humanoid.WalkSpeed` or `Humanoid.JumpPower` on the client** for
  persistent changes. Exploiters can call this themselves. Set these
  server-side and replicate.
- **Network ownership.** The server auto-assigns network ownership of character
  parts to the owning player. Do not call `SetNetworkOwner` on character parts
  without understanding the replication implications. For non-character physics
  (dropped items, vehicles), explicitly set and log ownership decisions.
- **Ragdoll patterns.** Ragdolls require disabling the Humanoid's default
  animation and applying Motor6D constraints. Use a tested community pattern
  (e.g. `RagdollModule`). Hand-rolled ragdoll code that breaks animations on
  revival fails the verifier.
- **R6 vs R15 vs Rthro.** Decide per-project and document in `preferences.md`.
  Animation rigs differ; a system designed for R15 will break on R6 servers
  unless explicitly handled.
- **Custom physics constraints** (springs, hinges, ropes) must be benchmarked
  on the target device tier before shipping. Physics constraints are expensive
  at scale.

Character and physics systems route through the **character-specialist**.

---

## 14. Multi-place & universe architecture

Large games often split across multiple places (lobby, game server, minigames,
hub worlds). This introduces coordination complexity that must be designed
upfront, not bolted on.

**Hard rules:**

- **`TeleportService` is unreliable.** Teleports can fail. Always wrap in
  `pcall`, retry with backoff, and show the player a clear message if teleport
  repeatedly fails. Never fire-and-forget.
- **Data must be saved before teleport.** Flush the player's profile before
  calling `TeleportService:TeleportAsync`. Use `TeleportService:SetTeleportGui`
  to show a saving indicator. Unsaved data on teleport = silent data loss.
- **Cross-place data via `TeleportData` is untrusted.** Data passed through
  `GetLocalPlayerTeleportData()` on the destination arrives on the **client** —
  it is exploitable. Use it only for cosmetic hints (which lobby they came from);
  never for anything the server relies on. Authoritative cross-place data lives
  in DataStore, not teleport payload.
- **`MessagingService` for cross-server communication** has strict rate limits
  (180 messages/minute per topic, 1 KB per message). Design for these limits;
  do not assume real-time cross-server messaging at high frequency.
- **Universe-level DataStore keys** must be namespaced clearly to avoid
  collision between places. Document the key schema in `decisions.md`.
- **Place architecture is a human gate.** The decision to split a game into
  multiple places, or to merge places, has DataStore, teleport, and moderation
  implications. Agents implement the decided architecture; they do not choose it.

Multi-place work routes through the **world-architect** for structure and
the **datastore-specialist** for any cross-place persistence.

---

## 15. Human gates (always — no agent decides these)

*(Expanded from framework-only version to include game decisions)*

**Platform & publishing:**
- Place publish to the **public** / production universe
- Anything that changes the experience's **age/maturity rating**
- Enabling third-party HTTP, third-party teleports, or external data egress

**Monetization & compliance:**
- Randomized paid items (loot/odds) design, disclosure, and pricing
- Pricing changes for Game Passes / Developer Products
- Any in-game economy rebalance that affects existing player holdings

**Data:**
- A DataStore **schema migration** running against live player data
- Wiping, resetting, or bulk-mutating live player data
- Anything irreversible against the live universe

**Architecture:**
- Decision to split game into multiple places or merge existing places
- Adoption of a new framework (Knit, Matter, Flamework, etc.)
- R6 vs R15 vs Rthro rig decision per project

**Game design:**
- Core game loop concept and genre decisions
- Monetization model (cosmetic-only vs pay-to-win spectrum)
- Maturity-rating-affecting content decisions
- Whether to use a particular anti-cheat mechanism that could false-positive

**Enforcement:**
- Permanent or extended player bans (agents flag; human decides)
- Any bulk action against a group of players

---

## 16. Lighting & visual atmosphere (the #1 visual quality lever)

Lighting is the single biggest differentiator between average and
exceptional-looking Roblox games. It must be designed, not defaulted.

**Hard rules:**

- **Choose a lighting technology explicitly and document it in `preferences.md`.**
  Options: `Future` (best quality, highest GPU cost), `ShadowMap` (good balance),
  `Compatibility` (legacy, avoid for new games), `Legacy` (never use).
  Default to `ShadowMap`; upgrade to `Future` only after mobile performance
  is verified. This decision is made before any world-building begins.
- **`Atmosphere` object is mandatory for outdoor worlds.** Set `Density`,
  `Offset`, `Color`, `Decay`, `Glare`, and `Haze` intentionally. Default
  Atmosphere values look flat; tuned values create depth, distance, and
  mood. Fog from the old `Lighting.FogStart`/`FogEnd` properties is
  deprecated — use `Atmosphere`.
- **`Sky` (Skybox) must match the game's visual identity.** A custom sky
  immediately elevates visual quality. `Sky.CelestialBodiesShown`,
  `MoonAngularSize`, `StarCount`, and `SunAngularSize` are tunable.
  Document the sky choice in `preferences.md`.
- **Post-processing effects are additive cost — use intentionally.**
  `ColorCorrectionEffect` (always — sets the colour grade), `BloomEffect`
  (glow/HDR feel), `SunRaysEffect` (volumetric light), `DepthOfFieldEffect`
  (cinematic blur — expensive), `BlurEffect` (UI overlay blur — targeted use).
  Maximum 3–4 active effects on mobile targets; benchmark before shipping.
- **`SurfaceAppearance` for PBR materials on hero assets.** `ColorMap`,
  `NormalMap`, `RoughnessMap`, `MetalnessMap` transform plain parts into
  physically realistic surfaces. Required on any asset the player focuses on
  (character, main props, interactive objects). Background filler parts use
  standard materials only.
- **`Lighting.Ambient` and `Lighting.OutdoorAmbient` set the mood.**
  Pure-black ambient = harsh; pure-white = flat. Colour-tinted ambient (cool
  blue for night, warm orange for sunset) reads as intentional art direction.
  Document the target palette in `preferences.md`.
- **`Lighting.ClockTime` and `Lighting.GeographicLatitude`** control sun
  angle. If the game has a fixed time of day, lock `ClockTime`; do not leave
  it at the default noon.
- **Shadow casting is expensive at scale.** Every Part has `CastShadow`
  enabled by default. For static environment parts that never move, evaluate
  turning `CastShadow = false` on parts that don't meaningfully contribute
  to ground shadows. The performance-watcher reviews shadow budgets.
- **`RenderFidelity`.** MeshParts and SpecialMeshes default to `Automatic`.
  Set `Precise` for hero character meshes and close-up props; `Disabled`
  for distant background props.

All lighting work routes through the **lighting-specialist**.

---

## 17. Terrain & environment design

Terrain is the foundation of world visual quality. A flat baseplate with
placed parts never looks as good as sculpted terrain, even with identical assets.

**Hard rules:**

- **`Workspace.Terrain` is the primary ground surface** for outdoor worlds.
  Smooth terrain (sculpted, painted with Roblox materials) outperforms a flat
  part grid visually at almost no extra rendering cost. Use `Terrain` for
  ground, water bodies, and large natural formations; use Parts/Meshes for
  man-made structures.
- **Terrain materials must be chosen for visual coherence.** Roblox terrain
  materials (Grass, Ground, Rock, Sand, Snow, Water, Mud, Ice, Salt, etc.)
  have distinct colour and normal properties. Set `Terrain.WaterColor`,
  `WaterReflectance`, `WaterTransparency`, and `WaterWaveSize` intentionally —
  defaults look poor. Document the terrain palette in `preferences.md`.
- **Biome identity requires 3+ distinct visual signals.** A biome is not
  defined by one thing. A forest biome needs: terrain material (Grass/Mud),
  foliage (trees/bushes as MeshParts or UnionOperations), Atmosphere tuning
  (green tint, higher density), ambient lighting (cool-green), and consistent
  prop language. All 5 must align for the biome to read clearly.
- **Height variation is mandatory.** Flat terrain looks empty. Every outdoor
  area must have planned elevation: hills, valleys, plateaus, cliffs. Even
  gentle undulation (2–5 studs) dramatically improves perceived quality.
  Flat terrain at any scale is an automatic world-architect revision request.
- **Scripted terrain generation is preferred over hand-painting for large
  areas.** Use `Terrain:FillBlock()`, `FillCylinder()`, `FillBall()` for
  programmatic base terrain; hand-paint detail areas. Document the generation
  seed and parameters in `decisions.md` so the world is reproducible.
- **Water requires performance review.** `WaterWaveSize > 0.5` and
  `WaterWaveSpeed > 10` are expensive on mobile. Benchmark before shipping.
  For decorative water (ponds), consider using a flat semi-transparent Part
  with a SurfaceAppearance water normal map as a cheaper alternative.
- **Occlusion and draw distance.** For large worlds, use `StreamingEnabled`
  (see §10). Place large opaque structures strategically to occlude distant
  geometry. Design sight-lines so players rarely see the full extent of the
  map from one point.
- **The "grey-box first" rule.** Build the map layout in grey (default
  material, no colour) before applying materials, props, or lighting. The
  layout must read clearly in grey; if it doesn't, decoration won't fix it.

All terrain and world-building work routes through the **terrain-specialist**
and **world-architect**.

---

## 18. Camera systems & cinematics

The camera is the player's eye. A custom camera system elevates every game;
a poorly configured camera makes a great game feel bad.

**Hard rules:**

- **Camera manipulation is client-only.** `workspace.CurrentCamera` does not
  exist on the server. All camera scripts live in `StarterPlayerScripts` or
  `StarterCharacterScripts`. Never reference `CurrentCamera` in a server
  script.
- **Always set `workspace.CurrentCamera.CameraType`** explicitly. Options:
  `Enum.CameraType.Custom` (Roblox default follow), `Scriptable` (full custom
  control), `Follow`, `Fixed`, `Attach`, `Track`, `Watch`. Defaulting to
  `Custom` is acceptable for basic games; declare it intentionally.
- **`Scriptable` camera requires a `RenderStepped` update loop.** Set
  `Camera.CFrame` every frame; never set it once and assume it holds.
  Disconnect the loop when the camera returns to non-scriptable mode.
- **Cinematic sequences use `TweenService` for smooth camera movement.**
  Do not set `CFrame` in discrete steps — it looks janky. Tween between
  `CFrame` keyframes with `Enum.EasingStyle.Sine` or `Quad` for natural
  motion. For complex paths, use a Bezier curve utility.
- **Camera shake is a client-side effect only.** Shake is applied as a
  `CFrame` offset on `RenderStepped`; never replicated. Amplitude and
  frequency must be bounded — sustained high-amplitude shake causes motion
  sickness. Provide an in-game accessibility toggle to disable camera shake.
- **Field of view (FOV) must be intentional.** Default is 70°. Widen for
  racing/speed games (80–90°); narrow for shooter aiming (50–60°). Do not
  change FOV without documenting the reason in `preferences.md`.
  FOV changes that affect gameplay (aim zoom) are server-acknowledged
  (the server doesn't trust client FOV for hit detection purposes).
- **Depth of field is expensive.** `DepthOfFieldEffect` impacts GPU on all
  devices. Use for cutscenes and UI moments, not as a persistent gameplay
  effect. Disable during active gameplay on mobile targets.
- **Accessibility.** Always offer a camera sensitivity setting. If the game
  uses `UserInputService` for mouse/touch camera rotation, clamp rotation
  speed and allow the player to reduce it. Do not hard-lock the camera in
  ways that cause motion sickness.

All camera systems route through the **camera-specialist**.

---

## 19. NPC, pathfinding & AI

NPCs are the life of a world. Poorly implemented NPCs (rubber-banding,
stuttering, walking through walls) actively damage immersion.

**Hard rules:**

- **`PathfindingService` for all navigating NPCs.** Hardcoded waypoint arrays
  are brittle and break when the map changes. `PathfindingService:CreatePath()`
  and `:ComputeAsync()` generate navmesh-aware paths. Prefer community packages
  (`SimplePath`, `PathfindingPlus`) over hand-rolling the retry/recalculate loop.
- **Paths must be recomputed when blocked.** A path computed at time T is stale
  by T+2s in a dynamic world. Set a recalculation interval appropriate to NPC
  speed (fast NPCs need faster recalculation). Handle `NoPath` status gracefully —
  NPCs must not freeze or error on path failure.
- **NPC state machines, not flag soup.** Every NPC with more than two behaviours
  (idle/walk) requires an explicit state machine: `Idle → Patrol → Chase →
  Attack → Flee` etc. Document the states in `docs/npcs.md`.
- **Server-side NPC logic; client-side presentation only.** NPC positions are
  server-authoritative. Smooth movement on the client uses `TweenService` or
  `AlignPosition` to interpolate toward the server position — do not run NPC
  pathfinding on the client.
- **NPC lifecycle management.** Every NPC must have a creation and destruction
  path. Connections made on spawn (character events, heartbeat loops) must be
  disconnected on NPC removal. Use Trove/Janitor for NPC connection cleanup.
  A leaked NPC heartbeat connection per death-respawn cycle crashes servers
  within minutes.
- **Dialogue is server-acknowledged.** Dialogue triggers (proximity prompts,
  click detectors) fire a remote that the server validates (player is in range,
  NPC is in the correct state). The client receives the dialogue data and
  displays it — it does not trust its own range check.
- **NPC density has a performance ceiling.** Benchmark with the max concurrent
  NPC count you plan to support. Each NPC with an active pathfinding loop
  costs ~0.1–0.5ms of server heartbeat. Document the max NPC count in
  `preferences.md`.
- **Humanoid-based NPCs vs custom NPCs.** For simple NPCs, `Humanoid` is
  fine. For large numbers of non-player entities (projectiles, swarm enemies),
  consider non-Humanoid approaches (plain Parts with `AlignPosition`/`AlignOrientation`)
  — Humanoid is expensive per-instance.

All NPC and pathfinding work routes through the **npc-specialist**.

---

## 20. Animation quality & TweenService

Animation polish is the difference between a game that feels rough and one that
feels alive. Every transition, every idle, every reaction is an animation decision.

**Hard rules:**

- **`TweenService` for all smooth value transitions.** Do not lerp manually in
  a loop when TweenService exists. Use it for: Part CFrame, size, color,
  transparency; UI element position, size, transparency, color; any numeric
  value that changes over time. Manual lerp loops are only acceptable for
  frame-perfect physics integrations.
- **Easing styles must be intentional.** `Linear` = mechanical/robotic.
  `Sine`/`Quad` = natural movement. `Back` = overshoot/bounce (UI buttons).
  `Elastic`/`Bounce` = playful (casual games). Document the project's easing
  vocabulary in `preferences.md` — do not mix styles randomly.
- **`AnimationTrack` weight blending for layered animations.** Use
  `AnimationTrack:AdjustWeight()` to blend additive animations (breathing,
  idle sway, aim offset) over base locomotion. A character with only one
  active animation at a time looks stiff. At minimum: base locomotion +
  upper-body reaction.
- **`AnimationTrack.Speed` for state-responsive animation.** Slow a walk
  animation when the character is injured; speed up an attack animation with
  a buff. Changing speed is cheaper than swapping tracks.
- **Keyframe events for game logic.** Use `AnimationTrack:GetMarkerReachedSignal()`
  to fire game events at specific animation frames (footstep sounds, hitbox
  activation, VFX spawn). Never use `task.wait(0.3)` to approximate animation
  timing — it desyncs with variable playback speed.
- **AnimationTrack cleanup is mandatory.** `:Stop()` before `:Destroy()`.
  Tracks left playing on a destroyed character accumulate references. Use
  `Animator:GetPlayingAnimationTracks()` to audit and stop all tracks before
  character cleanup.
- **Idle animations must loop seamlessly.** Idle is the animation players
  see 60–70% of the time. A visually seamless idle loop (no pop at the end)
  is non-negotiable. Test loop points in Studio's Animation Editor before
  committing.
- **Anticipation and follow-through.** High-quality animations have
  anticipation (wind-up before a jump), the main action (the jump), and
  follow-through (landing weight). Characters without anticipation and
  follow-through feel weightless. Flag to the human animator — agents can
  identify the absence; they cannot create the animation.
- **TweenService connections must be cancelled when no longer needed.**
  Store `TweenBase` references and call `:Cancel()` before starting a new
  tween on the same object; call `:Destroy()` when done. Abandoned tweens
  continue running and conflict with new ones.

All animation and tween work routes through the **animation-specialist**.

---

## 21. Spatial audio & sound design

Audio is felt before it is consciously heard. Good spatial audio makes a world
feel real; bad audio breaks immersion regardless of visual quality.

**Hard rules:**

- **Every Sound must have a defined cleanup path.** Sounds parented to Parts,
  Characters, or temporary objects must be destroyed when the parent is
  destroyed. Use Trove/Janitor to track Sound instances alongside their
  parent's lifecycle. A Sound parented to a destroyed Part does not
  automatically stop — it leaks.
- **Positional audio for all world-attached sounds.** Sounds that exist in 3D
  space (footsteps, ambient machines, NPCs, explosions) must be parented to
  the Part or Attachment they belong to, not to `SoundService` or
  `ReplicatedStorage`. `RollOffMode` should be `Linear` (default) or
  `LinearSquare` depending on the desired falloff curve; document the choice.
- **`SoundService` for non-positional audio only.** Music, UI sounds, and
  global effects belong in `SoundService` or a `SoundGroup` parented to it.
  World-attached sounds belong in the world.
- **`SoundGroup` hierarchy for mix control.**
  ```
  SoundService
    ├─ Music      (SoundGroup, Volume 0.6)
    ├─ SFX        (SoundGroup, Volume 1.0)
    │   ├─ Combat
    │   ├─ Footsteps
    │   └─ Ambient
    └─ UI         (SoundGroup, Volume 0.8)
  ```
  Every sound belongs to a group. Group volumes are the mix; individual
  sound volumes are relative to the group. Document the hierarchy in
  `preferences.md`.
- **Volume ceiling: individual sounds ≤ 0.8** to prevent clipping when
  multiple sounds play simultaneously. Let the SoundGroup master volume
  control perceived loudness.
- **Dynamic music crossfade via `TweenService`.** Fade out the current track
  (tween Volume to 0, then stop) before playing the next (start, tween
  Volume from 0 to target). Instantaneous track switches sound amateurish.
  Crossfade duration: 1–3 seconds for mood transitions, 0.2–0.5 seconds
  for action-state changes.
- **Ambient audio layers the world.** A forest without wind, insects, and
  distant birds is a silent 3D model, not a world. Plan at minimum 2–3
  ambient sound layers per biome. Ambient sounds loop seamlessly and play
  from Attachments placed in the terrain, not from a single source.
- **`Sound.MaxDistance` must be set.** Default `MaxDistance` is 10000 studs —
  sounds bleed across the entire map. Set per-sound based on its real-world
  source: footsteps (30–50 studs), ambient machinery (100–200 studs),
  explosions (500–1000 studs).
- **Footstep sounds respond to terrain material.** Use
  `Workspace:FindPartOnRay()` or `RaycastResult.Material` below the character
  to detect the surface, then play the matching footstep bank (Grass, Stone,
  Wood, Metal). A single footstep sound for all surfaces is an automatic
  polish failure.
- **No sounds playing on the server that replicate unnecessarily.** Server-side
  sounds replicate to all clients in range. For client-specific sounds (UI
  feedback, local footsteps), play them in a LocalScript only.

All audio work routes through the **vfx-audio-specialist** (sound lifecycle,
cleanup, and mixing) in collaboration with the **lighting-specialist** for
atmospheric audio-visual coherence.

---

*Not legal/policy advice. Roblox's Terms of Use, Community Standards, and
monetization policies change; verify current policy in the Creator Hub before
relying on any rule here for a public launch.*
