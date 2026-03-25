#!/usr/bin/env bash
set -euo pipefail
CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CASE_DIR/../lib.sh"
functional_print_title "CASE04" "TCP Source 实时接收与文件输出验证"
functional_init
functional_require_wpgen
functional_prepare_project "$CASE_DIR" "tcp_file"
functional_reset_project
functional_write_tcp_source 19001
functional_write_business_proto "tcp_all.dat"
functional_write_wpgen_tcp 19001 50
trap 'functional_stop_daemon' EXIT
functional_start_daemon "nginx"
WPGEN_COUNT=50 functional_wpgen_tcp "nginx"
sleep 1
functional_stop_daemon
trap - EXIT
functional_assert_glob_nonempty "$PROJECT_DIR/data/out_dat/tcp_all*.dat"
output_records=$(functional_count_glob_records "$PROJECT_DIR/data/out_dat/tcp_all*.dat")
functional_print_section "执行结果"
functional_print_kv "tcp_port" "19001"
functional_print_kv "generated" "50"
functional_print_kv "output_records" "$output_records"
functional_print_glob_summary "output_glob" "$PROJECT_DIR/data/out_dat/tcp_all*.dat" 3
functional_print_log_tail "wparse 日志" "$PROJECT_DIR/daemon.log" 10
functional_print_log_tail "wpgen 日志" "$PROJECT_DIR/wpgen.log" 10
functional_print_pass "CASE04" "TCP 数据已接收并写入文件"
