#!/usr/bin/env bash
#
# SDI 3103 -- runs the hello program in all nine course languages.
#
# Usage:  bash hello/run_all.sh
#
# This is a toolchain smoke test, not a teaching artifact. If all nine print
# their greeting, your Codespace can compile and run everything this course
# will ask of it.

set -uo pipefail

# Work from this script's own directory, so it runs the same no matter where
# you call it from.
cd "$(dirname "${BASH_SOURCE[0]}")"

# Scratch space for compiled binaries. Removed when the script exits.
BUILD="$(mktemp -d)"
trap 'rm -rf "$BUILD"' EXIT

EXPECTED_LANGUAGES=9
PASS=0
FAIL=0

step() {
  local label="$1"
  local command="$2"
  printf '\n--- %-12s ---\n' "$label"
  if eval "$command"; then
    PASS=$((PASS + 1))
  else
    echo "    ^^ $label FAILED"
    FAIL=$((FAIL + 1))
  fi
}

echo ""
echo "SDI 3103 hello, in nine languages"
echo "================================="

step "Python"     'python3 hello.py'
step "Java"       'java -cp "$BUILD" Hello.java'
step "Elixir"     'elixir hello.exs'
step "JavaScript" 'node hello.js'
step "TypeScript" 'tsc hello.ts --outDir "$BUILD" && node "$BUILD/hello.js"'
step "C"          'gcc hello.c -o "$BUILD/hello_c" && "$BUILD/hello_c"'
step "Go"         'go run hello.go'
step "Rust"       'rustc hello.rs -o "$BUILD/hello_rs" && "$BUILD/hello_rs"'
step "SQL"        'sqlite3 :memory: < hello.sql'

TOTAL=$((PASS + FAIL))

echo ""
if [ "$FAIL" -eq 0 ] && [ "$TOTAL" -eq "$EXPECTED_LANGUAGES" ]; then
  echo "RUN ALL: PASS $PASS/$EXPECTED_LANGUAGES"
  exit 0
else
  echo "RUN ALL: FAIL $PASS/$EXPECTED_LANGUAGES"
  exit 1
fi
