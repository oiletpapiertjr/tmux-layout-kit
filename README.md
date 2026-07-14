# tmux-layout-kit

Versioned tmux layouts for SSH-heavy work. Each layout is a small JSON profile under `layouts/`; `bin/tmux-up` reads a profile and starts a detached session with named windows and pane commands.

## Motivation

Terminal state is often rebuilt by hand: one pane for inventory, one for logs, another for a jump host. Keeping that arrangement in a repository makes it reviewable and repeatable.

## Behavior

- `bin/tmux-up --list` prints profile names from `layouts/`.
- `bin/tmux-up ssh-ops` starts a session named by the profile.
- `--session NAME` overrides the session name without editing the JSON.
- `--dry-run` prints the planned windows and pane commands.
- Layout files are validated before tmux is touched; malformed profiles fail with a non-zero exit.
- Existing sessions are never overwritten.

## Usage

```sh
bin/tmux-up --list
bin/tmux-up --dry-run ssh-ops
bin/tmux-up ssh-ops
```

A profile declares a session name and a list of windows. Each window has a name, a tmux layout hint, and one or more commands:

```json
{
  "session": "ssh-ops",
  "windows": [
    {"name": "inventory", "layout": "even-horizontal", "commands": ["ssh bastion-1"]}
  ]
}
```

## Caveats

- The scripts require `bash`, `tmux`, and `python3` for JSON validation.
- Commands are sent to panes as typed input; shell startup files can change their behavior.
- No remote fetching or installation is performed.

## Tests

```sh
tests/run.sh
```
