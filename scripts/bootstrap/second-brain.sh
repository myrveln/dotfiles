#!/usr/bin/env bash
set -euo pipefail

SECOND_BRAIN_DIR="$HOME/second-brain"
SOURCE_FILE="$SECOND_BRAIN_DIR/instructions/second-brain.instructions.md"
VSCODE_PROMPTS_DIR="$HOME/Library/Application Support/Code/User/prompts"
COPILOT_GLOBAL_DIR="$HOME/.copilot/instructions"

if [ ! -d "$SECOND_BRAIN_DIR" ]; then
  echo "Error: $SECOND_BRAIN_DIR does not exist. Clone your second-brain repository there first." >&2
  exit 1
fi

if [ ! -f "$SOURCE_FILE" ]; then
  echo "Error: $SOURCE_FILE not found." >&2
  exit 1
fi

mkdir -p "$VSCODE_PROMPTS_DIR" "$COPILOT_GLOBAL_DIR"

ln -sf "$SOURCE_FILE" "$VSCODE_PROMPTS_DIR/second-brain.instructions.md"
ln -sf "$SOURCE_FILE" "$COPILOT_GLOBAL_DIR/second-brain.instructions.md"

echo "Linked second-brain global instructions."
