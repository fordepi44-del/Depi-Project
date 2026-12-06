#!/usr/bin/env bash
# RedOps Copilot - Skills installer (Linux / macOS)
# Copies the RedOps skills into your personal Claude Code skills directory.
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)/skills"
DEST="$HOME/.claude/skills"

echo "RedOps Copilot - installing skills..."

if [ ! -d "$SRC" ]; then
  echo "ERROR: skills folder not found next to this script." >&2
  exit 1
fi

mkdir -p "$DEST"

for d in "$SRC"/redteam-*/; do
  name="$(basename "$d")"
  cp -r "$d" "$DEST/"
  echo "  installed $name"
done

echo
echo "Done. Skills are in: $DEST"
echo "Start Claude Code and they will be auto-discovered (or run /redteam-01-recon)."
echo "For the methodology RAG, see mcp/README.md"
