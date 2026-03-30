#!/usr/bin/env bash
# connect.sh - smx connect logic (local tmux only)

smx_connect() {
  local profile="$1"

  smx_config_check "$profile" || return 1

  local session="$profile" # session name = profile name

  if ! tmux has-session -t "$session" 2>/dev/null; then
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
  fi

  exec tmux attach-session -t "$session"
}
