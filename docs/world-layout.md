# World layout

> **Owned by the terrain-specialist + world-architect.** Grey-box layout and
> planned height variation must be documented here before sculpting
> (constraints §17).

## Grey-box layout
_Top-down sketch or description. The layout must read clearly in grey before any
material/prop/lighting work._

```
[ describe zones, sight-lines, key landmarks, player flow ]
```

## Planned height variation
_Hills, valleys, plateaus, cliffs. Even gentle undulation (2–5 studs). Flat
terrain is rejected._

## Biomes
_For each biome, confirm all 5 identity signals align:_

| Biome | Terrain material | Foliage/props | Atmosphere | Ambient lighting | Prop language |
|---|---|---|---|---|---|
| _Example: Forest_ | Grass/Mud | trees, bushes | green tint, higher density | cool-green | rustic |

## Terrain generation (reproducibility)
_Seed, method (FillBlock/FillCylinder/FillBall), dimensions — recorded in
`decisions.md` so the world can be regenerated._

## Streaming
_StreamingEnabled decision + radii (also in `preferences.md`)._
