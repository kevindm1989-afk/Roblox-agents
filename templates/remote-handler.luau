--!strict
--[[
  <RemoteName>Handler  (SERVER)
  Contract:  docs/remotes.md → <RemoteName>
  Direction: Client → Server (RemoteEvent)

  THE GOLDEN RULE (constraints §1): the client is untrusted. It may REQUEST; the
  server DECIDES and replicates the result. Every layer below must pass before any
  business logic runs. The exploit-reviewer audits this file against the contract.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- Tunables come from Config, never inlined (constraints §9).
local Config = require(ReplicatedStorage.Shared.Config)

local remote: RemoteEvent = ReplicatedStorage.Shared.Remotes.ExampleRemote

-- Per-player rate-limit / cooldown state. Cleaned up on player leave.
local lastFiredAt: { [Player]: number } = {}

Players.PlayerRemoving:Connect(function(player: Player)
  lastFiredAt[player] = nil
end)

-- Business logic. Pure-ish; receives only validated, server-trusted inputs.
local function applyAction(player: Player, amount: number): ()
  -- ... server-authoritative state change here ...
  local _ = player
  local _ = amount
end

remote.OnServerEvent:Connect(function(player: Player, amount: unknown)
  -- 1. TYPE GUARD — reject anything that isn't the expected type.
  if typeof(amount) ~= "number" then
    return
  end

  -- 2. RANGE GUARD — reject out-of-range / non-finite values.
  if amount ~= amount or amount < Config.Action.MinAmount or amount > Config.Action.MaxAmount then
    return
  end

  -- 3. OWNERSHIP / REACHABILITY — confirm the player may act on this target.
  --    (e.g. they own the item, are in range of the object, are alive, etc.)
  --    if not playerOwns(player, target) then return end

  -- 4. RATE LIMIT / COOLDOWN — reject calls that arrive too fast.
  local now = os.clock()
  local last = lastFiredAt[player]
  if last ~= nil and (now - last) < Config.Action.Cooldown then
    return
  end
  lastFiredAt[player] = now

  -- 5. BUSINESS LOGIC — only now, with validated inputs the server trusts.
  applyAction(player, amount)
end)
