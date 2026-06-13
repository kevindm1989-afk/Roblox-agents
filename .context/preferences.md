# Preferences — project-tunable settings

> Start with these defaults. Edit to match your specific game. Agents READ this
> file to know your budgets and choices; they do not silently change it (the
> memory-curator may *propose* changes via PR, never auto-apply).

---

## Framework & libraries

| Choice | Default | Notes |
|---|---|---|
| Framework | **none** (plain modules + a small Signal lib) | Knit / Matter / Flamework adoption is a **human gate** (constraints §15). |
| Persistence | **ProfileStore** (successor to ProfileService) | Hand-rolled DataStore requires justification in `decisions.md`. |
| Test runner | **TestEZ** | Jest-Lua is the alternative; pick one, document here. |
| Lifecycle/cleanup | **Trove** (`osyrisrblx/trove`) | Every connection-owning object holds a Trove. |
| Async | **Promise** (`evaera/promise`) | For multi-step async with error propagation. |

## Character rig

| Choice | Default | Notes |
|---|---|---|
| Rig | **R15** | R6 vs R15 vs Rthro is a **human gate** (constraints §13/§15). |

---

## Performance budgets (mobile is the floor)

| Budget | Default | Override per genre |
|---|---|---|
| Target FPS (mid-tier mobile) | **60** | |
| Server heartbeat headroom | step well under **16 ms** | |
| Workspace Part/MeshPart count (per loaded area) | **≤ 12 000** | open-world tighter |
| Character mesh tris | **≤ 5 000** | |
| Hero prop tris | **≤ 10 000** | |
| Background/filler prop tris | **≤ 2 000** | |
| UI texture size | **≤ 1024×1024**, power-of-two | |
| Max concurrent pathfinding NPCs | **≤ 20** | benchmark before raising |
| Particle `Rate` requiring sign-off | **> 50** | performance-watcher approves |
| Individual sound `Volume` ceiling | **≤ 0.8** | mix via SoundGroup |

---

## Streaming

| Setting | Default | Notes |
|---|---|---|
| `StreamingEnabled` | **true** for any large/open map; false for single-room | Decision documented here before map work (constraints §10/§14). |
| `StreamingMinRadius` | **64** studs | tune to map scale |
| `StreamingTargetRadius` | **256** studs | tune to map scale |

---

## Lighting (constraints §16)

| Setting | Default | Notes |
|---|---|---|
| Lighting technology | **ShadowMap** | Upgrade to `Future` only after mobile perf verified. Locked before world-building. |
| `Atmosphere` | **present + tuned** for outdoor | never Roblox defaults |
| `ColorCorrectionEffect` | **always present** | even neutral values are an explicit decision |
| Max active post-processing effects (mobile) | **3–4** | benchmark before shipping |
| `Lighting.Ambient` | cool-tinted, not pure black/white | document palette below |
| `Lighting.OutdoorAmbient` | matched to time-of-day | |
| `ClockTime` | **locked** if fixed time-of-day | don't leave at default noon |

**Target palette:** *(fill in per project — e.g. "dusk: warm orange key, cool blue shadows")*

---

## Terrain (constraints §17)

| Setting | Default | Notes |
|---|---|---|
| Primary ground | **Workspace.Terrain** for outdoor | grey-box first |
| Min height variation | **2–5 studs** undulation minimum | flat terrain rejected |
| `WaterWaveSize` | **≤ 0.5** | higher needs perf review |
| `WaterWaveSpeed` | **≤ 10** | higher needs perf review |
| Terrain palette | *(fill in per project)* | |

---

## Camera (constraints §18)

| Setting | Default | Notes |
|---|---|---|
| Default `CameraType` | **Custom** | declare explicitly per game |
| FOV | **70°** | racing 80–90; shooter aim 50–60; document rationale |
| Camera shake | **off by default + accessibility toggle** | |
| `DepthOfFieldEffect` in gameplay (mobile) | **disabled** | cutscenes/UI only |

---

## Animation & easing vocabulary (constraints §20)

| Use | Easing |
|---|---|
| Natural movement | **Sine / Quad** |
| UI button press | **Back** (slight overshoot) |
| Playful/casual emphasis | **Elastic / Bounce** (sparingly) |
| Mechanical/linear motion | **Linear** (only when intentional) |

Music crossfade: **1–3 s** mood transitions, **0.2–0.5 s** action-state changes.

---

## Audio mix (constraints §21)

```
SoundService
  ├─ Music      (SoundGroup, Volume 0.6)
  ├─ SFX        (SoundGroup, Volume 1.0)
  │   ├─ Combat
  │   ├─ Footsteps
  │   └─ Ambient
  └─ UI         (SoundGroup, Volume 0.8)
```

| Sound type | `MaxDistance` |
|---|---|
| Footsteps | 30–50 studs |
| Ambient machinery | 100–200 studs |
| Explosions | 500–1000 studs |
