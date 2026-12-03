# Android Setup: Termux + Mosh + Tailscale

Mobile and tablet setup for connecting from **Termux** (F-Droid / GitHub build, not Google Play)
over **Tailscale + Mosh** straight into a persistent `tmux` session on your Linux PC or VPS.

## 1. Prerequisites on Android

1. Install **Termux** from **F-Droid** or GitHub Releases (never the outdated Play Store build).
2. *(Optional)* Install **Termux:Widget** from F-Droid for 1-tap home-screen launchers.
3. Install **Tailscale** on Android and sign into the same tailnet.

## 2. One-Command Bootstrap in Termux

Open Termux on your phone or tablet and run:

```bash
pkg update && pkg upgrade -y
pkg install -y git
git clone https://github.com/AndersonCastellon/env-dev-linux.git ~/env-dev-linux
cd ~/env-dev-linux
PC_HOST=<pc-tailscale-ip> PC_USER=<pc-user> VPS_HOST=<vps-tailscale-ip> VPS_USER=<vps-user> ./scripts/install-termux.sh
```

What [`scripts/install-termux.sh`](../scripts/install-termux.sh) configures:
- Installs `openssh`, `mosh`, `git`, `curl`, `wget`, `unzip`.
- Symlinks `~/.termux/termux.properties` -> [`termux/termux.properties`](../termux/termux.properties).
- Downloads `IosevkaTermNerdFontMono-Regular.ttf` to `~/.termux/font.ttf` so Neovim/Snacks/tmux glyphs render cleanly.
- Generates `~/.ssh/id_ed25519` (if missing) and adds `pc` and `vps` hosts to `~/.ssh/config`.
- Adds `pc` and `vps` aliases to `~/.bashrc`, plus `~/.shortcuts/pc` and `~/.shortcuts/vps` for Termux:Widget.

## 3. Copy Your SSH Key Once

With Tailscale active on Android, copy the device's public key to each host:

```bash
ssh-copy-id pc
ssh-copy-id vps
source ~/.bashrc
```

*(Note: verify `mosh-server` is installed on the target host: `sudo apt install -y --no-install-recommends mosh`.)*

## 4. Daily Connection

| Command | Target |
| :--- | :--- |
| `pc` | `mosh pc -- tmux new-session -A -s main` (your Linux workstation) |
| `vps` | `mosh vps -- tmux new-session -A -s main` (your VPS) |

## 5. Extra-Keys Bar (`termux.properties`)

Swipe **up** on a key in the extra-keys bar to trigger its popup macro:

| Key | Tap | Swipe Up (Popup) |
| :--- | :--- | :--- |
| `ESC` | `Esc` | `Ctrl+d` |
| `CTRL` | `Ctrl` | `Ctrl+c` |
| `ALT` | `Alt` | `Alt+d` (`tmux` detach) |
| `TAB` | `Tab` | `Alt+1` (window 1) |
| `/` | `/` | `\` |
| `-` | `-` | `\|` |
| `UP` / `DOWN` | ↑ / ↓ | `PgUp` / `PgDn` |
| `LEFT` / `RIGHT` | ← / → | `Alt+←` / `Alt+→` (`tmux` prev/next window) |
| `:` | `:` | `:wq` + Enter |
| `KEYBOARD` | Toggle keyboard | `Ctrl+b z` (`tmux` pane zoom) |

## 6. Phone vs. Tablet Tips

- **Phone (`redmi-note-13-pro`):** pinch-to-zoom text size as needed; use `KEYBOARD` swipe-up (`Ctrl+b z`) to zoom a single `tmux` pane full-screen when reading logs.
- **Tablet (`tablet-tcl`):** if using a hardware Bluetooth keyboard, toggle the extra-keys bar anytime with `Ctrl+Alt+m` in Termux.
