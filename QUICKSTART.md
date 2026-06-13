# Quickstart

The minimal path from this repo to a working first session in Roblox Studio.

## 0. Install the toolchain (once per machine)

Install [Aftman](https://github.com/LPGhatguy/aftman) (or Rokit), then from the
repo root:

```bash
aftman install
```

This installs the pinned tools in `aftman.toml`: **Rojo, Wally, StyLua, Selene,
Lune, luau-lsp**. (You can also install each manually if you prefer.)

## 1. Clone / use this repo as your project

```bash
git clone <your-fork-url> my-game
cd my-game
```

## 2. Install packages

```bash
wally install
```

This pulls dependencies into `Packages/` (git-ignored) and writes `wally.lock`
(commit it). Verify the package versions in `wally.toml` on https://wally.run
first — the pins are starting points.

## 3. Sync into Studio with Rojo

```bash
rojo serve default.project.json
```

Open a blank place in **Roblox Studio**, install the **Rojo plugin**, and click
**Connect**. Your `src/` tree now lives in the place:

- `src/shared` → `ReplicatedStorage.Shared`
- `src/server` → `ServerScriptService.Server`
- `src/client` → `StarterPlayer.StarterPlayerScripts.Client`

## 4. Confirm the gates pass

```bash
bash scripts/verify.sh
```

On the empty template every installed tier should pass (uninstalled tools are
skipped cleanly). Exit code 0 means green.

## 5. Start a session with Claude Code

In a **local** Claude Code session in this folder, tell it:

```
I'm building [your game idea]. Read CLAUDE.md and start with the librarian.
```

The orchestrator will brief you on constraints and human gates, then route the
work through the specialists. Decide the up-front human gates first (core loop,
rig, framework, lighting technology — see `workflows/new-project.md`).

## Optional: connect Claude to Studio (local only)

For Claude to read/modify your open place directly, install **Roblox's official
Studio MCP server** (`Roblox/studio-rust-mcp-server`) on the same machine as
Studio, restart Studio, approve the plugin's connection prompt, then restart
Claude Code and check `/mcp`. This works only in a **local** session (Studio runs
on your machine) — not in a remote/cloud Claude Code session. Keep canonical
script source in `src/` via Rojo; use the Studio MCP for inspection, art, and
physics iteration (constraints §6).
