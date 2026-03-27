#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ARTIFACT_DIR="${ARTIFACT_DIR:-$SCRIPT_DIR/artifacts}"
DEST_DIR="${DEST_DIR:-/usr/bin}"
BINARIES=(wparse wproj wpgen wprescue)

mkdir -p "$ARTIFACT_DIR"

if [ "$(id -u)" -eq 0 ]; then
  SUDO=""
else
  SUDO="sudo"
fi

printf '\n========== BASE-UNINSTALL ==========\n'
printf 'Remove binaries from %s\n' "$DEST_DIR"

for bin in "${BINARIES[@]}"; do
  printf '\n[remove] %s/%s\n' "$DEST_DIR" "$bin"
  $SUDO rm -f "$DEST_DIR/$bin"

  if [ -e "$DEST_DIR/$bin" ]; then
    echo "failed to remove: $DEST_DIR/$bin"
    exit 1
  fi

  if command -v "$bin" >/dev/null 2>&1; then
    printf '[check] %s still resolves to %s\n' "$bin" "$(command -v "$bin")" | tee -a "$ARTIFACT_DIR/uninstall.log"
  else
    printf '[check] %s not found\n' "$bin" | tee -a "$ARTIFACT_DIR/uninstall.log"
  fi
done

printf '\n[BASE-UNINSTALL] PASS 四个二进制程序已从 %s 删除\n' "$DEST_DIR"
