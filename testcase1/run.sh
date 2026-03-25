#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ARTIFACT_DIR="${ARTIFACT_DIR:-$SCRIPT_DIR/artifacts}"
WPARSE_BIN="${WPARSE_BIN:-wparse}"

mkdir -p "$ARTIFACT_DIR"

command -v "$WPARSE_BIN" >"$ARTIFACT_DIR/which.log" 2>&1
"$WPARSE_BIN" -h >"$ARTIFACT_DIR/help.log" 2>&1
"$WPARSE_BIN" -V >"$ARTIFACT_DIR/version.log" 2>&1 || "$WPARSE_BIN" -v >"$ARTIFACT_DIR/version.log" 2>&1

bin_path="$(command -v "$WPARSE_BIN")"
ls -l "$bin_path" >"$ARTIFACT_DIR/ls.log" 2>&1

grep -Eiq 'usage|help|warp|wparse' "$ARTIFACT_DIR/help.log"
grep -Eiq '[0-9]+\.[0-9]+|version|warp|wparse' "$ARTIFACT_DIR/version.log"

cat >"$ARTIFACT_DIR/summary.txt" <<EOS
binary=$bin_path
help_log=$ARTIFACT_DIR/help.log
version_log=$ARTIFACT_DIR/version.log
which_log=$ARTIFACT_DIR/which.log
ls_log=$ARTIFACT_DIR/ls.log
EOS

printf '
========== CASE01 =========='
printf '
WarpParse 安装与版本检查
'
printf '%-18s %s
' 'binary' "$bin_path"
printf '%-18s %s
' 'artifacts' "$ARTIFACT_DIR"

printf '
-- 版本信息 --
'
sed -n '1,5p' "$ARTIFACT_DIR/version.log"

printf '
-- 帮助信息 --
'
sed -n '1,12p' "$ARTIFACT_DIR/help.log"

printf '
-- 文件权限 --
'
cat "$ARTIFACT_DIR/ls.log"

printf '
[CASE01] PASS 已获取版本、帮助和可执行文件信息
'
