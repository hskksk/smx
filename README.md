# smx - Session Multiplexer

Profile-based tmux session manager. Run `smx <profile>` on the machine you've SSH'd into to create or reattach a named session with predefined windows.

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
smx <profile>          # Create or attach session (name = profile name)
smx attach             # Pick a profile with fzf (with window preview) and attach
smx attach <profile>   # Same as smx <profile>
smx peek               # Pick a local session with fzf and attach read-only
smx peek <session>     # Attach to a specific session read-only
smx sessions           # List local tmux sessions
smx ls                 # List all profiles and their window layouts
smx show <profile>     # Show a single profile's window layout
```

## Configuration

Create `~/.config/smx/profiles.toml`:

```toml
[myserver]
windows = [
  { name = "code", dir = "~/projects" },
  { name = "logs", dir = "/var/log" },
  { name = "shell", dir = "~" }
]

[laptop]
windows = [
  { name = "work", dir = "~/" },
  { name = "shell", dir = "~" }
]
```

Windows are created only when the session doesn't exist yet. On reconnect, the existing session is reattached as-is.

## How it works

```
# SSH into your server however you like, then:
$ smx myserver

# First run: creates tmux session "myserver" with the defined windows
# Subsequent runs: reattaches to the existing "myserver" session
```

The session name equals the profile name.

## attach — interactive profile picker

`smx attach` launches fzf with a preview pane showing each profile's window layout:

```
  myserver   [myserver]
  laptop       code         ~/projects
             ▶  logs         /var/log
               shell        ~
```

Select a profile and press Enter to attach.

## peek / read-only

Watch a session without disturbing it:

```bash
smx peek               # pick with fzf
smx peek myserver      # attach directly, read-only
```

## Requirements

- `bash` 4.0+
- `tmux`
- `fzf` (optional, required only for `smx attach` and `smx peek` without arguments)
