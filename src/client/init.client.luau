--!strict
--[[
  Client bootstrap. Runs once per player on the client.

  Client code is for input, prediction, and presentation only — never authority
  (constraints §1). Set up controllers, UI, and camera here. The server decides
  outcomes and replicates them down.
]]

print("[client] RobloxAgentOS ready")
