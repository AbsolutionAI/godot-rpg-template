#!/usr/bin/env bash
# Runs the headless Godot checks and fails on any engine/script error.
# Usage: GODOT=/path/to/godot tests/run_checks.sh   (defaults to "godot" on PATH)
# Godot exits 0 even when scripts fail to load, so this wrapper also fails when
# the logs contain ERROR / SCRIPT ERROR lines or the check summary is missing.
set -uo pipefail

GODOT="${GODOT:-godot}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_DIR="${RUNNER_TEMP:-$(mktemp -d)}"
status=0

echo "Godot binary: $GODOT"
"$GODOT" --version

fail_on_errors() {
  local log="$1" label="$2"
  if grep -Eq '(^|[[:space:]])(SCRIPT ERROR|ERROR|USER ERROR):' "$log"; then
    echo "::error::$label reported engine or script errors"
    grep -E '(SCRIPT ERROR|ERROR):' "$log" | sort | uniq -c | head -40
    status=1
  fi
}

echo "== Import project =="
import_log="$LOG_DIR/godot-import.log"
timeout 300 "$GODOT" --headless --path "$ROOT" --import >"$import_log" 2>&1
rc=$?
grep -Ev '^[ \t]*\[|^$|DONE' "$import_log" || true
if [ "$rc" -ne 0 ]; then echo "::error::import exited $rc"; status=1; fi
fail_on_errors "$import_log" "import"

echo "== Run main scene (menu) headless =="
menu_log="$LOG_DIR/godot-menu.log"
timeout 120 "$GODOT" --headless --path "$ROOT" --quit-after 120 >"$menu_log" 2>&1
rc=$?
if [ "$rc" -ne 0 ]; then echo "::error::main scene exited $rc"; status=1; fi
fail_on_errors "$menu_log" "main scene"

echo "== Run test level headless =="
level_log="$LOG_DIR/godot-level.log"
timeout 120 "$GODOT" --headless --path "$ROOT" res://Scenes/Levels/TestLevel.tscn --quit-after 300 >"$level_log" 2>&1
rc=$?
if [ "$rc" -ne 0 ]; then echo "::error::test level exited $rc"; status=1; fi
fail_on_errors "$level_log" "test level"

echo "== Scripted verification =="
verify_log="$LOG_DIR/godot-verify.log"
timeout 180 "$GODOT" --headless --path "$ROOT" --script res://tests/verify_template.gd >"$verify_log" 2>&1
rc=$?
grep -E '^(VERIFY|Godot Engine)' "$verify_log" || true
if [ "$rc" -ne 0 ]; then echo "::error::verification script exited $rc"; status=1; fi
fail_on_errors "$verify_log" "verification"
if ! grep -Eq '^VERIFY SUMMARY checks=[1-9][0-9]* failures=0$' "$verify_log"; then
  echo "::error::verification summary missing or has failures"
  grep -E '^VERIFY (FAIL|SUMMARY)' "$verify_log" || true
  status=1
fi

if [ "$status" -eq 0 ]; then
  echo "All Godot checks passed."
else
  echo "Godot checks FAILED."
fi
exit "$status"
