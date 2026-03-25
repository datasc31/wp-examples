#!/usr/bin/env bash
set -euo pipefail
CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CASE_DIR/../lib.sh"
functional_print_title "CASE08" "运行状态日志可观测性验证"
functional_init
functional_prepare_project "$CASE_DIR" "file_blackhole"
functional_reset_project
functional_write_file_source_single "gen.dat"
functional_write_business_json "observe.json"
functional_copy_sample "nginx" "gen.dat"
functional_batch "nginx" "run.log"
grep -Eiq 'start|process|stat|complete|done' "$PROJECT_DIR/run.log" || grep -Eirq 'start|process|stat|complete|done' "$PROJECT_DIR/data/logs"
functional_print_section "日志摘要"
functional_print_glob_summary "output_glob" "$PROJECT_DIR/data/out_dat/observe*.json" 2
functional_print_log_tail "run.log" "$PROJECT_DIR/run.log" 15
functional_print_pass "CASE08" "终端与日志中可见运行状态信息"
