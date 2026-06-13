--!strict
--[[
  Config — the single home for tuneable game values (constraints §9).

  Balance changes are config changes, not code changes. Never inline a gameplay
  number in logic; add it here, typed and named. Systems read from Config; they
  do not hardcode.

  This is a seed with example shapes. Replace the fields with your game's real
  tunables as systems are designed by the gameplay-architect.
]]

local Config = {
  Action = {
    -- Bounds and pacing for the example remote handler template.
    MinAmount = 1,
    MaxAmount = 100,
    Cooldown = 0.25, -- seconds between accepted calls per player
  },
}

return Config
