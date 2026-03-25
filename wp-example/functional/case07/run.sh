#!/usr/bin/env bash
set -euo pipefail
CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CASE_DIR/../lib.sh"
functional_print_title "CASE07" "异常日志容错与告警验证"
functional_init
functional_prepare_project "$CASE_DIR" "file_blackhole"
functional_reset_project
functional_write_file_source_single "gen.dat"
functional_write_business_json "normal.json"
functional_copy_sample "nginx" "gen.dat"
cat >> "$PROJECT_DIR/data/in_dat/gen.dat" <<'EOS'

THIS IS A BROKEN LOG LINE
2026-xx-invalid
EOS
set +e
functional_batch "nginx" "batch.log"
rc=$?
set -e
[ "$rc" -eq 0 ] || [ "$rc" -eq 1 ]
functional_assert_glob_nonempty "$PROJECT_DIR/data/out_dat/normal*.json"
grep -Eiq 'error|warn|miss|residue' "$PROJECT_DIR/batch.log" || grep -Eirq 'error|warn' "$PROJECT_DIR/data/logs"
output_records=$(functional_count_glob_records "$PROJECT_DIR/data/out_dat/normal*.json")
functional_print_section "执行结果"
functional_print_kv "batch_rc" "$rc"
functional_print_kv "normal_records" "$output_records"
functional_print_glob_summary "output_glob" "$PROJECT_DIR/data/out_dat/normal*.json" 2
functional_print_log_tail "运行日志" "$PROJECT_DIR/batch.log" 12
functional_print_pass "CASE07" "异常输入未导致流程崩溃，日志存在告警信息"
