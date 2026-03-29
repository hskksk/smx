#!/usr/bin/env bash
# config.sh - Profile loading for smx (pure bash, no Python)

SMX_CONFIG_FILE="${SMX_CONFIG:-${HOME}/.config/smx/profiles.toml}"

smx_config_list() {
  if [[ ! -f "$SMX_CONFIG_FILE" ]]; then
    echo "smx: config file not found: $SMX_CONFIG_FILE" >&2
    return 1
  fi
  grep -E '^\[[^]]+\]' "$SMX_CONFIG_FILE" | tr -d '[]'
}

smx_config_check() {
  local profile="$1"
  if [[ ! -f "$SMX_CONFIG_FILE" ]]; then
    echo "smx: config file not found: $SMX_CONFIG_FILE" >&2
    return 1
  fi
  if ! grep -qE "^\[${profile}\]$" "$SMX_CONFIG_FILE"; then
    echo "smx: profile not found: $profile" >&2
    return 1
  fi
}

# Print a human-readable summary of one profile's windows
smx_config_show() {
  local profile="$1"
  smx_config_check "$profile" || return 1
  echo "[$profile]"
  while IFS=$'\t' read -r name dir; do
    printf '  %-12s %s\n' "$name" "$dir"
  done < <(smx_config_windows "$profile")
}

# Output each window as "name<TAB>dir", one per line
smx_config_windows() {
  local profile="$1"
  local in_section=0 in_windows=0

  while IFS= read -r line; do
    # Section header
    if [[ "$line" =~ ^\[([^\]]+)\]$ ]]; then
      if [[ "${BASH_REMATCH[1]}" == "$profile" ]]; then
        in_section=1
      else
        in_section=0
      fi
      in_windows=0
      continue
    fi

    (( in_section == 0 )) && continue

    # Start of windows array
    if [[ "$line" =~ ^[[:space:]]*windows[[:space:]]*= ]]; then
      in_windows=1
      continue
    fi

    (( in_windows == 0 )) && continue

    # End of array
    if [[ "$line" =~ ^[[:space:]]*\] ]]; then
      in_windows=0
      continue
    fi

    # Parse inline table: { name = "...", dir = "..." }
    local name="" dir=""
    [[ "$line" =~ name[[:space:]]*=[[:space:]]*\"([^\"]+)\" ]] && name="${BASH_REMATCH[1]}"
    [[ "$line" =~ dir[[:space:]]*=[[:space:]]*\"([^\"]+)\" ]]  && dir="${BASH_REMATCH[1]}"
    [[ -n "$name" ]] && printf '%s\t%s\n' "$name" "$dir"
  done < "$SMX_CONFIG_FILE"
}
