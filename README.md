# claude-statusline

A Powerline-style status line for [Claude Code](https://docs.anthropic.com/en/docs/claude-code) showing session metrics at a glance.

```
 3m20s  …/workspaces/work  main  +10/-5  12msg  Opus  80%  $0.05
```

## Segments

| Segment | Color | Description |
|---------|-------|-------------|
| Elapsed time | Yellow | Session duration (`3m20s`, `1h15m30s`, `2d3h10m`) |
| Directory | Blue | Current working directory (truncated to last 2 components) |
| Git branch | Cyan | Current branch name (hidden outside git repos) |
| Git changes | Orange | Lines added/removed: `+10/-5` (hidden when clean) |
| Messages | Purple | Number of user messages in the session |
| Model | Magenta | Active model name (Opus, Sonnet, Haiku) |
| Context | Green/Yellow/Red | Context window remaining (green >50%, yellow >20%, red <=20%) |
| Cost | Cyan | API-equivalent session cost in USD (hidden when $0) |

## Installation

```bash
git clone https://github.com/shungo0222/claude-statusline.git ~/workspaces/personal/claude-statusline
cd ~/workspaces/personal/claude-statusline
./install.sh
```

The install script:
- Symlinks `statusline.sh` and `statusline-toggle.sh` into `~/.claude/`
- Adds the `statusLine` config to `~/.claude/settings.json`

Restart Claude Code to apply.

### Requirements

- Claude Code
- `jq`
- A terminal with Powerline font support

## Toggle Visibility

### Automatic

The status line auto-hides when terminal width is less than 60 columns (e.g., mobile access via tmux).

### Manual

```bash
~/.claude/statusline-toggle.sh
```

Run once to hide, run again to show. This creates/removes `~/.claude/statusline-hide` as a flag file.

## Uninstall

Remove the symlinks and the settings entry:

```bash
rm ~/.claude/statusline.sh ~/.claude/statusline-toggle.sh ~/.claude/statusline-hide
# Then remove the "statusLine" key from ~/.claude/settings.json
```
