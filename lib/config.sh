#!/usr/bin/env bash
# config.sh - Profile loading for smx

SMX_CONFIG_FILE="${SMX_CONFIG:-${HOME}/.config/smx/profiles}"

# Parse TOML using python3's tomllib (3.11+) or tomli fallback
_parse_toml() {
  local file="$1"
  local profile="$2"
  local field="$3"

  python3 - "$file" "$profile" "$field" <<'PYEOF'
import sys

def load_toml(path):
    try:
        import tomllib
        with open(path, "rb") as f:
            return tomllib.load(f)
    except ImportError:
        pass
    try:
        import tomli
        with open(path, "rb") as f:
            return tomli.load(f)
    except ImportError:
        pass
    # Minimal fallback: parse simple key=value under [section]
    import re
    data = {}
    section = None
    with open(path) as f:
        for line in f:
            line = line.strip()
            m = re.match(r'^\[([^\]]+)\]$', line)
            if m:
                section = m.group(1)
                data[section] = {}
                continue
            if section and '=' in line and not line.startswith('#'):
                k, _, v = line.partition('=')
                data[section][k.strip()] = v.strip().strip('"').strip("'")
    return data

path, profile, field = sys.argv[1], sys.argv[2], sys.argv[3]
try:
    data = load_toml(path)
    if profile not in data:
        sys.exit(1)
    val = data[profile].get(field, "")
    if isinstance(val, list):
        import json
        print(json.dumps(val))
    else:
        print(val)
except Exception as e:
    print(f"Error: {e}", file=sys.stderr)
    sys.exit(1)
PYEOF
}

# Get the host for a profile
smx_config_host() {
  local profile="$1"
  _parse_toml "$SMX_CONFIG_FILE" "$profile" "host"
}

# Get windows JSON array for a profile
smx_config_windows() {
  local profile="$1"
  _parse_toml "$SMX_CONFIG_FILE" "$profile" "windows"
}

# List all profile names
smx_config_list() {
  if [[ ! -f "$SMX_CONFIG_FILE" ]]; then
    echo "smx: config file not found: $SMX_CONFIG_FILE" >&2
    return 1
  fi
  python3 - "$SMX_CONFIG_FILE" <<'PYEOF'
import sys

def load_toml(path):
    try:
        import tomllib
        with open(path, "rb") as f:
            return tomllib.load(f)
    except ImportError:
        pass
    try:
        import tomli
        with open(path, "rb") as f:
            return tomli.load(f)
    except ImportError:
        pass
    import re
    data = {}
    section = None
    with open(path) as f:
        for line in f:
            line = line.strip()
            m = re.match(r'^\[([^\]]+)\]$', line)
            if m:
                section = m.group(1)
                data[section] = {}
    return data

path = sys.argv[1]
try:
    data = load_toml(path)
    for key in data:
        print(key)
except Exception as e:
    print(f"Error: {e}", file=sys.stderr)
    sys.exit(1)
PYEOF
}

# Validate profile exists
smx_config_check() {
  local profile="$1"
  if [[ ! -f "$SMX_CONFIG_FILE" ]]; then
    echo "smx: config file not found: $SMX_CONFIG_FILE" >&2
    return 1
  fi
  local host
  host=$(smx_config_host "$profile") || return 1
  if [[ -z "$host" ]]; then
    echo "smx: profile not found: $profile" >&2
    return 1
  fi
}
