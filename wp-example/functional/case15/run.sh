#!/usr/bin/env bash
set -euo pipefail
CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CASE_DIR/../lib.sh"
PORT=19043
functional_print_title "CASE15" "TCP 端口冲突与恢复启动验证"
functional_init
functional_prepare_project "$CASE_DIR" "tcp_file"
functional_reset_project
functional_write_tcp_source "$PORT"
functional_write_business_proto "recover.dat"
python3 - <<PY2 >/dev/null 2>&1 &
import socket, time
s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(('0.0.0.0', $PORT))
s.listen(1)
while True:
    time.sleep(1)
PY2
occupy_pid=$!
trap 'kill "$occupy_pid" 2>/dev/null || true; functional_stop_daemon' EXIT
sleep 1
(
  cd "$PROJECT_DIR"
  wproj check >/dev/null
  wparse deamon --wpl "$WPL_MODELS_DIR/nginx" --stat 1 -w 2 -p
) >"$PROJECT_DIR/conflict.log" 2>&1 &
conflict_pid=$!
sleep 2
listener_count=$(lsof -nP -iTCP:$PORT -sTCP:LISTEN 2>/dev/null | tail -n +2 | wc -l | tr -d ' ')
if [ "$listener_count" -ne 1 ]; then
  echo "expected exactly one listener during conflict, got $listener_count"
  exit 1
fi
kill "$conflict_pid" 2>/dev/null || true
wait "$conflict_pid" 2>/dev/null || true
kill "$occupy_pid" 2>/dev/null || true
wait "$occupy_pid" 2>/dev/null || true
trap 'functional_stop_daemon' EXIT
functional_start_daemon "nginx" "recover.log"
sleep 1
functional_stop_daemon
trap - EXIT
functional_print_section "执行结果"
functional_print_kv "port" "$PORT"
functional_print_kv "conflict_listeners" "$listener_count"
functional_print_log_tail "冲突期日志" "$PROJECT_DIR/conflict.log" 10
functional_print_log_tail "恢复启动日志" "$PROJECT_DIR/recover.log" 10
functional_print_pass "CASE15" "端口冲突可检测，释放后可恢复启动"
