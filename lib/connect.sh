#!/usr/bin/env bash
# connect.sh - smx connect logic

smx_connect() {
  local profile="$1"

  smx_config_check "$profile" || return 1

  local host
  host=$(smx_config_host "$profile")

  local session="${SMX_SESSION_NAME:-$(hostname -s)}"

  # Build window setup commands from profile windows config
  local windows_json
  windows_json=$(smx_config_windows "$profile")

  local window_setup=""
  if [[ -n "$windows_json" ]] && [[ "$windows_json" != "[]" ]] && [[ "$windows_json" != "null" ]]; then
    window_setup=$(python3 - "$session" "$windows_json" <<'PYEOF'
import sys, json

session = sys.argv[1]
windows = json.loads(sys.argv[2])

if not windows:
    sys.exit(0)

lines = []
# First window created with new-session
first = windows[0]
first_name = first.get("name", "shell")
first_dir = first.get("dir", "~")
lines.append(f'tmux new-session -d -s "{session}" -n "{first_name}" -c "{first_dir}"')

# Remaining windows
for w in windows[1:]:
    name = w.get("name", "shell")
    d = w.get("dir", "~")
    lines.append(f'tmux new-window -t "{session}" -n "{name}" -c "{d}"')

# Select first window
lines.append(f'tmux select-window -t "{session}:0"')

print('\n'.join(lines))
PYEOF
    )
  fi

  # Default: create session with a single shell window
  if [[ -z "$window_setup" ]]; then
    window_setup="tmux new-session -d -s \"${session}\""
  fi

  # Remote script: create session if not exists, then attach
  local remote_script
  remote_script=$(cat <<SCRIPT
SESSION="${session}"
if ! tmux has-session -t "\$SESSION" 2>/dev/null; then
${window_setup}
fi
exec tmux attach-session -t "\$SESSION"
SCRIPT
)

  exec ssh -t "$host" "$remote_script"
}
