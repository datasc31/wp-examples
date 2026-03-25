#!/usr/bin/env bash
set -euo pipefail
CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CASE_DIR/../lib.sh"
functional_print_title "CASE06" "多路输出 fanout 验证"
functional_init
functional_prepare_project "$CASE_DIR" "file_blackhole"
functional_reset_project
functional_write_file_source_single "gen.dat"
functional_write_business_fanout
functional_copy_sample "mixed" "gen.dat"
functional_batch "mixed"
functional_assert_glob_nonempty "$PROJECT_DIR/data/out_dat/out_A*.json"
functional_assert_glob_nonempty "$PROJECT_DIR/data/out_dat/out_B*.json"
functional_assert_glob_nonempty "$PROJECT_DIR/data/out_dat/out_C*.json"
functional_assert_glob_nonempty "$PROJECT_DIR/data/out_dat/out_D*.json"
functional_print_section "输出分流结果"
functional_print_glob_summary "route_A" "$PROJECT_DIR/data/out_dat/out_A*.json" 1
functional_print_glob_summary "route_B" "$PROJECT_DIR/data/out_dat/out_B*.json" 1
functional_print_glob_summary "route_C" "$PROJECT_DIR/data/out_dat/out_C*.json" 1
functional_print_glob_summary "route_D" "$PROJECT_DIR/data/out_dat/out_D*.json" 1
functional_print_pass "CASE06" "四路输出文件均已生成"
