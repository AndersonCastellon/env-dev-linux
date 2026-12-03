# Linux Desktop Workflow: Terminator, 2x2 Workspaces & LXQt/KWin

Reference setup for a Linux workstation running **LXQt + `kwin_x11`** with **Terminator**, **`tmux`**, and **Neovim**.

## Quick Install

```bash
./scripts/install-desktop.sh
```

This symlinks [`terminator/config`](../terminator/config), [`bin/desktop-nav`](../bin/desktop-nav), and [`desktop/kglobalacceld.desktop`](../desktop/kglobalacceld.desktop), and applies the 2x2 workspace + `Alt+Tab` settings below.

## 1. Terminator + `tmux` Integration

[`tmux/.tmux.conf`](../tmux/.tmux.conf) uses `Alt+Left` / `Alt+Right` to switch `tmux` windows, and Neovim uses Nerd Font glyphs for the Snacks explorer and statusline.

In `~/.config/terminator/config`:

1. **Unbind `Alt+Left` and `Alt+Right` in Terminator** so they pass through to `tmux`:
   ```ini
   [keybindings]
     go_left = None
     go_right = None
   ```
2. **Set a Nerd Font** under `[profiles] -> [[default]]`:
   ```ini
   use_system_font = False
   font = IosevkaTerm Nerd Font 11
   ```
3. **Terminator keeps window-only keybindings** (`copy/paste`, `search`, font zoom, `F11`, `reset`, `Ctrl+Shift+Q/I`); tabs, splits, zoom, and pane closing belong to `tmux`.

## 2. 2x2 Virtual Desktop Grid (`Ctrl+Alt+h/j/k/l`)

Recommended workspace layout:

| Top (`k`) | |
| :--- | :--- |
| **1 — Browser** (docs, previews, localhost) | **2 — Neovim** (Terminator with project IDE) |
| **3 — Agents** (Terminator + `tmux` sessions) | **4 — Ops / Comms** (VPS SSH, logs, DB, chat) |

### Setup on LXQt + `kwin_x11`

1. **Set 4 desktops in 2 rows:**
   ```bash
   kwriteconfig6 --file ~/.config/kwinrc --group Desktops --key Number 4
   kwriteconfig6 --file ~/.config/kwinrc --group Desktops --key Rows 2
   ```
   Under `[desktopswitch]` in `~/.config/lxqt/panel.conf`, set `rows=2`, then restart `lxqt-panel` and apply `rows=2` live in KWin (note: `reconfigure` alone does not update `VirtualDesktopManager.rows` in memory):
   ```bash
   qdbus6 org.kde.KWin /VirtualDesktopManager org.kde.KWin.VirtualDesktopManager.rows 2
   qdbus6 org.kde.KWin /KWin reconfigure
   ```
   Verify with `xprop -root _NET_DESKTOP_LAYOUT` (expect `0, 2, 2, 0`).

2. **Bind `Ctrl+Alt+h/j/k/l` and `Ctrl+Alt+Left/Down/Up/Right` natively in KWin (`~/.config/kglobalshortcutsrc`):**
   Using KWin's native actions via `kglobalacceld` avoids X11 grab conflicts with `lxqt-globalkeysd` and `AllowGrabLocks=false` issues (NumLock/CapsLock):
   ```bash
   kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group kwin --key "Switch One Desktop to the Left" $'Ctrl+Alt+H\tCtrl+Alt+Left,Ctrl+Alt+H,Switch One Desktop to the Left'
   kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group kwin --key "Switch One Desktop Down" $'Ctrl+Alt+J\tCtrl+Alt+Down,Ctrl+Alt+J,Switch One Desktop Down'
   kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group kwin --key "Switch One Desktop Up" $'Ctrl+Alt+K\tCtrl+Alt+Up,Ctrl+Alt+K,Switch One Desktop Up'
   kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group kwin --key "Switch One Desktop to the Right" $'Ctrl+Alt+L\tCtrl+Alt+Right,Ctrl+Alt+L,Switch One Desktop to the Right'
   ```
   *(Optional fallback script: [`bin/desktop-nav`](../bin/desktop-nav).)*

3. **Free `Ctrl+Alt+L` and `Ctrl+Alt+Left/Right` in `~/.config/lxqt/globalkeyshortcuts.conf`:**
   LXQt binds `Ctrl+Alt+L` to `xdg-screensaver lock` and `lxqt-panel` registers `Ctrl+Alt+Left/Right` to fixed `desktop_1`/`desktop_2` by default. Set `Enabled=false` on `desktop_1`/`desktop_2` (do not delete them, or `lxqt-panel` recreates them) and move Lockscreen to `Meta+L` (`Super+L`):
   ```ini
   [Meta%2BL.90]
   Comment=Lockscreen
   Enabled=true
   Exec=xdg-screensaver, lock
   ```
   **Important:** stop `lxqt-globalkeysd` **before** editing `globalkeyshortcuts.conf` (`pkill -x lxqt-globalkeys`), because `lxqt-globalkeysd` writes its in-memory config back to disk on exit and will overwrite edits made while it is running. Start it again afterwards (`setsid lxqt-globalkeysd >/dev/null 2>&1 < /dev/null &`).

## 3. Fixing `Alt+Tab` on LXQt + `kwin_x11`

In KDE/KWin 6, `Alt+Tab` (`Walk Through Windows`) is handled by `kglobalacceld`, which LXQt does not start by default.

1. **Autostart `kglobalacceld`** in `~/.config/autostart/kglobalacceld.desktop`:
   ```ini
   [Desktop Entry]
   Type=Application
   Name=KGlobalAccel Daemon
   Comment=Global shortcut daemon required by kwin_x11 (Alt+Tab and window shortcuts)
   Exec=/usr/lib/x86_64-linux-gnu/libexec/kglobalacceld
   OnlyShowIn=LXQt;
   X-LXQt-Need-Tray=false
   ```
2. **Bind `Alt+Tab` and restrict to the current desktop:**
   ```bash
   kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group kwin --key "Walk Through Windows" "Alt+Tab,Alt+Tab,Walk Through Windows"
   kwriteconfig6 --file ~/.config/kglobalshortcutsrc --group kwin --key "Walk Through Windows (Reverse)" "Alt+Shift+Tab,Alt+Shift+Tab,Walk Through Windows (Reverse)"
   kwriteconfig6 --file ~/.config/kwinrc --group TabBox --key DesktopMode 1
   ```
3. Start `/usr/lib/x86_64-linux-gnu/libexec/kglobalacceld` and run `qdbus6 org.kde.KWin /KWin reconfigure`.
