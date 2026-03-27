#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="${LOG_DIR:-$SCRIPT_DIR/artifacts/run_all}"
CASES=(deploy start stop uninstall)

mkdir -p "$LOG_DIR"

passed=0
failed=0

printf '\n========== BASE-RUN-ALL ==========\n'
printf 'log_dir: %s\n' "$LOG_DIR"

for case_name in "${CASES[@]}"; do
  case_script="$SCRIPT_DIR/$case_name/run.sh"
  case_log="$LOG_DIR/${case_name}.log"

  printf '\n========== %s ==========\n' "${case_name^^}"
  printf 'script: %s\n' "$case_script"

  if bash "$case_script" >"$case_log" 2>&1; then
    passed=$((passed + 1))
    tail -n 20 "$case_log" || true
    printf '\n[%s] PASS\n' "${case_name^^}"
  else
    failed=$((failed + 1))
    tail -n 40 "$case_log" || true
    printf '\n[%s] FAIL\n' "${case_name^^}"
  fi
done

printf '\n========== SUMMARY ==========\n'
printf 'passed: %s\n' "$passed"
printf 'failed: %s\n' "$failed"
printf 'logs:   %s\n' "$LOG_DIR"

if [ "$failed" -ne 0 ]; then
  exit 1
fi
