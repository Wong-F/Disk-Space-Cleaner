#!/usr/bin/env bash
# Quick volume overview. Usage: scan-volume.sh /mount/point
set -euo pipefail

MOUNT="${1:?Usage: scan-volume.sh /mount/point}"
TOPN="${2:-15}"

if [[ ! -d "$MOUNT" ]]; then
  echo "Mount not found: $MOUNT" >&2
  exit 1
fi

platform="$(uname -s | tr '[:upper:]' '[:lower:]')"
home="${HOME:-}"

echo "=== Volume: $MOUNT ($platform) ==="
df -hP "$MOUNT" 2>/dev/null || df -h "$MOUNT"

echo
echo "--- Top entries (max $TOPN) ---"
du -sh "$MOUNT"/* 2>/dev/null | sort -hr | head -n "$TOPN" || true

if [[ "$platform" == "darwin" || "$platform" == "linux" ]]; then
  echo
  echo "--- Known user caches ---"
  declare -A checks=(
    ["~/.cache"]="$HOME/.cache"
    ["~/.npm"]="$HOME/.npm"
    ["~/.ollama"]="$HOME/.ollama"
    ["pip cache"]="$HOME/.cache/pip"
  )
  if [[ "$platform" == "darwin" ]]; then
    checks["Library/Caches"]="$HOME/Library/Caches"
    checks["Xcode DerivedData"]="$HOME/Library/Developer/Xcode/DerivedData"
    checks["Cursor db"]="$HOME/Library/Application Support/Cursor/User/globalStorage/state.vscdb"
  else
    checks["apt cache"]="/var/cache/apt/archives"
    checks["Cursor db"]="$HOME/.config/Cursor/User/globalStorage/state.vscdb"
  fi
  for name in "${!checks[@]}"; do
    p="${checks[$name]}"
    [[ -e "$p" ]] && du -sh "$p" 2>/dev/null | awk -v n="$name" '{print n ": " $1}'
  done
fi
