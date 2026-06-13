--!strict
--[[
  <ModuleName>
  Purpose:   <one line — what this module is responsible for>
  Owner:     <agent/system that owns it>
  Side effects: <none / lists connections / spawns tasks>

  Standard ModuleScript: strict typing, a typed public interface, and a single
  return table at the bottom. No magic numbers — tunables come from Config.
]]

local Module = {}
Module.__index = Module

-- Public type for the module's instances. Export it so callers can annotate.
export type Module = typeof(setmetatable(
  {} :: {
    _value: number,
  },
  Module
))

-- Construct a new instance. Keep constructors total and side-effect-free where
-- possible; do I/O and connections in an explicit :Init() or :Start() instead.
function Module.new(initialValue: number): Module
  local self = setmetatable({
    _value = initialValue,
  }, Module)
  return self
end

function Module.getValue(self: Module): number
  return self._value
end

function Module.setValue(self: Module, value: number): ()
  self._value = value
end

return Module
