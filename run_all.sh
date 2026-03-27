#!/usr/bin/env bash
set -u

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_DIR="${LOG_DIR:-$ROOT_DIR/artifacts/run_all}"
CASE_START="${CASE_START:-1}"
CASE_END="${CASE_END:-15}"
STOP_ON_FAIL="${STOP_ON_FAIL:-0}"

mkdir -p "$LOG_DIR"

print_section() {
  printf '\n========== %s ==========' "$1"
  printf '\n'
}

print_kv() {
  printf '%-18s %s\n' "$1" "$2"
}

passed=0
failed=0
failed_cases=""

print_section "RUN ALL"
print_kv "root" "$ROOT_DIR"
print_kv "log_dir" "$LOG_DIR"
print_kv "case_range" "$CASE_START-$CASE_END"
print_kv "stop_on_fail" "$STOP_ON_FAIL"

for i in $(seq "$CASE_START" "$CASE_END"); do
  case_dir="$ROOT_DIR/testcase$i"
  case_script="$case_dir/run.sh"
  case_name="CASE$(printf '%02d' "$i")"
  case_log="$LOG_DIR/testcase${i}.log"

  print_section "$case_name"
  print_kv "script" "$case_script"
  print_kv "log" "$case_log"

  if [ ! -x "$case_script" ] && [ ! -f "$case_script" ]; then
    echo "missing script: $case_script"
    failed=$((failed + 1))
    failed_cases="$failed_cases testcase$i"
    [ "$STOP_ON_FAIL" = "1" ] && break
    continue
  fi

  if bash "$case_script" >"$case_log" 2>&1; then
    passed=$((passed + 1))
    tail -n 20 "$case_log" || true
    printf '\n[%s] PASS\n' "$case_name"
  else
    rc=$?
    failed=$((failed + 1))
    failed_cases="$failed_cases testcase$i"
    tail -n 40 "$case_log" || true
    printf '\n[%s] FAIL rc=%s\n' "$case_name" "$rc"
    if [ "$STOP_ON_FAIL" = "1" ]; then
      break
    fi
  fi

done

print_section "SUMMARY"
print_kv "passed" "$passed"
print_kv "failed" "$failed"
print_kv "logs" "$LOG_DIR"
print_kv "failed_cases" "${failed_cases# }"

if [ "$failed" -ne 0 ]; then
  exit 1
fi
