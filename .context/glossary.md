# Glossary — Roblox & toolchain terms

> Shared vocabulary so every agent and human means the same thing. Roblox-specific
> terms first, then the toolchain.

## Roblox engine

- **RemoteEvent** — One-way message between client and server (fire-and-forget).
  `:FireServer()` / `:FireClient()` / `:FireAllClients()`; handled via
  `.OnServerEvent` / `.OnClientEvent`. The primary client↔server channel.
- **RemoteFunction** — Request/response across the network boundary. The invoked
  side yields until it returns. `OnServerInvoke` (client calls server) is
  acceptable if bounded and non-yielding; `OnClientInvoke` (server calls client)
  is a DoS/exploit vector — avoid.
- **ModuleScript** — A script that `return`s a value (usually a table). Loaded
  with `require()`. The unit of code reuse; not auto-executed.
- **BindableEvent / BindableFunction** — Same-context (server-only or client-only)
  signalling. No network crossing. Used for in-process decoupling.
- **ReplicatedStorage** — Container replicated to both server and clients. Home
  for shared modules, Remotes, and assets both sides need. In this repo:
  `src/shared` → `ReplicatedStorage.Shared`.
- **ServerScriptService** — Server-only container; not replicated to clients.
  Server logic lives here. In this repo: `src/server`.
- **StarterPlayerScripts** — LocalScripts copied into each player's
  `PlayerScripts` on join. Client logic lives here. In this repo: `src/client`.
- **StarterCharacterScripts** — Scripts copied into the character model on each
  spawn. Per-character client logic.
- **Workspace.Terrain** — The smooth voxel terrain system; sculpted/painted
  ground, water, and natural formations. Cheaper visually than part grids.
- **StreamingEnabled** — Per-place setting that streams Workspace content to
  clients by relevance instead of all at once. Parts may not exist on the client
  if streaming is on.
- **Humanoid** — The component that makes a model a character: health, walk
  speed, states, `Died`/`HealthChanged` events. Expensive per-instance.
- **Network ownership** — Which machine simulates a part's physics. Characters
  are owned by their player by default; `SetNetworkOwner` reassigns it.
- **SurfaceAppearance** — PBR material override on a MeshPart (ColorMap,
  NormalMap, RoughnessMap, MetalnessMap). Turns plain parts physically realistic.
- **Atmosphere** — Lighting child that creates depth/haze/mood; replaces the
  deprecated FogStart/FogEnd. Mandatory + tuned for outdoor worlds.
- **PathfindingService** — Navmesh-aware path computation
  (`CreatePath`/`ComputeAsync`). Used for all navigating NPCs.
- **TweenService** — Interpolates properties over time with easing styles. The
  standard for smooth value/CFrame/UI transitions and cinematic camera moves.
- **MarketplaceService** — Game Pass (permanent) and Developer Product
  (consumable) purchases. `ProcessReceipt` grants Developer Products and must be
  idempotent.
- **TextService:FilterStringAsync** — Mandatory filtering for any user text shown
  to other players. Returns a `TextFilterResult` re-filtered per recipient.
- **ProfileService / ProfileStore** — Community persistence libraries providing
  session locking, autosave, and BindToClose handling over DataStoreService.
  ProfileStore is the maintained successor.
- **Session lock** — A guarantee that one player's profile is writable by only
  one server at a time, preventing data loss on fast rejoin/teleport/migration.
- **BindToClose** — `game:BindToClose(fn)` runs on server shutdown; used to
  flush dirty profiles before the server dies, with a bounded wait.
- **TeleportData** — Payload passed through `TeleportService`. Arrives on the
  *client* at the destination — untrusted; cosmetic hints only.

## Toolchain

- **Rojo** — Syncs filesystem `src/` ↔ Studio per `default.project.json`. The
  canonical source lives on disk, not in `.rbxl`.
- **Wally** — Package manager. `wally.toml` declares deps, `wally.lock` pins
  them, `Packages/` holds installed output (git-ignored).
- **Lune** — Standalone Luau runtime for headless scripts/tests in CI without
  opening Studio.
- **StyLua** — Opinionated Luau formatter (`stylua.toml`).
- **Selene** — Luau linter with a Roblox standard library (`selene.toml`).
- **luau-lsp / luau-analyze** — Static type analysis against generated Roblox
  API types.
- **Foreman / Aftman / Rokit** — Toolchain managers that install pinned versions
  of the above (Rojo, Wally, StyLua, Selene) per project.
