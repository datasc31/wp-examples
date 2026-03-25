#!/usr/bin/env bash
set -euo pipefail
CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CASE_DIR/../lib.sh"
functional_print_title "CASE03" "单文件读取与输出一致性验证"
functional_init
functional_prepare_project "$CASE_DIR" "file_blackhole"
functional_reset_project
functional_write_file_source_single "gen.dat"
functional_write_business_json "out.json"
functional_copy_sample "nginx" "gen.dat"
input_lines=$(functional_count_glob_records "$PROJECT_DIR/data/in_dat/gen.dat")
functional_batch "nginx"
functional_assert_glob_nonempty "$PROJECT_DIR/data/out_dat/out*.json"
output_lines=$(functional_count_glob_records "$PROJECT_DIR/data/out_dat/out*.json")
[ "$input_lines" -eq "$output_lines" ]
functional_print_section "执行结果"
functional_print_kv "input_records" "$input_lines"
functional_print_kv "output_records" "$output_lines"
functional_print_glob_summary "output_glob" "$PROJECT_DIR/data/out_dat/out*.json" 2
functional_print_log_tail "运行日志" "$PROJECT_DIR/batch.log" 10
functional_print_pass "CASE03" "输入输出记录数一致"
