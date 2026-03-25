#!/usr/bin/env bash
set -euo pipefail
CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CASE_DIR/../lib.sh"
functional_print_title "CASE13" "输入文件不存在校验"
functional_init
functional_prepare_project "$CASE_DIR" "file_blackhole"
functional_reset_project
functional_write_file_source_single "missing.log"
functional_write_business_json "missing.json"
set +e
functional_batch "nginx" "missing.log.run"
rc=$?
set -e
[ "$rc" -ne 0 ] || { echo 'missing input should fail'; exit 1; }
functional_print_section "执行结果"
functional_print_kv "batch_rc" "$rc"
functional_print_log_tail "错误日志" "$PROJECT_DIR/missing.log.run" 12
functional_print_pass "CASE13" "缺失输入已被正确报错"
