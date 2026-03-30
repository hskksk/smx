#!/usr/bin/env bash
# peek.sh - smx peek (read-only attach) and sessions list

smx_peek() {
  local session="${1:-}"

  if [[ -n "$session" ]]; then
    exec tmux attach-session -t "$session" -r
  fi

  # No session specified: pick with fzf or numbered list
  local sessions
  sessions=$(tmux ls 2>/dev/null | cut -d: -f1) || {
    echo "smx: no tmux sessions" >&2
    return 1
  }

  if [[ -z "$sessions" ]]; then
    echo "smx: no tmux sessions" >&2
    return 1
  fi

  local selected
  if command -v fzf &>/dev/null; then
    selected=$(echo "$sessions" | fzf --prompt="Peek session > " --height=40% --reverse)
  else
    echo "Sessions:"
    echo "$sessions" | nl -ba
    read -rp "Select number: " num
    selected=$(echo "$sessions" | sed -n "${num}p")
  fi

  if [[ -z "$selected" ]]; then
    echo "smx: no session selected" >&2
    return 1
  fi

  exec tmux attach-session -t "$selected" -r
}

smx_sessions() {
  tmux ls 2>/dev/null || echo "(no sessions)"
}

smx_kill() {
  local session="${1:-}"

  if [[ -n "$session" ]]; then
    tmux kill-session -t "$session"
    return
  fi

  # No session specified: pick with fzf or numbered list
  local sessions
  sessions=$(tmux ls 2>/dev/null | cut -d: -f1) || {
    echo "smx: no tmux sessions" >&2
    return 1
  }

  if [[ -z "$sessions" ]]; then
    echo "smx: no tmux sessions" >&2
    return 1
  fi

  local selected
  if command -v fzf &>/dev/null; then
    selected=$(echo "$sessions" | fzf --prompt="Kill session > " --height=40% --reverse)
  else
    echo "Sessions:"
    echo "$sessions" | nl -ba
    read -rp "Select number: " num
    selected=$(echo "$sessions" | sed -n "${num}p")
  fi

  [[ -z "$selected" ]] && return 0
  tmux kill-session -t "$selected"
}
