#!/usr/bin/env bash
set -euo pipefail
CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CASE_DIR/../lib.sh"
functional_print_title "CASE11" "多日志文件批量读取与完整性验证"
functional_init
functional_prepare_project "$CASE_DIR" "file_blackhole"
functional_reset_project
functional_write_file_source_multi "gen1.dat" "gen2.dat" "gen3.dat"
functional_write_business_json "out_batch.json"
functional_copy_sample "nginx" "gen1.dat"
functional_copy_sample "aws" "gen2.dat"
functional_copy_sample "firewall" "gen3.dat"
input_lines=$(functional_count_glob_records "$PROJECT_DIR/data/in_dat/*.dat")
functional_batch "mixed"
functional_assert_glob_nonempty "$PROJECT_DIR/data/out_dat/out_batch*.json"
output_lines=$(functional_count_glob_records "$PROJECT_DIR/data/out_dat/out_batch*.json")
[ "$input_lines" -eq "$output_lines" ]
functional_print_section "执行结果"
functional_print_kv "input_records" "$input_lines"
functional_print_kv "output_records" "$output_lines"
functional_print_glob_summary "input_glob" "$PROJECT_DIR/data/in_dat/*.dat" 1
functional_print_glob_summary "output_glob" "$PROJECT_DIR/data/out_dat/out_batch*.json" 2
functional_print_pass "CASE11" "多文件总记录数与输出一致"
