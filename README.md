# ClaudeStatusBar

A custom status line for [Claude Code](https://claude.com/claude-code) that shows your working directory, model + effort level, context window usage, git branch, and remaining 5-hour / 7-day rate limits — all in one colored line at the bottom of the terminal.

![preview](preview.png)

From left to right:
- **Working directory** (bright blue) — current path, with `$HOME` shortened to `~`
- **Model + effort** (magenta) — e.g. `Opus 4.7 (Xhigh)`, pulled from `~/.claude/settings.json`
- **Context** (green → yellow → orange → red) — percentage of the context window used
- **Git branch** (bright green) — current branch when inside a repo
- **Rate limits** (yellow) — 5-hour and 7-day windows with a 10-char progress bar showing how much is left

## Install

Drop the script into your Claude config directory:

```bash
curl -o ~/.claude/statusline.sh https://raw.githubusercontent.com/Ivan-Shishkin-Dev/ClaudeStatusBar/main/statusline.sh
chmod +x ~/.claude/statusline.sh
```

Then wire it up in `~/.claude/settings.json`:

```json
{
  "statusLine": {
    "type": "command",
    "command": "bash ~/.claude/statusline.sh"
  }
}
```

Restart Claude Code and the bar will appear at the bottom of the terminal.

## Requirements

- `bash`
- `jq` (used to parse the JSON Claude Code pipes into the script)
- A terminal that supports 256-color ANSI escapes

## Customizing

Everything lives in a single file — `statusline.sh`. Colors are defined at the top as ANSI escape variables, and the final line is assembled at the bottom under `Assemble the status line`. Reorder segments, swap colors, or drop sections you don't want.
