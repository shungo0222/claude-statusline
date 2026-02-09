# claude-statusline

A status line for [Claude Code](https://docs.anthropic.com/en/docs/claude-code) showing session metrics at a glance.

Environment-specific variants are provided under `linux/` and `macos/`.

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

## Verified Environments

| Environment | Shell | grep | Font |
|-------------|-------|------|------|
| Linux (Ubuntu) | bash 5.x | GNU grep (`grep -oP`) | Powerline font required |
| macOS (Apple Silicon) | bash 3.2 | BSD grep (POSIX only) | Standard font (no Powerline needed) |

## Design Differences

- **Linux** — Powerline-style connected segments using triangle separators (U+E0B0) and round caps (U+E0B4, U+E0B6). Requires a Powerline-patched font in your terminal.
- **macOS** — Flat connected segments with no special characters. Colored blocks are placed directly adjacent to each other with no gaps or separators. Works with any font.

## Linux Installation

### Requirements

- bash 5.x (or 4.0+ for `$'\ue0b0'` Unicode escapes)
- GNU grep (for `-oP` flag)
- `jq`
- A terminal with a Powerline-patched font

### Install

```bash
git clone https://github.com/shungo0222/claude-statusline.git ~/claude-statusline
cd ~/claude-statusline/linux
./install.sh
```

The install script:
- Symlinks `statusline.sh` and `statusline-toggle.sh` into `~/.claude/`
- Adds the `statusLine` config to `~/.claude/settings.json`

Restart Claude Code to apply.

### Toggle Visibility

The status line auto-hides when terminal width is less than 60 columns.

```bash
~/.claude/statusline-toggle.sh    # run once to hide, again to show
```

### Uninstall

```bash
rm ~/.claude/statusline.sh ~/.claude/statusline-toggle.sh ~/.claude/statusline-hide
jq 'del(.statusLine)' ~/.claude/settings.json > /tmp/settings.tmp && mv /tmp/settings.tmp ~/.claude/settings.json
```

## macOS Installation

### Requirements

- bash 3.2+ (ships with macOS)
- BSD grep (ships with macOS)
- `jq` (`brew install jq`)
- Any terminal font (no Powerline needed)

### Install

```bash
git clone https://github.com/shungo0222/claude-statusline.git ~/claude-statusline
cd ~/claude-statusline/macos
./install.sh
```

The install script:
- Symlinks `statusline.sh` and `statusline-toggle.sh` into `~/.claude/`
- Adds the `statusLine` config to `~/.claude/settings.json`

Restart Claude Code to apply.

### Toggle Visibility

The status line auto-hides when terminal width is less than 60 columns.

```bash
~/.claude/statusline-toggle.sh    # run once to hide, again to show
```

### Uninstall

```bash
rm ~/.claude/statusline.sh ~/.claude/statusline-toggle.sh ~/.claude/statusline-hide
jq 'del(.statusLine)' ~/.claude/settings.json > /tmp/settings.tmp && mv /tmp/settings.tmp ~/.claude/settings.json
```
