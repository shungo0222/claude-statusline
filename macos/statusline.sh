#!/bin/bash
# Claude Code status line - flat connected segments (macOS compatible)
# No Powerline font required. Compatible with bash 3.2+ and BSD grep.

# Manual toggle: touch ~/.claude/statusline-hide to hide, rm to show
[ -f "$HOME/.claude/statusline-hide" ] && exit 0

# Auto-hide on narrow terminals (e.g. mobile via tmux)
COLS=$(tput cols 2>/dev/null || echo 120)
[ "$COLS" -lt 60 ] && exit 0

DATA=$(cat)
DIR=$(echo "$DATA" | jq -r '.workspace.current_dir // "?"')
REMAINING=$(echo "$DATA" | jq -r '.context_window.remaining_percentage // empty')
MODEL=$(echo "$DATA" | jq -r '.model.display_name // "?"')
COST=$(echo "$DATA" | jq -r '.cost.total_cost_usd // empty')
USED_PCT=$(echo "$DATA" | jq -r '.context_window.used_percentage // empty')
TRANSCRIPT=$(echo "$DATA" | jq -r '.transcript_path // empty')

# Count messages from transcript
MSG_COUNT="0"
if [ -n "$TRANSCRIPT" ] && [ -f "$TRANSCRIPT" ]; then
  MSG_COUNT=$(grep -c '"type":"human"' "$TRANSCRIPT" 2>/dev/null) || true
  MSG_COUNT=$(echo "$MSG_COUNT" | tr -d '[:space:]')
  if [ "$MSG_COUNT" = "0" ]; then
    MSG_COUNT=$(grep -c '"role":"user"' "$TRANSCRIPT" 2>/dev/null) || true
    MSG_COUNT=$(echo "$MSG_COUNT" | tr -d '[:space:]')
  fi
fi
# Calculate session elapsed time from cost.total_duration_ms
DURATION_MS=$(echo "$DATA" | jq -r '.cost.total_duration_ms // empty')
if [ -n "$DURATION_MS" ] && [ "$DURATION_MS" != "0" ]; then
  ELAPSED=$((DURATION_MS / 1000))
  DAYS=$((ELAPSED / 86400))
  HOURS=$(( (ELAPSED % 86400) / 3600 ))
  MINS=$(( (ELAPSED % 3600) / 60 ))
  SECS=$((ELAPSED % 60))
  if [ $DAYS -gt 0 ]; then
    ELAPSED_TIME="${DAYS}d${HOURS}h${MINS}m"
  elif [ $HOURS -gt 0 ]; then
    ELAPSED_TIME="${HOURS}h${MINS}m${SECS}s"
  elif [ $MINS -gt 0 ]; then
    ELAPSED_TIME="${MINS}m${SECS}s"
  else
    ELAPSED_TIME="${SECS}s"
  fi
else
  ELAPSED_TIME=""
fi

# Get git branch
GIT_BRANCH=$(cd "$DIR" 2>/dev/null && git -c core.filemode=false -c advice.detachedHead=false rev-parse --abbrev-ref HEAD 2>/dev/null)

# Get git changed lines count (added + deleted) — POSIX compatible (no grep -P)
if [ -n "$GIT_BRANCH" ]; then
  GIT_STATS=$(cd "$DIR" 2>/dev/null && git -c core.filemode=false diff --shortstat 2>/dev/null)
  ADDED=$(echo "$GIT_STATS" | grep -o '[0-9]* insertion' | grep -o '[0-9]*' || echo "0")
  DELETED=$(echo "$GIT_STATS" | grep -o '[0-9]* deletion' | grep -o '[0-9]*' || echo "0")
  CHANGED=$((ADDED + DELETED))
  if [ "$CHANGED" -gt 0 ]; then
    GIT_CHANGES="+$ADDED/-$DELETED"
  else
    GIT_CHANGES=""
  fi
else
  GIT_CHANGES=""
fi

# Shorten home directory to ~ and truncate to last 2 components
DIR="${DIR/#$HOME/~}"
DEPTH=$(echo "$DIR" | tr '/' '\n' | wc -l)
if [ "$DEPTH" -gt 3 ]; then
  DIR="…/$(echo "$DIR" | rev | cut -d'/' -f1-2 | rev)"
fi

# Round cost to 2 decimal places
if [ -n "$COST" ] && [ "$COST" != "0" ]; then
  COST=$(printf '%.2f' "$COST")
fi

# Determine context colors
if [ -n "$REMAINING" ]; then
  if [ "$REMAINING" -gt 50 ] 2>/dev/null; then
    CTX_BG="48;5;35"
  elif [ "$REMAINING" -gt 20 ] 2>/dev/null; then
    CTX_BG="43"
  else
    CTX_BG="41"
  fi
  CTX_TEXT="${REMAINING}%"
else
  CTX_BG="100"
  CTX_TEXT="--"
fi

# Determine last segment
if [ -n "$COST" ] && [ "$COST" != "0" ] && [ "$COST" != "0.00" ]; then
  HAS_COST=1
else
  HAS_COST=0
fi

# === Flat connected segments ===

# Session time (yellow bg)
if [ -n "$ELAPSED_TIME" ]; then
  printf '\033[1;97;43m %s ' "$ELAPSED_TIME"
fi

# Directory (blue bg)
printf '\033[1;97;44m %s ' "$DIR"

# Git branch (cyan bg)
if [ -n "$GIT_BRANCH" ]; then
  printf '\033[1;97;46m %s ' "$GIT_BRANCH"

  # Git changes (orange bg)
  if [ -n "$GIT_CHANGES" ]; then
    printf '\033[1;97;48;5;208m %s ' "$GIT_CHANGES"
  fi
fi

# Message count (dark purple bg)
if [ -n "$MSG_COUNT" ] && [ "$MSG_COUNT" != "0" ]; then
  printf '\033[1;97;48;5;97m %smsg ' "$MSG_COUNT"
fi

# Model (magenta bg)
printf '\033[1;97;45m %s ' "$MODEL"

# Context (color varies)
printf '\033[1;97;%sm %s ' "$CTX_BG" "$CTX_TEXT"

# Cost (cyan bg)
if [ "$HAS_COST" = "1" ]; then
  printf '\033[1;97;46m $%s ' "$COST"
fi

# Reset
printf '\033[0m'
