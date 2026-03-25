#!/usr/bin/env bash
set -euo pipefail
CASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$CASE_DIR/../lib.sh"
functional_print_title "CASE02" "配置文件有效性与错误配置校验"
functional_init
functional_prepare_project "$CASE_DIR" "file_blackhole"
functional_reset_project
functional_write_file_source_single "gen.dat"
functional_write_business_json "valid.json"
functional_copy_sample "nginx" "gen.dat"
functional_batch "nginx" "valid.log"
functional_assert_glob_nonempty "$PROJECT_DIR/data/out_dat/valid*.json"
printf '
[step] valid config passed
'
printf '
[broken_conf
' >> "$PROJECT_DIR/conf/wparse.toml"
set +e
( cd "$PROJECT_DIR" && wproj check ) >"$PROJECT_DIR/invalid.log" 2>&1
rc=$?
set -e
[ "$rc" -ne 0 ] || { echo 'invalid config should fail'; exit 1; }
grep -v 'Abort trap' "$PROJECT_DIR/invalid.log" >"$PROJECT_DIR/invalid.clean.log" || true
functional_print_section "有效配置输出"
functional_print_glob_summary "output_glob" "$PROJECT_DIR/data/out_dat/valid*.json" 2
functional_print_log_tail "错误配置日志" "$PROJECT_DIR/invalid.clean.log" 12
functional_print_pass "CASE02" "有效配置可运行，错误配置被成功拦截"
