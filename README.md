# env-dev-linux

Ultralight, reproducible configuration for turning any Linux desktop or Ubuntu VPS into a persistent remote control node for CLI agents (`claude`, `codex`, `agy`, `gentle-shell`) operated from a smartphone over **Tailscale + Mosh + tmux**.

## Quick Path

1. Clone this repository on the target Linux host and enter it:
   ```bash
   git clone https://github.com/AndersonCastellon/env-dev-linux.git
   cd env-dev-linux
   ```
2. Install the minimal packages (`mosh`, `tmux`, `openssh-server`):
   ```bash
   sudo apt update && sudo apt install -y --no-install-recommends mosh tmux openssh-server
   ```
3. Symlink the configs and enable boot persistence:
   ```bash
   ./scripts/install.sh
   sudo loginctl enable-linger "$USER"
   ```
4. *(VPS only)* Lock down incoming traffic strictly to `tailscale0`:
   ```bash
   sudo ./scripts/vps-ufw-tailscale.sh            # add --public-web if the host serves 80/443
   ```
   Full ordered procedure (logins, hardening, apps, secrets): [`docs/runbook.md`](docs/runbook.md).
5. *(Optional)* Provision the CLI toolchain (nvm/Node, gh, Claude Code, Gentle Shell + Gentle AI) and audit the host:
   ```bash
   ./scripts/provision-tools.sh
   ./scripts/audit-vps.sh
   ```
   See [`docs/vps-toolchain.md`](docs/vps-toolchain.md) for the baseline versions and known gotchas.
6. *(Optional, Desktop/Workstation)* Install the clean Neovim + LazyVim IDE (latest official binaries, no AI plugins, Spanish tutorial):
   ```bash
   ./scripts/install-nvim.sh
   ```
   See [`docs/nvim-setup.md`](docs/nvim-setup.md) and [`nvim/TUTORIAL.es.md`](nvim/TUTORIAL.es.md).

---

## Why This Stack?

Each layer has one job and stays as light as possible on RAM and CPU:

| Layer | Role | Why it matters |
| :--- | :--- | :--- |
| **Tailscale (`tailscale0`)** | Private WireGuard mesh + MagicDNS | Gives every machine a stable private IP and hostname (`<node>.<tailnet>.ts.net`) without exposing ports to the public internet or configuring port-forwarding. |
| **OpenSSH (`openssh-server`)** | Initial login & key exchange | Mosh uses SSH once to authenticate and start `mosh-server`. On modern Ubuntu, `ssh.socket` activates on demand and uses virtually zero idle RAM. |
| **Mosh (`mosh-server`)** | Roaming UDP terminal (`60000:61000/udp`) | Survives Wi-Fi ↔ 4G/5G switches, phone sleep, and high latency with local echo—ideal for controlling terminals from a phone. |
| **`tmux`** | Persistent terminal multiplexer | Keeps your sessions, project tabs, and splits (`nvim` + AI agent + command shell) running even when you disconnect. |
| **`loginctl enable-linger`** | Background user sessions | Prevents `systemd` from killing detached `tmux` sessions when your SSH/Mosh connection logs out. |

---

## Step-by-Step Setup (Any Linux Machine)

### 1. Verify Tailscale is active

Make sure Tailscale is installed, logged in, and connected:

```bash
tailscale status
tailscale ip -4
```

If you need your MagicDNS hostname for mobile clients:

```bash
tailscale status --json | grep -m1 DNSName
```

### 2. Install minimal packages

On Debian / Ubuntu:

```bash
sudo apt update && sudo apt install -y --no-install-recommends mosh tmux openssh-server
```

- **Why `--no-install-recommends`?** On low-resource hosts (or minimal VPS instances), it avoids pulling unnecessary recommended packages and keeps disk/RAM usage lean.
- **Other distros:** Install `mosh`, `tmux`, and `openssh` using your package manager (`pacman`, `dnf`, `zypper`).

### 3. Apply versioned configs (`./scripts/install.sh`)

```bash
./scripts/install.sh
```

What this script does (safely and idempotently):
- Backs up any existing non-symlink `~/.tmux.conf` to `~/.tmux.conf.bak` so you never lose previous shortcuts.
- Creates a symlink from `~/.tmux.conf` into this repository (`~/.tmux.conf` -> `tmux/.tmux.conf`).
- **Why symlinks?** Running `git pull` in this repository updates the live host configuration immediately without re-copying files.

