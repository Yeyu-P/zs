# zs

`zs` is a small `fzf` UI for managing Zellij sessions from Ghostty.

It opens a dedicated `_zs` manager window, lists active and killed sessions with live layout previews, and lets you attach, focus, resurrect, kill, delete, force-delete, and rename sessions with single-key actions.

![zs session manager UI](assets/zs-ui.png)

## Features

- `a`: focus an existing Ghostty window, attach to a running session, or resurrect an exited one
- `k`: kill selected session(s) and keep them visible in `zs` as `(exited)`
- `d`: delete selected exited session(s) and remove them from the list
- `f`: force-delete selected session(s), including stale Zellij server, socket, and cache state
- `r`: rename an active session (syncing its Ghostty window title) or name a new session
- `/`: search mode (`Esc` returns to action mode with the matched session highlighted)
- `✚ Add New Session`: create a new Ghostty + Zellij session from the bottom row
- `_zs` is hidden from the session list and cleaned up automatically on exit
- SSH / headless terminal mode: automatically runs in-place without Ghostty when over SSH, without a graphical display, or with `zs --tty`
- optional Ghostty auto-Zellij shell integration

## Workflow

```mermaid
flowchart LR
    New["✚ Add New Session"] -->|"a (auto) / r (custom)"| Active["Active Session"]
    Active -->|"a"| Focus["Focus / Open Ghostty Window"]
    Active -->|"r"| Rename["Rename Session & Window"]
    Active -->|"k"| Exited["Exited Session (red)"]
    Exited -->|"a (resurrect)"| Active
    Exited -->|"d"| Removed["Deleted"]
    Active -->|"f (force)"| Removed
    Exited -->|"f (force)"| Removed
```

![zs exited and new session previews](assets/zs-states.png)

## Requirements

- `bash`
- `zsh` for the optional shell integration
- `zellij`
- `fzf`
- `python3`
- optional: `ghostty` (desktop popup window mode; omitted automatically over SSH / headless)
- optional: `wmctrl` (X11 window focus and title sync)
- standard tools: `timeout`, `setsid`, `realpath`, `awk`, `sed`, `grep`, `pgrep`

## Install

```bash
git clone https://github.com/Yeyu-P/zs.git
cd zs
./install.sh --with-zshrc
```

Use `--with-zshrc` if you want new Ghostty windows to automatically attach to
or create a Zellij session. Omit it to install only the `zs` command:

```bash
./install.sh
```

Restart your shell after installing, or run:

```bash
source ~/.zshrc
```

## Usage

Inside any terminal, over SSH, or via a global desktop shortcut:

```bash
zs
```

To force in-place terminal mode even on a local desktop with Ghostty:

```bash
zs --tty
```

In SSH / `--tty` mode, `zs` runs directly in your current terminal (restoring your screen on `Ctrl-C`), and pressing `a` attaches/resurrects in place—or switches sessions with `zellij action switch-session` if you are already inside Zellij.

If the host PC still has a smaller Ghostty window attached to the same session, press `A` (or launch with `zs -F` / `zs --maximize-host` / `ZS_MAXIMIZE_HOST=1`) to maximize the matching Ghostty window on the host's local X11 display before attaching so your SSH client can resize freely (and `Super+Down` on the PC restores it normally).

### Keys

| Key | Action |
| --- | --- |
| `Enter`, `a` | Attach, focus window, or resurrect selected session |
| `A` | *(SSH/TTY)* Maximize matching host Ghostty window, then attach / switch |
| `k` | Kill selected session(s) and keep as `(exited)` |
| `d` | Delete selected exited session(s) |
| `f` | Force-delete selected session(s) and stale server/socket/cache state |
| `r` | Rename selected active session (or name a new session) |
| `/` | Enter search mode (`Enter` attaches directly; `Esc` exits search on match) |
| `Tab` / `Shift-Tab` | Toggle multi-select |
| `Ctrl-A` | Select all |
| `Ctrl-C` | Close `zs` |

The bottom `✚ Add New Session` row opens a new Ghostty window. Press `a` to use
the next available default name (`alpha`, `beta`, `gamma`, ..., `omega`, then `alpha-2`, ...);
press `r` to name it first.

## Uninstall

```bash
./install.sh --uninstall
```

This removes `~/.local/bin/zs` and the managed `~/.zshrc` block if it was installed.

## Prior Art

Zellij ships a built-in session manager, and there are other fzf-based Zellij
session helpers such as `ze-cli`, `zesh`, and shell snippets. This project is
focused on a Ghostty + Zellij workflow with a dedicated `_zs` manager window,
live tab/command previews, and explicit kill/delete semantics.
