#!/bin/bash
# Install Claude Code statusline (macOS)
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

mkdir -p "$CLAUDE_DIR"

# Symlink scripts
ln -sf "$SCRIPT_DIR/statusline.sh" "$CLAUDE_DIR/statusline.sh"
ln -sf "$SCRIPT_DIR/statusline-toggle.sh" "$CLAUDE_DIR/statusline-toggle.sh"
chmod +x "$SCRIPT_DIR/statusline.sh" "$SCRIPT_DIR/statusline-toggle.sh"

# Add statusLine config to settings.json
SETTINGS="$CLAUDE_DIR/settings.json"
if [ -f "$SETTINGS" ]; then
  # Merge statusLine into existing settings
  jq '. + {"statusLine": {"type": "command", "command": "~/.claude/statusline.sh"}}' "$SETTINGS" > "$SETTINGS.tmp" && mv "$SETTINGS.tmp" "$SETTINGS"
else
  echo '{"statusLine":{"type":"command","command":"~/.claude/statusline.sh"}}' | jq . > "$SETTINGS"
fi

echo "Installed:"
echo "  $CLAUDE_DIR/statusline.sh -> $SCRIPT_DIR/statusline.sh"
echo "  $CLAUDE_DIR/statusline-toggle.sh -> $SCRIPT_DIR/statusline-toggle.sh"
echo "  $SETTINGS updated"
echo ""
echo "Restart Claude Code to apply."
