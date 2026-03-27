#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
ARTIFACT_DIR="${ARTIFACT_DIR:-$SCRIPT_DIR/artifacts}"

mkdir -p "$ARTIFACT_DIR"

source "$ROOT_DIR/wp-example/functional/lib.sh"

printf '\n========== BASE-STOP ==========\n'
printf 'Start and stop a wparse daemon process\n'

functional_init
functional_prepare_project "$SCRIPT_DIR" "tcp_file"
functional_reset_project
functional_write_tcp_source 19101
functional_write_business_json "stop_check.json"

trap 'functional_stop_daemon' EXIT
functional_start_daemon "nginx" "stop_case.log"

pid_file="$PROJECT_DIR/.run/wparse.pid"
if [ ! -f "$pid_file" ]; then
  echo "missing pid file: $pid_file"
  exit 1
fi

pid="$(cat "$pid_file")"
printf '[running] pid=%s\n' "$pid" | tee "$ARTIFACT_DIR/stop.log"
ps -p "$pid" -o pid=,ppid=,stat=,comm= | tee -a "$ARTIFACT_DIR/stop.log"

functional_stop_daemon
trap - EXIT
sleep 1

if ps -p "$pid" >/dev/null 2>&1; then
  echo "wparse process still exists after stop: $pid"
  exit 1
fi

! grep -Eiq 'panic|fatal' "$PROJECT_DIR/stop_case.log"
tail -n 20 "$PROJECT_DIR/stop_case.log" | tee -a "$ARTIFACT_DIR/stop.log"

printf '\n[BASE-STOP] PASS wparse 进程已正常停止且无异常残留\n'
