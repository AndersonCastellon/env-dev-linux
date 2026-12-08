# Gentle Shell Desktop App (Linux)

Installation notes for the [Gentle Shell GPUI](https://github.com/Gentleman-Programming/gentle-shell-gpui) desktop application (`gentle-shell-gpui` `0.1.31`, Linux `x86_64`) in user space (`~/.local`).

## 1. System Prerequisite

The Linux build dynamically links against WebKitGTK 4.1 (`libwebkit2gtk-4.1.so.0` and `libjavascriptcoregtk-4.1.so.0`). On Debian/Ubuntu:

```bash
sudo apt update && sudo apt install -y libwebkit2gtk-4.1-0
```

## 2. User-Local Installation

Assuming `gentle-shell-gpui-<version>-linux-x86_64.tar.gz` is downloaded in `~/Downloads`:

```bash
VERSION="0.1.31"

mkdir -p ~/.local/opt ~/.local/bin ~/.local/share/applications ~/.local/share/icons/hicolor/256x256/apps

tar -xzf ~/Downloads/gentle-shell-gpui-"$VERSION"-linux-x86_64.tar.gz -C ~/.local/opt

ln -sf ~/.local/opt/gentle-shell-gpui-"$VERSION"/gentle-shell-gpui ~/.local/bin/gentle-shell-gpui
cp ~/.local/opt/gentle-shell-gpui-"$VERSION"/gentle-shell-gpui.png ~/.local/share/icons/hicolor/256x256/apps/gentle-shell-gpui.png
sed "s|^Exec=gentle-shell-gpui|Exec=$HOME/.local/bin/gentle-shell-gpui|" ~/.local/opt/gentle-shell-gpui-"$VERSION"/gentle-shell-gpui.desktop > ~/.local/share/applications/gentle-shell-gpui.desktop

update-desktop-database ~/.local/share/applications 2>/dev/null || true
```

> Note: `Exec=` is rewritten to `$HOME/.local/bin/gentle-shell-gpui` because GUI launchers (such as Lubuntu/LXQt) do not include `~/.local/bin` in the desktop session `PATH`.

## 3. Installed Paths

| Component | Target |
| :--- | :--- |
| Extracted bundle | `~/.local/opt/gentle-shell-gpui-0.1.31/` |
| Binary symlink (`$PATH`) | `~/.local/bin/gentle-shell-gpui` |
| Application icon | `~/.local/share/icons/hicolor/256x256/apps/gentle-shell-gpui.png` |
| Desktop entry | `~/.local/share/applications/gentle-shell-gpui.desktop` |

## 4. Verification

```bash
which gentle-shell-gpui
ldd ~/.local/opt/gentle-shell-gpui-0.1.31/gentle-shell-gpui | grep "not found"
```

Both checks should confirm `~/.local/bin/gentle-shell-gpui` is in `$PATH` and no shared libraries are missing. Launch via `gentle-shell-gpui` or **Gentle Shell** in the desktop application menu.

## 5. CLI & Desktop Sync (`~/.gentle-shell`)

`gentle-shell-gpui` spawns the same CLI backend (`~/.gentle-shell/current/node_modules/gentle-pi/bin/gentle-shell.mjs --mode rpc`), so both share the agent store live while keeping separate `gentle-ai` config folders:

- **Shared live (`~/.gentle-shell/agent/`):** `agents/`, `subagents.json`, `skills/`, `mcp.json`, `auth.json`, `sessions/`, and `settings.json` are read and written directly by both CLI and desktop.
- **Desktop config (`~/.gentle-shell/config/gentle-ai/`):** On first run, `gentle-shell-gpui` copies settings from `~/.gentle-shell/gentle-ai/`, but skips overwriting an existing `profiles.json`. To keep profiles in sync with the CLI:

```bash
cp -p ~/.gentle-shell/config/gentle-ai/profiles.json ~/.gentle-shell/config/gentle-ai/profiles.json.bak
ln -sf ~/.gentle-shell/gentle-ai/profiles.json ~/.gentle-shell/config/gentle-ai/profiles.json
```

> Note: If either the CLI or desktop app rewrites `profiles.json` atomically via temp file + `rename`, the symlink will be replaced by a regular file and would need to be re-linked.

## 6. Headless Chromium for Agent Inspection (No Snap)

When `gentle-shell` needs to inspect rendered pages or capture screenshots (e.g., Design Canvas or headless browser tools), it requires a `chromium` binary in `$PATH` (`xdg-open` still uses the system default browser, `brave-browser`).

On Ubuntu, avoid `sudo apt install chromium-browser` because the apt package is a transitional snap (`2:1snap1-0ubuntu4`) that pulls in `snapd`. Instead, expose the lightweight user-space Playwright Chromium binary in `~/.local/bin`:

```bash
# If Playwright Chromium is not yet downloaded:
# npx playwright install chromium

ln -sf "$HOME/.cache/ms-playwright/chromium-1243/chrome-linux64/chrome" "$HOME/.local/bin/chromium"
```

Verify it is in `$PATH` and runs headless:

```bash
which chromium
chromium --version
chromium --headless=new --no-sandbox --dump-dom about:blank
```

