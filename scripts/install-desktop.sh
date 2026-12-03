#!/usr/bin/env bash
# Idempotent desktop workflow setup:
# - Symlinks ~/.config/terminator/config -> repo/terminator/config
# - Symlinks ~/.local/bin/desktop-nav -> repo/bin/desktop-nav
# - On LXQt + kwin_x11: configures 2x2 desktops, Ctrl+Alt+h/j/k/l navigation,
#   Super+L lockscreen, and kglobalacceld for Alt+Tab on the active desktop.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
have() { command -v "$1" >/dev/null 2>&1; }

# 1. Terminator config
if [[ -f "$HOME/.config/terminator/config" && ! -L "$HOME/.config/terminator/config" ]]; then
  cp "$HOME/.config/terminator/config" "$HOME/.config/terminator/config.bak"
  echo "Backed up ~/.config/terminator/config -> ~/.config/terminator/config.bak"
fi
mkdir -p "$HOME/.config/terminator"
ln -sfn "$REPO_DIR/terminator/config" "$HOME/.config/terminator/config"
echo "Linked ~/.config/terminator/config -> $REPO_DIR/terminator/config"

# 2. desktop-nav helper
mkdir -p "$HOME/.local/bin"
ln -sfn "$REPO_DIR/bin/desktop-nav" "$HOME/.local/bin/desktop-nav"
echo "Linked ~/.local/bin/desktop-nav -> $REPO_DIR/bin/desktop-nav"

# 3. LXQt + kwin_x11 2x2 grid and Alt+Tab fix
if ! have kwriteconfig6 || ! have qdbus6; then
  echo "kwriteconfig6/qdbus6 not found; skipping LXQt/KWin workspace configuration."
  exit 0
fi

# Autostart kglobalacceld so KWin 6 receives Alt+Tab
if [[ -x /usr/lib/x86_64-linux-gnu/libexec/kglobalacceld ]]; then
  mkdir -p "$HOME/.config/autostart"
  ln -sfn "$REPO_DIR/desktop/kglobalacceld.desktop" "$HOME/.config/autostart/kglobalacceld.desktop"
  if ! pgrep -x kglobalacceld >/dev/null 2>&1; then
    setsid /usr/lib/x86_64-linux-gnu/libexec/kglobalacceld >/dev/null 2>&1 < /dev/null &
    sleep 1
  fi
fi

# 2x2 virtual desktops + Alt+Tab on active desktop only
kwriteconfig6 --file "$HOME/.config/kwinrc" --group Desktops --key Number 4
kwriteconfig6 --file "$HOME/.config/kwinrc" --group Desktops --key Rows 2
kwriteconfig6 --file "$HOME/.config/kwinrc" --group TabBox --key DesktopMode 1

kwriteconfig6 --file "$HOME/.config/kglobalshortcutsrc" --group kwin --key "Walk Through Windows" "Alt+Tab,Alt+Tab,Walk Through Windows"
kwriteconfig6 --file "$HOME/.config/kglobalshortcutsrc" --group kwin --key "Walk Through Windows (Reverse)" "Alt+Shift+Tab,Alt+Shift+Tab,Walk Through Windows (Reverse)"
kwriteconfig6 --file "$HOME/.config/kglobalshortcutsrc" --group kwin --key "Switch One Desktop to the Left" $'Ctrl+Alt+H\tCtrl+Alt+Left,Ctrl+Alt+H,Switch One Desktop to the Left'
kwriteconfig6 --file "$HOME/.config/kglobalshortcutsrc" --group kwin --key "Switch One Desktop Down" $'Ctrl+Alt+J\tCtrl+Alt+Down,Ctrl+Alt+J,Switch One Desktop Down'
kwriteconfig6 --file "$HOME/.config/kglobalshortcutsrc" --group kwin --key "Switch One Desktop Up" $'Ctrl+Alt+K\tCtrl+Alt+Up,Ctrl+Alt+K,Switch One Desktop Up'
kwriteconfig6 --file "$HOME/.config/kglobalshortcutsrc" --group kwin --key "Switch One Desktop to the Right" $'Ctrl+Alt+L\tCtrl+Alt+Right,Ctrl+Alt+L,Switch One Desktop to the Right'

# LXQt panel desktop switcher rows=2
PANEL_CONF="$HOME/.config/lxqt/panel.conf"
if [[ -f "$PANEL_CONF" ]] && ! grep -q '^rows=2$' "$PANEL_CONF"; then
  python3 - "$PANEL_CONF" <<'EOF'
import sys
p = sys.argv[1]
s = open(p).read()
if "[desktopswitch]\n" in s and "rows=" not in s.split("[desktopswitch]", 1)[1].split("\n[", 1)[0]:
    s = s.replace("[desktopswitch]\n", "[desktopswitch]\nrows=2\n", 1)
    open(p, "w").write(s)
EOF
fi

# LXQt global shortcuts: free Ctrl+Alt+L by moving Lockscreen to Meta+L (stop daemon first)
GKEYS_CONF="$HOME/.config/lxqt/globalkeyshortcuts.conf"
if [[ -f "$GKEYS_CONF" ]]; then
  pkill -x lxqt-globalkeys || true
  sleep 1
  python3 - "$GKEYS_CONF" <<'EOF'
import re, sys
p = sys.argv[1]
s = open(p).read()
# Move Lockscreen from Control+Alt+L to Meta+L and disable (do not delete) desktop_1/desktop_2
# so lxqt-panel does not recreate them on next start.
s = re.sub(r'\[Control%2BAlt%2BL\.\d+\]\nComment=[Ll]ockscreen\nEnabled=true\nExec=xdg-screensaver, lock\n*', '', s)
for n in ('1', '2'):
    s = s.replace(f"Comment=Switch to desktop {n}\nEnabled=true", f"Comment=Switch to desktop {n}\nEnabled=false")
if '[Meta%2BL.' not in s:
    s = s.rstrip() + "\n\n[Meta%2BL.90]\nComment=Lockscreen\nEnabled=true\nExec=xdg-screensaver, lock\n"
open(p, "w").write(s)
EOF
  setsid lxqt-globalkeysd >/dev/null 2>&1 < /dev/null &
fi

if [[ -n "${DISPLAY:-}" ]]; then
  qdbus6 org.kde.KWin /VirtualDesktopManager org.kde.KWin.VirtualDesktopManager.rows 2 >/dev/null 2>&1 || true
  qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
fi

echo "Desktop workflow configured."