Ensure `~/.local/bin` is in your `$PATH` (standard on Ubuntu). If needed, add `export PATH="$HOME/.local/bin:$PATH"` to `~/.bashrc` or `~/.zshrc`.

### 4. Enable boot persistence (`linger`)

```bash
sudo loginctl enable-linger "$USER"
```

- **Why?** Without `Linger=yes`, `systemd` kills background user processes (including detached `tmux` servers) when you log out. Enabling linger keeps your `tmux` sessions alive.

### 5. Configure firewall (Desktop vs. VPS)

- **Personal Desktop / Home LAN:** You can skip UFW if your machine sits behind a home router and runs local LAN services (such as Plex) that you do not want blocked.
- **Public Ubuntu VPS:** Run the included firewall script:

  ```bash
  sudo ./scripts/vps-ufw-tailscale.sh [--public-web]
  ```

  Use `--public-web` on hosts behind a reverse proxy (80/443 stay open). What it enforces:
  - `ufw default deny incoming` / `ufw default allow outgoing` — drops all unsolicited public traffic.
  - `ufw allow in on tailscale0 to any port 22 proto tcp` — allows SSH **only** over Tailscale.
  - `ufw allow in on tailscale0 to any port 60000:61000 proto udp` — allows Mosh **only** over Tailscale.

### 6. Set up SSH keys (recommended for mobile)

Adding your phone's public key avoids typing your Linux password on a touch keyboard:

```bash
mkdir -p ~/.ssh && chmod 700 ~/.ssh
echo "<YOUR_MOBILE_PUBLIC_KEY>" >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

---

## Why Each `tmux` Setting Exists

All `tmux` options live in [`tmux/.tmux.conf`](tmux/.tmux.conf):

| Setting | Purpose |
| :--- | :--- |
| `set -g mouse on` | Enables touch scrolling and **1-tap window/pane switching** from mobile apps. |
| `set -g history-limit 50000` | Keeps a large scrollback buffer so long AI agent outputs do not get truncated. |
| `set -sg escape-time 0` | Eliminates the `Esc` delay (critical for Claude Code, Neovim, and TUI tools). |
| `set -g default-terminal "tmux-256color"` | Preserves accurate colors inside `tmux` over Mosh/SSH. |
| `base-index 1` / `pane-base-index 1` | Numbers windows and panes starting at `1` instead of `0` (matches phone keyboards). |
| `set -g renumber-windows on` | Automatically closes index gaps when you close a window. |
| `status-left "[#H] "` & `status-right ""` | Shows the hostname (`#H`) so you can tell local PC vs. VPS apart at a glance, without cluttering narrow phone screens. |

---

## Keep the Desktop X11 Clipboard Available Across Remote Attaches

The installed `~/.tmux.conf` removes only the default `DISPLAY` entry from
the global `update-environment` option. Sessions that inherit this policy keep
the host display available to new panes and windows: a headless SSH or Mosh
attach no longer masks it, and an X11-forwarded attach no longer replaces it
with the forwarded `DISPLAY`. Session overrides of `update-environment` are
respected, and other attach-time updates, such as `SSH_AUTH_SOCK`, still work.
On upgrade, run `./scripts/install.sh` to install the clipboard helper, then
load the change with `tmux source-file ~/.tmux.conf` without restarting sessions.
The installer preserves an existing custom helper rather than overwriting it.
If the helper is missing or not executable at reload, tmux keeps native copy
and OSC 52 instead; install the helper and reload again for desktop clipboard
integration. The helper uses explicitly supplied or tmux-global display and
authority values, never guesses another desktop or an X cookie. If a selected
Wayland socket is unavailable, it does not fall back to X11.

If the server started from a remote shell first, or if the desktop's `DISPLAY`
changes, run these commands from a terminal on the X11 desktop hosting tmux:

```bash
tmux set-environment -g DISPLAY "$DISPLAY"
tmux set-environment -u -t agents DISPLAY
```

