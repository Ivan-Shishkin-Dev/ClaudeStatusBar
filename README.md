# ClaudeStatusBar

A custom status line for [Claude Code](https://claude.com/claude-code) that shows your working directory, model + effort level, context window usage, git branch, and remaining 5-hour / 7-day rate limits — all in one colored line at the bottom of the terminal.

![preview](preview.png)

From left to right:
- **Working directory** (bright blue) — current path, with `$HOME` shortened to `~`
- **Model + effort** (magenta) — e.g. `Opus 4.7 (Xhigh)`, pulled from `~/.claude/settings.json`
- **Context** (green → yellow → orange → red) — percentage of the context window used
- **Git branch** (bright green) — current branch when inside a repo
- **Rate limits** (yellow) — 5-hour and 7-day windows with a 10-char progress bar showing how much is left

## Requirements

- `bash`
- [`jq`](https://jqlang.github.io/jq/) — used to parse the JSON Claude Code pipes into the script
- A terminal that supports 256-color ANSI escapes
- [Claude Code](https://claude.com/claude-code) installed (this creates the `~/.claude/` directory the first time you run it)

Install `jq` if you don't already have it:

```bash
# macOS
brew install jq

# Debian / Ubuntu
sudo apt install jq
```

## Install

1. Make sure `~/.claude/` exists (it does after you've launched Claude Code at least once; otherwise `mkdir -p ~/.claude`).
2. Download the script:

   ```bash
   curl -o ~/.claude/statusline.sh https://raw.githubusercontent.com/Ivan-Shishkin-Dev/ClaudeStatusBar/main/statusline.sh
   chmod +x ~/.claude/statusline.sh
   ```

3. Wire it up in `~/.claude/settings.json`. **If the file already exists**, merge this block in alongside your existing keys — don't overwrite the whole file:

   ```json
   {
     "statusLine": {
       "type": "command",
       "command": "bash ~/.claude/statusline.sh"
     }
   }
   ```

4. Restart Claude Code. The bar will appear at the bottom of the terminal.

### Optional: show effort level

The `(Xhigh)` / `(High)` tag next to the model name is read from a custom `effortLevel` field in `~/.claude/settings.json`:

```json
{
  "effortLevel": "xhigh"
}
```

If the field isn't present the script just omits the tag — everything else still works.

## Customizing

Everything lives in a single file — `statusline.sh`. Colors are defined at the top as ANSI escape variables, and the final line is assembled at the bottom under `Assemble the status line`. Reorder segments, swap colors, or drop sections you don't want.
