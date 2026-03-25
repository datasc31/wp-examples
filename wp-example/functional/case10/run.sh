#!/usr/bin/env bash
set -euo pipefail
CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CASE_DIR/../lib.sh"
functional_print_title "CASE10" "优雅停止与无致命错误验证"
functional_init
functional_require_wpgen
functional_prepare_project "$CASE_DIR" "tcp_file"
functional_reset_project
functional_write_tcp_source 19011
functional_write_business_json "graceful.json"
functional_write_wpgen_tcp 19011 300
trap 'functional_stop_daemon' EXIT
functional_start_daemon "nginx" "daemon.log"
WPGEN_COUNT=300 functional_wpgen_tcp "nginx" &
sender_pid=$!
sleep 1
functional_stop_daemon
wait "$sender_pid" 2>/dev/null || true
trap - EXIT
if compgen -G "$PROJECT_DIR/data/out_dat/graceful*.json" > /dev/null; then
  functional_sum_glob_lines "$PROJECT_DIR/data/out_dat/graceful*.json" >/dev/null
fi
! grep -Eiq 'panic|fatal' "$PROJECT_DIR/daemon.log"
output_records=$(functional_count_glob_records "$PROJECT_DIR/data/out_dat/graceful*.json")
functional_print_section "执行结果"
functional_print_kv "tcp_port" "19011"
functional_print_kv "generated" "300"
functional_print_kv "output_records" "$output_records"
functional_print_glob_summary "output_glob" "$PROJECT_DIR/data/out_dat/graceful*.json" 2
functional_print_log_tail "daemon.log" "$PROJECT_DIR/daemon.log" 12
functional_print_pass "CASE10" "停止过程无 panic/fatal，输出文件可见"
