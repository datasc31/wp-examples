#!/usr/bin/env bash
set -euo pipefail
CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CASE_DIR/../lib.sh"
functional_print_title "CASE12" "空文件输入验证"
functional_init
functional_prepare_project "$CASE_DIR" "file_blackhole"
functional_reset_project
functional_write_file_source_single "empty.log"
functional_write_business_json "empty.json"
: > "$PROJECT_DIR/data/in_dat/empty.log"
functional_batch "nginx" "empty.log.run"
! grep -Eiq 'panic|fatal' "$PROJECT_DIR/empty.log.run"
output_records=$(functional_count_glob_records "$PROJECT_DIR/data/out_dat/empty*.json")
functional_print_section "执行结果"
functional_print_kv "input_records" "0"
functional_print_kv "output_records" "$output_records"
functional_print_log_tail "运行日志" "$PROJECT_DIR/empty.log.run" 10
functional_print_pass "CASE12" "空文件处理完成且无致命错误"