Replace `agents` with the session name and repeat the second command for any
other affected session. It clears a stale session-local `-DISPLAY` marker or
old override so new processes inherit the server value. Already running
processes keep their original environment. This only preserves access to the
host's X11 clipboard; it does not sync the remote client's clipboard. Remote
clipboard sync via OSC 52 depends on the client terminal's support.

---

## Connecting from Mobile (Mosh / TermRover / Moke)

1. Make sure **Tailscale** is turned on in your phone.
2. Create a new host in your Mosh client:

   | Field | Value |
   | :--- | :--- |
   | **Host** | `<tailscale-magicdns-name>` (or Tailscale IP `100.x.y.z`) |
   | **Port** | `22` |
   | **Username** | Your Linux username |
   | **Authentication** | Key File (recommended) or Password |
   | **Connection** | `Auto` (tries Mosh first) or `Mosh` |
   | **moshi-hook Port** | Leave default (`24543`, optional) |

3. Once connected, create or attach to a persistent `tmux` session:

   ```bash
   tmux new -A -s work
   ```

---

## Daily Usage: Sessions, Project Tabs & Keybindings

Organize your work by **sessions** (for example `work`, `vps`), **tabs** (one `tmux` window per project), and **splits** inside each tab (e.g. `nvim .` on the left, an AI agent on the top-right, and a command terminal on the bottom-right):

```bash
tmux new -s work          # create a new session
tmux new -A -s work       # attach to 'work' or create it if missing
tmux ls                   # list active sessions
tmux attach -t work       # reattach to 'work'
tmux kill-session -t work # delete a session
```

Inside `tmux`, switch tabs by **tapping their name on the bottom bar** (via `mouse on`), or with **prefix-free `Alt` shortcuts**:

| Shortcut | Action |
| :--- | :--- |
| `Alt + 1..9` | Jump directly to window 1..9 |
| `Alt + Left` / `Alt + Right` | Previous / next window |
| `Alt + t` | Open a new window in the current directory |
| `Alt + q` | Close the current window (with confirmation) |
| `Alt + d` | Detach from the session (agents keep running) |
| `Alt + v` / `Alt + s` | Split pane vertically / horizontally |
| `Alt + z` | Zoom / unzoom the current pane |
| `Alt + w` | Close the current pane (with confirmation) |
| `Ctrl + Alt + c` | Enter copy/scroll mode (or copy selection) |
| `Ctrl + Alt + v` | Paste from `tmux` buffer |

### Copying Text Easily

- **In Terminator:** Hold `Shift` and drag to copy visible text using the terminal's own selection. Paste with `Ctrl+Shift+V`.
- **Inside tmux:** Press and release `Ctrl+b`, then drag and release to copy through tmux, even in an app that uses the mouse. Dragging without the prefix keeps the app's normal mouse behavior. tmux always keeps its own copy; desktop clipboard sync depends on the clipboard helper or the terminal's OSC 52 support.
- **With keyboard:**
  1. Press `Ctrl + Alt + c` to enter copy mode (move with arrow keys or `PgUp`/`PgDn`).
  2. Press `v` to start selecting.
  3. Press `Enter` (or `Ctrl + Alt + c`) to copy and exit.
  4. Press `Ctrl + Alt + v` to paste (or normal `Ctrl + V` in other apps).

- **Why `Alt` instead of `Ctrl`?** Binding `Ctrl` without a prefix would intercept `Ctrl-c`, `Ctrl-d`, `Ctrl-r`, and `Ctrl-w`, which shells and CLI agents rely on.
- **Fallback:** The standard `Ctrl-b` prefix remains enabled for any advanced `tmux` command.

---

## Repository Structure

| Path | Purpose | Installed Target |
| :--- | :--- | :--- |
| [`tmux/.tmux.conf`](tmux/.tmux.conf) | Mobile-optimized `tmux` config and `Alt` bindings | `~/.tmux.conf` |
| [`scripts/install.sh`](scripts/install.sh) | Idempotent `~/.tmux.conf` symlink installer | — |
| [`scripts/vps-ufw-tailscale.sh`](scripts/vps-ufw-tailscale.sh) | UFW lockdown script for public VPS hosts (`tailscale0` only) | — |

---

## Verification Checklist

Run these checks on any configured host to confirm everything is healthy:

