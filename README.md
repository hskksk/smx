# smx - SSH with Multiplexer

Manage tmux sessions over SSH with named profiles. Each client connects to a session named after its own hostname.

## Install

```bash
npm install -g github:hskksk/smx
```

Or without npm:

```bash
git clone https://github.com/hskksk/smx ~/.local/share/smx
mkdir -p ~/bin
ln -sf ~/.local/share/smx/bin/smx ~/bin/smx
```

## Usage

```bash
smx <profile>                  # Connect and create/attach your own session
smx peek <profile>             # Browse remote sessions with fzf (read-only)
smx peek <profile> <session>   # Attach to a specific session read-only
smx sessions <profile>         # List tmux sessions on remote
smx ls                         # List configured profiles (fzf-enhanced)
```

## Configuration

Create `~/.config/smx/profiles` (TOML format):

```toml
[fast]
host = "keisuke@192.168.1.10"
windows = [
  { name = "code", dir = "~/projects" },
  { name = "logs", dir = "/var/log" },
  { name = "shell", dir = "~" }
]

[mac]
host = "keisuke@mac.local"
windows = [
  { name = "work", dir = "~/" },
  { name = "shell", dir = "~" }
]
```

Windows are only created when the session doesn't exist yet. On reconnect, the existing session is reattached as-is.

## Session naming

The session name defaults to `$(hostname -s)` of your local machine:

| From | To | Session created on remote |
|------|----|--------------------------|
| mac  | `smx fast` | `mac` session on fast |
| fast | `smx mac`  | `fast` session on mac |

Override the session name:

```bash
SMX_SESSION_NAME=work smx fast
```

## Requirements

- `ssh` client
- `tmux` on the remote host
- `python3` (for TOML parsing; uses built-in `tomllib` on Python 3.11+)
- `fzf` (optional, for interactive session selection)

## peek / read-only

Watch what's happening on another machine without disturbing the session:

```bash
smx peek fast          # pick session with fzf
smx peek fast mac      # watch the "mac" session on fast
```
