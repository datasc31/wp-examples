#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ARTIFACT_DIR="${ARTIFACT_DIR:-$SCRIPT_DIR/artifacts}"
WPARSE_BIN="${WPARSE_BIN:-wparse}"

mkdir -p "$ARTIFACT_DIR"

printf '\n========== BASE-START ==========\n'
printf 'Verify %s startup commands\n' "$WPARSE_BIN"

command -v "$WPARSE_BIN" | tee "$ARTIFACT_DIR/which.log"
"$WPARSE_BIN" -V | tee "$ARTIFACT_DIR/version.log"
"$WPARSE_BIN" -h | tee "$ARTIFACT_DIR/help.log"

grep -Eiq 'version|[0-9]+\.[0-9]+' "$ARTIFACT_DIR/version.log"
grep -Eiq 'usage|help|command' "$ARTIFACT_DIR/help.log"

printf '\n[BASE-START] PASS wparse -v 与 wparse -h 输出正常\n'
