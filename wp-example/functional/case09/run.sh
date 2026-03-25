#!/usr/bin/env bash
set -euo pipefail
CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CASE_DIR/../lib.sh"
functional_print_title "CASE09" "重启后续跑验证"
functional_init
functional_prepare_project "$CASE_DIR" "file_blackhole"
functional_reset_project
functional_write_file_source_single "gen.dat"
functional_write_business_json "restart.json"
functional_repeat_sample "nginx" "gen.dat" 200
trap 'functional_stop_daemon' EXIT
functional_start_daemon "nginx" "first.log"
sleep 1
functional_stop_daemon
first_count=$(functional_sum_glob_lines "$PROJECT_DIR/data/out_dat/restart*.json")
functional_start_daemon "nginx" "second.log"
sleep 1
functional_stop_daemon
trap - EXIT
second_count=$(functional_sum_glob_lines "$PROJECT_DIR/data/out_dat/restart*.json")
[ "$second_count" -ge "$first_count" ]
functional_print_section "执行结果"
functional_print_kv "first_count" "$first_count"
functional_print_kv "second_count" "$second_count"
functional_print_glob_summary "output_glob" "$PROJECT_DIR/data/out_dat/restart*.json" 2
functional_print_log_tail "首次运行日志" "$PROJECT_DIR/first.log" 10
functional_print_log_tail "二次运行日志" "$PROJECT_DIR/second.log" 10
functional_print_pass "CASE09" "重启后输出未回退，续跑行为正常"