- [ ] `tmux -V` → prints installed version and `~/.tmux.conf` is a symlink to this repo
- [ ] `loginctl show-user "$USER" | grep Linger` → `Linger=yes`
- [ ] `systemctl is-active ssh.socket || systemctl is-active ssh` → `active`
- [ ] `mosh-server --version` → prints installed version
- [ ] *(VPS only)* `sudo ufw status verbose` → `22/tcp` and `60000:61000/udp` allowed only `on tailscale0`

## Troubleshooting

- **Mosh connects via SSH then times out:** Check that Tailscale is active on your device and, on a VPS, that UDP `60000:61000` is allowed on `tailscale0`.
- **Session missing after logout:** Verify `loginctl show-user "$USER" | grep Linger` returns `Linger=yes`.
| [`scripts/provision-tools.sh`](scripts/provision-tools.sh) | Idempotent toolchain provisioning (apt utils, nvm/Node/npm, gh, Claude Code, Gentle Shell/AI) | — |
| [`scripts/audit-vps.sh`](scripts/audit-vps.sh) | Read-only audit of resources, services and user-installed tools | — |
| [`docs/vps-toolchain.md`](docs/vps-toolchain.md) | Baseline versions, cleanup log, gotchas and resource watch-list | — |
| [`scripts/vps-hardening.sh`](scripts/vps-hardening.sh) | Dry-run-first swap, service slimming and firewall wrapper | — |
| [`docs/runbook.md`](docs/runbook.md) | Ordered new-VPS procedure, manual logins, apps, secrets checklist, cron | — |
| [`nvim/`](nvim/) | Clean LazyVim IDE configuration (`version = "*"`, no AI plugins) | `~/.config/nvim` |
| [`nvim/TUTORIAL.es.md`](nvim/TUTORIAL.es.md) | Complete practical Neovim + LazyVim keyboard tutorial (Spanish) | `~/.config/nvim/TUTORIAL.es.md` |
| [`scripts/install-nvim.sh`](scripts/install-nvim.sh) | Idempotent Neovim + LazyVim + latest binaries installer (Linux x86_64) | — |
| [`docs/nvim-setup.md`](docs/nvim-setup.md) | Step-by-step Neovim + LazyVim IDE setup guide | — |
| [`bin/desktop-nav`](bin/desktop-nav) | 2x2 virtual desktop navigator for KWin (`Ctrl+Alt+h/j/k/l`) | `~/.local/bin/desktop-nav` |
| [`docs/desktop-workflow.md`](docs/desktop-workflow.md) | Terminator + tmux, 2x2 workspaces, and LXQt/KWin `Alt+Tab` guide | — |
| [`terminator/config`](terminator/config) | Terminator config tuned for `tmux` (`Alt` passthrough, Nerd Font, window-only bindings) | `~/.config/terminator/config` |
| [`desktop/kglobalacceld.desktop`](desktop/kglobalacceld.desktop) | Autostart entry for `kglobalacceld` on LXQt (`Alt+Tab` for `kwin_x11`) | `~/.config/autostart/kglobalacceld.desktop` |
| [`scripts/install-desktop.sh`](scripts/install-desktop.sh) | Idempotent Terminator + LXQt/KWin 2x2 workspaces & `Alt+Tab` installer | — |
| [`docs/terminator-tmux-tutorial.es.md`](docs/terminator-tmux-tutorial.es.md) | Practical Terminator + `tmux` tutorial aligned with this setup (Spanish) | — |
| [`termux/termux.properties`](termux/termux.properties) | Termux extra-keys & UI config tuned for `tmux` and Neovim | `~/.termux/termux.properties` |
| [`scripts/install-termux.sh`](scripts/install-termux.sh) | Idempotent Android Termux installer (openssh/mosh, Nerd Font, `pc`/`vps` aliases, widgets) | — |
| [`docs/termux-android.md`](docs/termux-android.md) | Step-by-step Android Termux + Mosh + Tailscale guide | — |
| [`docs/headroom-proxy.md`](docs/headroom-proxy.md) | Headroom proxy setup for `claude`, `codex`, `gentle-shell` and why `agy` is excluded | — |
| [`docs/recommended-skills.md`](docs/recommended-skills.md) | Catalog of installed agent skills across `agy`, `gentle-shell`, `claude`, and `codex` | — |
