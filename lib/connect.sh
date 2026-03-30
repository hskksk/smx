#!/usr/bin/env bash
# connect.sh - smx connect logic (local tmux only)

smx_create_session() {
  local profile="$1"
  local session="$profile"
  local first=1
  while IFS=$'\t' read -r name dir; do
    dir="${dir:-~}"
    dir="${dir/#\~/$HOME}"
    if ((first)); then
      tmux new-session -d -s "$session" -n "$name" -c "$dir"
      first=0
    else
      tmux new-window -t "$session" -n "$name" -c "$dir"
    fi
  done < <(smx_config_windows "$profile")

  # Fallback if no windows were defined
  if ((first)); then
    tmux new-session -d -s "$session"
  else
    tmux select-window -t "${session}:1"
  fi
}

smx_connect() {
  local profile="$1"

  smx_config_check "$profile" || return 1

  local session="$profile" # session name = profile name

  if ! tmux has-session -t "$session" 2>/dev/null; then
    smx_create_session "$profile"
  fi

  exec tmux attach-session -t "$session"
}

smx_reset() {
  local profile="$1"

  smx_config_check "$profile" || return 1

  tmux kill-session -t "$profile" 2>/dev/null || true
  smx_create_session "$profile"
  echo "smx: session '$profile' reset"
}
