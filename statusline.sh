#!/bin/bash
# Claude Code status line - connected Powerline segments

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

# Get git changed lines count (added + deleted)
if [ -n "$GIT_BRANCH" ]; then
  GIT_STATS=$(cd "$DIR" 2>/dev/null && git -c core.filemode=false diff --shortstat 2>/dev/null)
  ADDED=$(echo "$GIT_STATS" | grep -oP '\d+(?= insertion)' || echo "0")
  DELETED=$(echo "$GIT_STATS" | grep -oP '\d+(?= deletion)' || echo "0")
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

# Powerline characters
SEP=$'\ue0b0'    # right-pointing triangle (transition between segments)
CAP_L=$'\ue0b6'  # left round cap
CAP_R=$'\ue0b4'  # right round cap

# Determine context colors and build progress bar
if [ -n "$REMAINING" ]; then
  if [ "$REMAINING" -gt 50 ] 2>/dev/null; then
    CTX_BG="48;5;35"; CTX_FG="38;5;35"
  elif [ "$REMAINING" -gt 20 ] 2>/dev/null; then
    CTX_BG="43"; CTX_FG="33"
  else
    CTX_BG="41"; CTX_FG="31"
  fi
  CTX_TEXT="${REMAINING}%"
else
  CTX_BG="100"; CTX_FG="90"
  CTX_TEXT="--"
fi

# Determine last segment
if [ -n "$COST" ] && [ "$COST" != "0" ] && [ "$COST" != "0.00" ]; then
  HAS_COST=1
else
  HAS_COST=0
fi

# === Left round cap + session time (yellow bg) ===
if [ -n "$ELAPSED_TIME" ]; then
  printf '\033[33m%s\033[1;97;43m %s ' "$CAP_L" "$ELAPSED_TIME"
  PREV_FG="33"
else
  printf '\033[34m%s' "$CAP_L"
  PREV_FG="34"
fi

# === Transition to directory (prev -> blue) ===
printf '\033[0;%s;44m%s\033[1;97m %s ' "$PREV_FG" "$SEP" "$DIR"

# === Git branch segment (blue -> cyan bg=46) ===
if [ -n "$GIT_BRANCH" ]; then
  printf '\033[0;34;46m%s\033[1;97m %s ' "$SEP" "$GIT_BRANCH"
  PREV_BG="46"; PREV_FG="36"

  # === Git changes segment (cyan -> orange bg=48;5;208) ===
  if [ -n "$GIT_CHANGES" ]; then
    printf '\033[0;36;48;5;208m%s\033[1;97m %s ' "$SEP" "$GIT_CHANGES"
    PREV_BG="48;5;208"; PREV_FG="38;5;208"
  fi
else
  PREV_BG="44"; PREV_FG="34"
fi

# === Message count segment (prev -> dark purple bg=48;5;97) ===
if [ -n "$MSG_COUNT" ] && [ "$MSG_COUNT" != "0" ]; then
  printf '\033[0;%s;48;5;97m%s\033[1;97m %smsg ' "$PREV_FG" "$SEP" "$MSG_COUNT"
  PREV_FG="38;5;97"
fi

# === Transition to model (prev -> magenta) ===
printf '\033[0;%s;45m%s\033[1;97m %s ' "$PREV_FG" "$SEP" "$MODEL"

# === Transition to context (magenta -> ctx color) ===
printf '\033[0;35;%sm%s\033[1;97m %s ' "$CTX_BG" "$SEP" "$CTX_TEXT"

# === Cost segment or end cap ===
if [ "$HAS_COST" = "1" ]; then
  # Transition to cost (ctx -> cyan bg=46)
  printf '\033[0;%s;46m%s\033[0;1;97;46m $%s ' "$CTX_FG" "$SEP" "$COST"
  # Right round cap
  printf '\033[0;36m%s\033[0m' "$CAP_R"
else
  # Right round cap on context
  printf '\033[0;%sm%s\033[0m' "$CTX_FG" "$CAP_R"
fi
