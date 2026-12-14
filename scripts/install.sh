#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Backup existing regular ~/.tmux.conf before symlinking
if [[ -f "$HOME/.tmux.conf" && ! -L "$HOME/.tmux.conf" ]]; then
  cp "$HOME/.tmux.conf" "$HOME/.tmux.conf.bak"
  echo "Backed up existing ~/.tmux.conf to ~/.tmux.conf.bak"
fi

ln -sfn "$REPO_DIR/tmux/.tmux.conf" "$HOME/.tmux.conf"
echo "Linked ~/.tmux.conf -> $REPO_DIR/tmux/.tmux.conf"

# Clipboard helper referenced by `copy-command` in tmux.conf
mkdir -p "$HOME/.config/tmux"
ln -sfn "$REPO_DIR/tmux/copy-to-clipboard.sh" "$HOME/.config/tmux/copy-to-clipboard.sh"
echo "Linked ~/.config/tmux/copy-to-clipboard.sh -> $REPO_DIR/tmux/copy-to-clipboard.sh"

# Remove legacy agentes wrapper/service if present from older versions
rm -f "$HOME/.local/bin/agentes"
if [[ -L "$HOME/.config/systemd/user/tmux-agentes.service" || -f "$HOME/.config/systemd/user/tmux-agentes.service" ]]; then
  systemctl --user disable tmux-agentes.service >/dev/null 2>&1 || true
  rm -f "$HOME/.config/systemd/user/tmux-agentes.service"
  systemctl --user daemon-reload >/dev/null 2>&1 || true
fi

if ! command -v tmux >/dev/null 2>&1; then
  echo "Note: tmux is not installed yet. Install tmux first:"
  echo "  sudo apt install -y --no-install-recommends tmux"
fi
