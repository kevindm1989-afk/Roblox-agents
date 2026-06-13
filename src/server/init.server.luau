--!strict
--[[
  Server bootstrap. Runs once on the server.

  Wire your services here: require each service module, call :init() on all of
  them (no yielding), then :start() on all of them. Keep this file thin — it
  orchestrates, it doesn't implement. See templates/service.luau.
]]

print("[server] RobloxAgentOS bootstrap")
