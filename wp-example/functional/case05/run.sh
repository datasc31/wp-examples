#!/usr/bin/env bash
set -euo pipefail
CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CASE_DIR/../lib.sh"
functional_print_title "CASE05" "规则匹配与字段提取验证"
functional_init
functional_prepare_project "$CASE_DIR" "file_blackhole"
functional_reset_project
functional_write_file_source_single "gen.dat"
functional_write_business_json "parsed.json"
functional_copy_sample "aws" "gen.dat"
functional_batch "aws"
functional_assert_glob_nonempty "$PROJECT_DIR/data/out_dat/parsed*.json"
if [ -f "$PROJECT_DIR/data/out_dat/miss.dat" ] && [ -s "$PROJECT_DIR/data/out_dat/miss.dat" ]; then
  echo 'unexpected miss records found'
  exit 1
fi
grep -Eiq '"[A-Za-z0-9_]*(event|Event|src|dst)[A-Za-z0-9_]*"' $PROJECT_DIR/data/out_dat/parsed*.json
output_records=$(functional_count_glob_records "$PROJECT_DIR/data/out_dat/parsed*.json")
functional_print_section "执行结果"
functional_print_kv "output_records" "$output_records"
functional_print_kv "miss_file" "$PROJECT_DIR/data/out_dat/miss.dat"
functional_print_glob_summary "output_glob" "$PROJECT_DIR/data/out_dat/parsed*.json" 2
functional_print_pass "CASE05" "关键字段已成功解析输出"
