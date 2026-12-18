#!/usr/bin/env bash
#
# SDI 3103 -- setup check.
#
# Runs twelve checks against the nine course toolchains and prints OK or FAIL
# for each one, with the version it found. The last line is the summary the
# autograder reads.
#
# Usage:  bash verify_setup.sh
#
# Note: this script deliberately does NOT use 'set -e'. Every check must run
# even after an earlier one fails, so you see the whole picture at once.

set -uo pipefail

EXPECTED_CHECKS=12
PASS=0
FAIL=0

ok()  { printf '  [ OK ]  %-14s %s\n' "$1" "$2"; PASS=$((PASS + 1)); }
bad() { printf '  [FAIL]  %-14s %s\n' "$1" "$2"; FAIL=$((FAIL + 1)); }

have() { command -v "$1" >/dev/null 2>&1; }

echo ""
echo "SDI 3103 setup check"
echo "===================="
echo ""

# 1. Python 3.12.x
if have python3; then
  v="$(python3 --version 2>&1 | awk '{print $2}')"
  case "$v" in
    3.12.*) ok "python3" "$v" ;;
    *)      bad "python3" "found $v, need 3.12.x" ;;
  esac
else
  bad "python3" "not found"
fi

# 2. pytest importable
if v="$(python3 -c 'import pytest; print(pytest.__version__)' 2>/dev/null)"; then
  ok "pytest" "$v"
else
  bad "pytest" "cannot import (try: pip install pytest)"
fi

# 3. hypothesis importable
if v="$(python3 -c 'import hypothesis; print(hypothesis.__version__)' 2>/dev/null)"; then
  ok "hypothesis" "$v"
else
  bad "hypothesis" "cannot import (try: pip install hypothesis)"
fi

# 4. mypy and ruff both on PATH
if have mypy && have ruff; then
  mv="$(mypy --version 2>/dev/null | awk '{print $2}')"
  rv="$(ruff --version 2>/dev/null | awk '{print $2}')"
  ok "mypy + ruff" "mypy $mv, ruff $rv"
else
  missing=""
  have mypy || missing="mypy"
  have ruff || missing="${missing:+$missing and }ruff"
  bad "mypy + ruff" "$missing not found"
fi

# 5. Node 22.x
if have node; then
  v="$(node --version 2>&1 | sed 's/^v//')"
  case "$v" in
    22.*) ok "node" "$v" ;;
    *)    bad "node" "found $v, need 22.x" ;;
  esac
else
  bad "node" "not found"
fi

# 6. TypeScript compiler
if have tsc; then
  ok "tsc" "$(tsc --version 2>&1 | awk '{print $2}')"
else
  bad "tsc" "not found (try: npm install -g typescript)"
fi

# 7. gcc
if have gcc; then
  ok "gcc" "$(gcc --version 2>&1 | head -1 | awk '{print $NF}')"
else
  bad "gcc" "not found"
fi

# 8. Go
if have go; then
  ok "go" "$(go version 2>&1 | awk '{print $3}')"
else
  bad "go" "not found"
fi

# 9. Java 21.x
if have java; then
  v="$(java -version 2>&1 | head -1 | awk -F'"' '{print $2}')"
  case "$v" in
    21.*) ok "java" "$v" ;;
    *)    bad "java" "found ${v:-unknown}, need 21.x" ;;
  esac
else
  bad "java" "not found"
fi

# 10. rustc and cargo both on PATH
if have rustc && have cargo; then
  rsv="$(rustc --version 2>/dev/null | awk '{print $2}')"
  cgv="$(cargo --version 2>/dev/null | awk '{print $2}')"
  ok "rustc + cargo" "rustc $rsv, cargo $cgv"
else
  missing=""
  have rustc || missing="rustc"
  have cargo || missing="${missing:+$missing and }cargo"
  bad "rustc + cargo" "$missing not found"
fi

# 11. Elixir
# Pinned to the ELIXIR_VERSION installed by .devcontainer/post-create.sh.
# If you bump it there, bump the 1.18.* pattern here to match.
if have elixir; then
  v="$(elixir --version 2>/dev/null | grep '^Elixir' | awk '{print $2}')"
  case "$v" in
    1.18.*) ok "elixir" "$v" ;;
    *)      bad "elixir" "found ${v:-unknown}, need 1.18.x" ;;
  esac
else
  bad "elixir" "not found"
fi

# 12. sqlite3
if have sqlite3; then
  ok "sqlite3" "$(sqlite3 --version 2>&1 | awk '{print $1}')"
else
  bad "sqlite3" "not found"
fi

TOTAL=$((PASS + FAIL))

echo ""
if [ "$TOTAL" -ne "$EXPECTED_CHECKS" ]; then
  echo "WARNING: ran $TOTAL checks but expected $EXPECTED_CHECKS."
  echo "         This script has been edited incorrectly -- tell your instructor."
  echo ""
fi

# ---------------------------------------------------------------------------
# The summary line. The autograder reads this, and so do you. Keep the format
# stable: the literal text "SETUP CHECK:" followed by PASS or FAIL.
# ---------------------------------------------------------------------------
if [ "$FAIL" -eq 0 ] && [ "$TOTAL" -eq "$EXPECTED_CHECKS" ]; then
  echo "SETUP CHECK: PASS $PASS/$EXPECTED_CHECKS"
  exit 0
else
  echo "SETUP CHECK: FAIL $PASS/$EXPECTED_CHECKS"
  exit 1
fi
