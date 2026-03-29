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
[myserver]
host = "user@192.168.0.10"
windows = [
  { name = "code", dir = "~/projects" },
  { name = "logs", dir = "/var/log" },
  { name = "shell", dir = "~" }
]

[laptop]
host = "user@laptop.local"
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
| laptop  | `smx myserver` | `laptop` session on myserver |
| myserver | `smx laptop`  | `myserver` session on laptop |

Override the session name:

```bash
SMX_SESSION_NAME=work smx myserver
```

## Requirements

- `ssh` client
- `tmux` on the remote host
- `python3` (for TOML parsing; uses built-in `tomllib` on Python 3.11+)
- `fzf` (optional, for interactive session selection)

## peek / read-only

Watch what's happening on another machine without disturbing the session:

```bash
smx peek myserver             # pick session with fzf
smx peek myserver laptop      # watch the "laptop" session on myserver
```
