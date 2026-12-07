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
cp ~/.local/opt/gentle-shell-gpui-"$VERSION"/gentle-shell-gpui.desktop ~/.local/share/applications/gentle-shell-gpui.desktop

update-desktop-database ~/.local/share/applications 2>/dev/null || true
```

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
