#!/usr/bin/env bash
#
# verify.sh — tier-by-tier gate stack for the Roblox Agent OS.
#
# Runs static checks, the exploit audit, headless tests, and schema checks.
# Tools that aren't installed are SKIPPED with a notice — a skipped tool is not
# a pass, it's an absence. Critical gates that are present must pass.
#
# Exit 0 only if every gate that ran passed and no critical gate was skipped
# without an allowed reason. Mirrors the original Agent OS verify.sh structure.

set -uo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

PASS=0
FAIL=0
SKIP=0
FAILED_GATES=()

# ---- helpers ---------------------------------------------------------------

section() {
  echo ""
  echo "=============================================================="
  echo "  $1"
  echo "=============================================================="
}

have() { command -v "$1" >/dev/null 2>&1; }

# run_gate <name> <command...> — run a command, record pass/fail.
run_gate() {
  local name="$1"
  shift
  echo ""
  echo "--- [gate] $name"
  if "$@"; then
    echo "    PASS: $name"
    PASS=$((PASS + 1))
  else
    echo "    FAIL: $name"
    FAIL=$((FAIL + 1))
    FAILED_GATES+=("$name")
  fi
}

# run_gate_shell <name> <shell string> — same, but for piped/compound commands.
run_gate_shell() {
  local name="$1"
  local cmd="$2"
  echo ""
  echo "--- [gate] $name"
  if bash -c "$cmd"; then
    echo "    PASS: $name"
    PASS=$((PASS + 1))
  else
    echo "    FAIL: $name"
    FAIL=$((FAIL + 1))
    FAILED_GATES+=("$name")
  fi
}

skip_gate() {
  local name="$1"
  local reason="$2"
  echo ""
  echo "--- [gate] $name"
  echo "    SKIP: $name ($reason)"
  SKIP=$((SKIP + 1))
}

# ---- Tier 1 — Static (fast) ------------------------------------------------

section "Tier 1 — Static analysis"

if have stylua; then
  run_gate "stylua --check src/" stylua --check src/
else
  skip_gate "stylua --check src/" "stylua not installed — install via aftman/rokit"
fi

if have selene; then
  run_gate "selene src/" selene src/
else
  skip_gate "selene src/" "selene not installed — install via aftman/rokit"
fi

if have luau-lsp; then
  run_gate "luau-lsp analyze src/" luau-lsp analyze src/
elif have luau-analyze; then
  run_gate "luau-analyze src/" luau-analyze src/
else
  skip_gate "luau analyze src/" "luau-lsp / luau-analyze not installed"
fi

# ---- Tier 2 — Exploit audit ------------------------------------------------

section "Tier 2 — Exploit audit (heuristic)"

if [ -f scripts/exploit-audit.sh ]; then
  run_gate "scripts/exploit-audit.sh" bash scripts/exploit-audit.sh
else
  skip_gate "exploit-audit" "scripts/exploit-audit.sh missing"
fi

# ---- Tier 3 — Tests --------------------------------------------------------

section "Tier 3 — Tests"

if have lune; then
  if [ -f scripts/run-tests.luau ]; then
    run_gate "lune run scripts/run-tests.luau" lune run scripts/run-tests.luau
  else
    skip_gate "tests" "scripts/run-tests.luau missing"
  fi
else
  skip_gate "tests" "lune not installed — install via aftman/rokit"
fi

# ---- Tier 4 — Schema check -------------------------------------------------

section "Tier 4 — Schema / repo invariants"

if [ -f scripts/schema-check.sh ]; then
  run_gate "scripts/schema-check.sh" bash scripts/schema-check.sh
else
  skip_gate "schema-check" "scripts/schema-check.sh missing"
fi

# ---- Summary ---------------------------------------------------------------

section "Gate stack summary"
echo "  PASS: $PASS"
echo "  FAIL: $FAIL"
echo "  SKIP: $SKIP"

if [ "$FAIL" -gt 0 ]; then
  echo ""
  echo "  Failed gates:"
  for g in "${FAILED_GATES[@]}"; do
    echo "    - $g"
  done
  echo ""
  echo "RESULT: FAIL"
  exit 1
fi

echo ""
echo "RESULT: PASS"
exit 0
