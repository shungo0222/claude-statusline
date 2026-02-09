#!/bin/bash
# Toggle Claude Code status line visibility
HIDE_FILE="$HOME/.claude/statusline-hide"
if [ -f "$HIDE_FILE" ]; then
  rm "$HIDE_FILE"
  echo "Status line: ON"
else
  touch "$HIDE_FILE"
  echo "Status line: OFF"
fi
