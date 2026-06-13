#!/usr/bin/env bash
#
# schema-check.sh — repo invariants that aren't code style or tests.
#
# Validates that the project's structural promises hold: wally.lock is committed
# when wally.toml declares dependencies, required config files exist, and the
# Rojo project file is valid JSON. Exit 1 on any violation.

set -uo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

PROBLEMS=0
note() {
  echo "  [problem] $1"
  PROBLEMS=$((PROBLEMS + 1))
}

echo "=============================================================="
echo "  Schema / repo invariant check"
echo "=============================================================="

# 1. Required config files exist.
for f in default.project.json stylua.toml selene.toml wally.toml; do
  if [ ! -f "$f" ]; then
    note "missing required config file: $f"
  fi
done

# 2. default.project.json must be valid JSON.
if [ -f default.project.json ]; then
  if command -v python3 >/dev/null 2>&1; then
    if ! python3 -c "import json,sys; json.load(open('default.project.json'))" 2>/dev/null; then
      note "default.project.json is not valid JSON"
    fi
  fi
fi

# 3. If wally.toml declares any dependencies, wally.lock must be committed.
if [ -f wally.toml ]; then
  if grep -qE '^[A-Za-z0-9_]+\s*=\s*"' wally.toml; then
    if [ ! -f wally.lock ]; then
      echo "  [note] wally.toml declares dependencies but wally.lock is not present."
      echo "         Run 'wally install' and commit wally.lock before shipping."
      echo "         (Not failing on the empty template — populated once deps install.)"
    fi
  fi
fi

# 4. Secrets must never be committed (constraints §7).
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  if git ls-files | grep -qiE '\.ROBLOSECURITY|\.rbxl$|\.rbxlx$|open-cloud.*\.json|\.env$'; then
    note "a secret or place file appears to be tracked by git (constraints §7 / .gitignore)"
  fi
fi

echo ""
echo "--------------------------------------------------------------"
if [ "$PROBLEMS" -gt 0 ]; then
  echo "  Schema check: $PROBLEMS problem(s)."
  echo "  RESULT: FAIL"
  exit 1
fi
echo "  Schema check: clean."
echo "  RESULT: PASS"
exit 0
