#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="${1:-clean}"

print_section() {
  printf '\n== %s ==\n' "$1"
}

list_matches() {
  local label="$1"
  shift
  print_section "$label"
  find "$ROOT_DIR" "$@" | sort || true
}

clean_runtime() {
  print_section "Removing Runtime Outputs"
  find "$ROOT_DIR" \( \
    -name artifacts -o \
    -name .work -o \
    -name .run -o \
    -name tmp -o \
    -path '*/data/out_dat' -o \
    -path '*/data/logs' -o \
    -path '*/data/rescue' \
  \) -prune -exec rm -rf {} +

  find "$ROOT_DIR" -type f \( \
    -name '*.log' -o \
    -name '*.pid' -o \
    -name '*.out' -o \
    -name '*.err' -o \
    -name '.DS_Store' -o \
    -name '._*' -o \
    -name 'Thumbs.db' \
  \) -delete

  find "$ROOT_DIR" -type d \( -name .vscode -o -name .idea -o -name __pycache__ \) -prune -exec rm -rf {} +
}

print_summary() {
  print_section "Transfer Checklist"
  printf '%-18s %s\n' 'root' "$ROOT_DIR"
  printf '%-18s %s\n' 'gitignore' "$ROOT_DIR/.gitignore"
  printf '%-18s %s\n' 'mode' "$MODE"

  list_matches "Remaining Runtime Dirs" \( \
    -name artifacts -o \
    -name .work -o \
    -name .run -o \
    -name tmp -o \
    -path '*/data/out_dat' -o \
    -path '*/data/logs' -o \
    -path '*/data/rescue' \
  \) -prune

  list_matches "Remaining Runtime Files" -type f \( \
    -name '*.log' -o \
    -name '*.pid' -o \
    -name '*.out' -o \
    -name '*.err' -o \
    -name '.DS_Store' -o \
    -name '._*' -o \
    -name 'Thumbs.db' \
  \)

  list_matches "Core Files To Copy" \( \
    -path "$ROOT_DIR/wp-example" -o \
    -path "$ROOT_DIR/testcase1" -o \
    -path "$ROOT_DIR/testcase2" -o \
    -path "$ROOT_DIR/testcase3" -o \
    -path "$ROOT_DIR/testcase4" -o \
    -path "$ROOT_DIR/testcase5" -o \
    -path "$ROOT_DIR/testcase6" -o \
    -path "$ROOT_DIR/testcase7" -o \
    -path "$ROOT_DIR/testcase8" -o \
    -path "$ROOT_DIR/testcase9" -o \
    -path "$ROOT_DIR/testcase10" -o \
    -path "$ROOT_DIR/testcase11" -o \
    -path "$ROOT_DIR/testcase12" -o \
    -path "$ROOT_DIR/testcase13" -o \
    -path "$ROOT_DIR/testcase14" -o \
    -path "$ROOT_DIR/testcase15" -o \
    -path "$ROOT_DIR/.gitignore" -o \
    -path "$ROOT_DIR/prepare_transfer.sh" \
  \)

  print_section "Done"
  echo "Use: cp -R testcase <server-path>"
}

case "$MODE" in
  clean)
    clean_runtime
    print_summary
    ;;
  check)
    print_summary
    ;;
  *)
    echo "Usage: bash prepare_transfer.sh [clean|check]" >&2
    exit 1
    ;;
esac
