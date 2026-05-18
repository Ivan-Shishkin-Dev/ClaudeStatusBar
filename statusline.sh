#!/usr/bin/env bash
# Claude Code status line script
# Reads JSON from stdin, outputs a single formatted status line

input=$(cat)

# ── ANSI color helpers ──────────────────────────────────────────────────────
RESET="\033[0m"
BOLD="\033[1m"
DIM="\033[2m"

FG_WHITE="\033[97m"
FG_CYAN="\033[36m"
FG_BRIGHT_CYAN="\033[96m"
FG_GREEN="\033[32m"
FG_BRIGHT_GREEN="\033[92m"
FG_YELLOW="\033[33m"
FG_ORANGE="\033[38;5;208m"
FG_RED="\033[31m"
FG_MAGENTA="\033[35m"
FG_BLUE="\033[34m"
FG_BRIGHT_BLUE="\033[94m"
FG_GRAY="\033[90m"

# ── 1. Current working directory ────────────────────────────────────────────
cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
if [ -z "$cwd" ]; then
  cwd=$(pwd)
fi
# Shorten home dir to ~
cwd="${cwd/#$HOME/~}"

# ── 2. Model name + effort/reasoning level ──────────────────────────────────
model_display=$(echo "$input" | jq -r '.model.display_name // empty')
model_id=$(echo "$input" | jq -r '.model.id // empty')
if [ -z "$model_display" ]; then
  model_display="$model_id"
fi
# Shorten common model names for brevity
model_short=$(echo "$model_display" | sed -e 's/Claude //')

# Read the live effort level from the piped JSON (`.effort.level` reflects
# mid-session /effort changes). Fall back to a static `effortLevel` in
# settings.json for older Claude Code versions or models without the field.
effort=$(echo "$input" | jq -r '.effort.level // empty')
if [ -z "$effort" ]; then
  settings_file="$HOME/.claude/settings.json"
  if [ -f "$settings_file" ]; then
    effort=$(jq -r '.effortLevel // empty' "$settings_file" 2>/dev/null)
  fi
fi

model_str="$model_short"
if [ -n "$effort" ]; then
  # Capitalize first letter
  effort_cap="$(tr '[:lower:]' '[:upper:]' <<< "${effort:0:1}")${effort:1}"
  model_str="$model_short ($effort_cap)"
fi

# ── 3. Context window usage ─────────────────────────────────────────────────
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
if [ -n "$used_pct" ]; then
  used_pct_int=$(printf "%.0f" "$used_pct")
  ctx_str="${used_pct_int}%"
  # Color based on usage level
  if [ "$used_pct_int" -ge 80 ]; then
    ctx_color="$FG_RED"
  elif [ "$used_pct_int" -ge 50 ]; then
    ctx_color="$FG_ORANGE"
  elif [ "$used_pct_int" -ge 25 ]; then
    ctx_color="$FG_YELLOW"
  else
    ctx_color="$FG_GREEN"
  fi
else
  ctx_str="--"
  ctx_color="$FG_GRAY"
fi

# ── 4. Git branch ───────────────────────────────────────────────────────────
git_branch=""
project_dir=$(echo "$input" | jq -r '.workspace.project_dir // .workspace.current_dir // .cwd // empty')
if [ -n "$project_dir" ] && [ -d "$project_dir" ]; then
  git_branch=$(git -C "$project_dir" branch --show-current 2>/dev/null)
  # Also try worktree branch from JSON
  if [ -z "$git_branch" ]; then
    git_branch=$(echo "$input" | jq -r '.worktree.branch // empty')
  fi
fi

# ── 5. Daily usage with progress bar via ccusage ───────────────────────────
# Build a compact 10-char progress bar  [████░░░░░░]
make_bar() {
  local pct="$1"
  local width=10
  local filled=$(( pct * width / 100 ))
  local empty=$(( width - filled ))
  local bar=""
  for ((i=0; i<filled; i++)); do bar="${bar}█"; done
  for ((i=0; i<empty; i++)); do bar="${bar}░"; done
  echo "$bar"
}

daily_str=""
daily_pct=""

# Try ccusage statusline first (fast, precomputed)
# Read rate_limits from the JSON Claude Code provides
if true; then
  five_pct=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
  week_pct=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
  if [ -n "$five_pct" ] || [ -n "$week_pct" ]; then
    parts=""
    if [ -n "$five_pct" ]; then
      fp_used=$(printf "%.0f" "$five_pct")
      fp_left=$(( 100 - fp_used ))
      fp_bar=$(make_bar "$fp_left")
      parts="5h:[${fp_bar}]${fp_left}% left"
    fi
    if [ -n "$week_pct" ]; then
      wp_used=$(printf "%.0f" "$week_pct")
      wp_left=$(( 100 - wp_used ))
      wp_bar=$(make_bar "$wp_left")
      [ -n "$parts" ] && parts="$parts  "
      parts="${parts}7d:[${wp_bar}]${wp_left}% left"
    fi
    daily_str="$parts"
  fi
fi

# ── Assemble the status line ─────────────────────────────────────────────────
# Format:  📁 ~/path/to/dir  |  model (effort)  |  ctx 42%  |  branch  |  usage
SEP="${FG_GRAY} | ${RESET}"

# Directory segment
dir_seg="${BOLD}${FG_BRIGHT_BLUE}${cwd}${RESET}"

# Model segment
model_seg="${FG_MAGENTA}${model_str}${RESET}"

# Context segment
ctx_seg="${ctx_color}Context: ${ctx_str}${RESET}"

# Build output
out="${dir_seg}${SEP}${model_seg}${SEP}${ctx_seg}"

# Git branch (optional)
if [ -n "$git_branch" ]; then
  branch_seg="${FG_BRIGHT_GREEN}${git_branch}${RESET}"
  out="${out}${SEP}${branch_seg}"
fi

# Daily usage (optional)
if [ -n "$daily_str" ]; then
  daily_seg="${FG_YELLOW}${daily_str}${RESET}"
  out="${out}${SEP}${daily_seg}"
fi

printf '%b\n' "$out"
