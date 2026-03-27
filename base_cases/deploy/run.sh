#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ARTIFACT_DIR="${ARTIFACT_DIR:-$SCRIPT_DIR/artifacts}"
SOURCE_DIR="${SOURCE_DIR:-/root/文档/warp-parse/warp-parse/target/release}"
DEST_DIR="${DEST_DIR:-/usr/bin}"
BINARIES=(wparse wproj wpgen wprescue)

mkdir -p "$ARTIFACT_DIR"

if [ "$(id -u)" -eq 0 ]; then
  SUDO=""
else
  SUDO="sudo"
fi

printf '
========== BASE-DEPLOY ==========
'
printf 'source_dir: %s
' "$SOURCE_DIR"
printf 'dest_dir:   %s
' "$DEST_DIR"

if [ ! -d "$SOURCE_DIR" ]; then
  echo "missing source dir: $SOURCE_DIR"
  exit 1
fi

for bin in "${BINARIES[@]}"; do
  src="$SOURCE_DIR/$bin"
  dst="$DEST_DIR/$bin"

  if [ ! -f "$src" ]; then
    echo "missing binary file: $src"
    exit 1
  fi

  printf '
[copy] %s -> %s
' "$src" "$dst"
  $SUDO cp -f "$src" "$dst"
  $SUDO chmod 755 "$dst"

  ls -l "$dst" | tee -a "$ARTIFACT_DIR/deploy.log"
done

printf '
-- verify --
'
for bin in "${BINARIES[@]}"; do
  ls -l "$DEST_DIR/$bin" | tee -a "$ARTIFACT_DIR/deploy.log"
  command -v "$bin" | tee -a "$ARTIFACT_DIR/deploy.log" || true
done

printf '
[BASE-DEPLOY] PASS 四个二进制程序已从 %s 部署到 %s
' "$SOURCE_DIR" "$DEST_DIR"
