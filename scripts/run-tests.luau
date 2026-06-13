--!strict
-- run-tests.luau — headless test entry point for CI (run via `lune run`).
--
-- This is a Lune-runnable shim. TestEZ itself expects a Roblox DataModel, so a
-- full headless run typically uses `run-in-roblox` or a Lune<->Roblox shim. On
-- the empty template there are no specs yet, so this script reports success and
-- explains how it scales up. Replace the body once your test harness is wired.
--
-- Contract: print a summary and exit non-zero if any test fails.

local process = require("@lune/process")
local fs = require("@lune/fs")

local SPEC_DIRS = { "src/shared", "src/server", "src/client" }
local SPEC_SUFFIX = ".spec.luau"

local function countSpecs(): number
  local total = 0
  for _, dir in SPEC_DIRS do
    if not fs.isDir(dir) then
      continue
    end
    for _, entry in fs.readDir(dir) do
      if string.sub(entry, -#SPEC_SUFFIX) == SPEC_SUFFIX then
        total += 1
      end
    end
  end
  return total
end

local specCount = countSpecs()

print("==============================================================")
print("  Test runner (Lune shim)")
print("==============================================================")

if specCount == 0 then
  print("  No *.spec.luau files found yet.")
  print("  Add TestEZ specs alongside modules (e.g. Foo.spec.luau).")
  print("  For a real headless run, wire run-in-roblox or a Lune/TestEZ shim")
  print("  here; this shim currently only discovers specs.")
  print("  RESULT: PASS (nothing to test)")
  process.exit(0)
end

print(string.format("  Found %d spec file(s).", specCount))
print("  NOTE: this shim discovers specs but does not yet execute TestEZ.")
print("  Wire your harness (run-in-roblox / Lune-TestEZ) here. Until then,")
print("  treat spec execution as a manual Studio step (TestEZ in Run mode).")
print("  RESULT: PASS (discovery only)")
process.exit(0)
