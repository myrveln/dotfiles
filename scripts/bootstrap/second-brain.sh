#!/usr/bin/env bash
set -euo pipefail

SECOND_BRAIN_DIR="$HOME/second-brain"
INSTRUCTIONS_DIR="$SECOND_BRAIN_DIR/instructions"
COPILOT_GLOBAL_DIR="$HOME/.copilot/instructions"

if [ ! -d "$SECOND_BRAIN_DIR" ]; then
  echo "Error: $SECOND_BRAIN_DIR does not exist. Clone your second-brain repository there first." >&2
  exit 1
fi

mkdir -p "$COPILOT_GLOBAL_DIR"

for file in "$INSTRUCTIONS_DIR"/*.instructions.md; do
  [ -e "$file" ] || continue
  ln -sf "$file" "$COPILOT_GLOBAL_DIR/$(basename "$file")"
  echo "Linked $(basename "$file") to $COPILOT_GLOBAL_DIR"
done
