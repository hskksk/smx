#!/usr/bin/env bash
# peek.sh - smx peek (read-only attach) logic

smx_peek() {
  local profile="$1"
  local session="$2"

  smx_config_check "$profile" || return 1

  local host
  host=$(smx_config_host "$profile")

  if [[ -n "$session" ]]; then
    exec ssh -t "$host" "tmux attach-session -t '${session}' -r"
  else
    # Fetch session list and use fzf to select
    local sessions
    sessions=$(ssh "$host" "tmux ls 2>/dev/null | cut -d: -f1") || {
      echo "smx: no tmux sessions found on $profile ($host)" >&2
      return 1
    }

    if [[ -z "$sessions" ]]; then
      echo "smx: no tmux sessions on $profile ($host)" >&2
      return 1
    fi

    local selected
    if command -v fzf &>/dev/null; then
      selected=$(echo "$sessions" | fzf --prompt="Select session to peek > " --height=40% --reverse)
    else
      echo "Sessions on $profile:"
      echo "$sessions" | nl -ba
      printf "Select session number: "
      local num
      read -r num
      selected=$(echo "$sessions" | sed -n "${num}p")
    fi

    if [[ -z "$selected" ]]; then
      echo "smx: no session selected" >&2
      return 1
    fi

    exec ssh -t "$host" "tmux attach-session -t '${selected}' -r"
  fi
}

smx_sessions() {
  local profile="$1"

  smx_config_check "$profile" || return 1

  local host
  host=$(smx_config_host "$profile")

  ssh "$host" "tmux ls 2>/dev/null || echo '(no sessions)'"
}
