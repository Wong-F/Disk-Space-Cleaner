#!/usr/bin/env bash
# Install disk-space-cleanup skill for Claude Code
set -euo pipefail

SKILL_NAME="${SKILL_NAME:-disk-space-cleanup}"
SOURCE="$(cd "$(dirname "$0")" && pwd)"
TARGET="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}/$SKILL_NAME"
FORCE=false

while [[ $# -gt 0 ]]; do
  case "$1" in
    -f|--force) FORCE=true; shift ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done

for item in SKILL.md references scripts; do
  [[ -e "$SOURCE/$item" ]] || { echo "Missing: $item"; exit 1; }
done

if [[ -d "$TARGET" ]] && ! $FORCE; then
  echo "Skill exists: $TARGET"
  echo "Re-run with --force to overwrite."
  exit 1
fi

mkdir -p "$TARGET"
cp "$SOURCE/SKILL.md" "$TARGET/"
cp -R "$SOURCE/references" "$SOURCE/scripts" "$TARGET/"
chmod +x "$TARGET/scripts/"*.sh 2>/dev/null || true

echo "Installed to: $TARGET"
echo "Claude Code: use AskUserQuestion for multi-select steps"
echo "Invoke: /disk-space-cleanup"
