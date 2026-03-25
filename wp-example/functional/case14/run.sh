#!/usr/bin/env bash
set -euo pipefail
CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CASE_DIR/../lib.sh"
functional_print_title "CASE14" "输出路径异常与恢复验证"
functional_init
functional_prepare_project "$CASE_DIR" "file_blackhole"
functional_reset_project
functional_write_file_source_single "gen.dat"
functional_copy_sample "nginx" "gen.dat"
functional_write_business_bad_output "/root/warpparse-out" "denied.json"
set +e
functional_batch "nginx" "denied.log"
bad_rc=$?
set -e
[ "$bad_rc" -ne 0 ] || { echo 'invalid output path should fail'; exit 1; }
functional_write_business_json "recover.json"
functional_batch "nginx" "recover.log"
functional_assert_glob_nonempty "$PROJECT_DIR/data/out_dat/recover*.json"
recover_records=$(functional_count_glob_records "$PROJECT_DIR/data/out_dat/recover*.json")
functional_print_section "执行结果"
functional_print_kv "bad_output_rc" "$bad_rc"
functional_print_kv "recover_records" "$recover_records"
functional_print_log_tail "异常输出日志" "$PROJECT_DIR/denied.log" 12
functional_print_glob_summary "recover_glob" "$PROJECT_DIR/data/out_dat/recover*.json" 2
functional_print_pass "CASE14" "错误输出路径被拦截，恢复后可正常输出"
