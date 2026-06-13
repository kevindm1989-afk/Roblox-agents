--!strict
--[[
  <ServiceName>  (SERVER singleton)
  Purpose:   <the system this service owns>

  Plain singleton-module pattern (default — no framework adopted; framework
  adoption is a human gate, constraints §15). If Knit is later adopted, replace
  this shell with a Knit.CreateService definition keeping the same public surface.

  Lifecycle: :Init() wires dependencies (no yielding); :Start() begins runtime
  work. The orchestrating bootstrap calls Init on all services, then Start on all.
  Every connection is owned by a Trove and released in :Destroy().
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Trove = require(ReplicatedStorage.Packages.Trove)

local Service = {}
Service.__index = Service

export type Service = typeof(setmetatable(
  {} :: {
    _trove: any,
    _started: boolean,
  },
  Service
))

function Service.new(): Service
  local self = setmetatable({
    _trove = Trove.new(),
    _started = false,
  }, Service)
  return self
end

-- Wire dependencies and connect signals. MUST NOT yield.
function Service.init(self: Service): ()
  -- self._trove:Connect(someSignal, function() ... end)
end

-- Begin runtime work (loops, timers). Safe to yield here.
function Service.start(self: Service): ()
  if self._started then
    return
  end
  self._started = true
end

-- Release every connection/task this service owns.
function Service.destroy(self: Service): ()
  self._trove:Destroy()
  self._started = false
end

return Service
