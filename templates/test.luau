--!strict
--[[
  <ModuleName>.spec.luau  — TestEZ spec
  Convention: name spec files `<Module>.spec.luau` next to the module so the
  test runner discovers them (see scripts/run-tests.luau).

  Map: one `it(...)` per acceptance criterion (1:1). For remote handlers, cover
  the full validation matrix: wrong type, out of range, unauthorized actor, rate
  limit, cooldown, and the valid case (constraints §1, §6).
]]

return function()
  local ReplicatedStorage = game:GetService("ReplicatedStorage")
  local Module = require(ReplicatedStorage.Shared.Module)

  describe("<ModuleName>", function()
    local instance

    beforeEach(function()
      instance = Module.new(0)
    end)

    afterEach(function()
      instance = nil
    end)

    it("starts with the provided initial value", function()
      expect(instance:getValue()).to.equal(0)
    end)

    it("updates the value via setValue", function()
      instance:setValue(42)
      expect(instance:getValue()).to.equal(42)
    end)

    -- Remote-handler validation matrix (when testing a handler):
    -- it("rejects a non-number argument", function() ... end)
    -- it("rejects an out-of-range value", function() ... end)
    -- it("rejects an unauthorized actor", function() ... end)
    -- it("enforces the cooldown between calls", function() ... end)
    -- it("accepts and applies a valid request", function() ... end)
  end)
end
