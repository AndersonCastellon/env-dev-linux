#!/usr/bin/env bash
# Idempotent Termux setup for Android (phone & tablet).
# Installs openssh/mosh, Nerd Font, termux.properties symlink, Tailscale SSH hosts,
# connection aliases (`pc`, `vps`), and Termux:Widget shortcuts.
#
# Usage (inside Termux on Android): ./scripts/install-termux.sh [--skip-pkg] [--skip-font]
set -euo pipefail

SKIP_PKG=0
SKIP_FONT=0
for arg in "$@"; do
  case "$arg" in
    --skip-pkg) SKIP_PKG=1 ;;
    --skip-font) SKIP_FONT=1 ;;
    -h|--help) sed -n '2,6p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

if [[ -z "${PREFIX:-}" || ! -d /data/data/com.termux ]]; then
  echo "This script is meant to run inside Termux on Android." >&2
  exit 1
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PC_HOST="${PC_HOST:-<pc-tailscale-host>}"
PC_USER="${PC_USER:-<pc-user>}"
VPS_HOST="${VPS_HOST:-<vps-tailscale-host>}"
VPS_USER="${VPS_USER:-<vps-user>}"

log() { printf '\n==> %s\n' "$*"; }

# 1. Core packages
if [[ $SKIP_PKG -eq 0 ]]; then
  log "Updating Termux packages (openssh, mosh, git, curl, wget, unzip)"
  pkg update -y && pkg upgrade -y
  pkg install -y openssh mosh git curl wget unzip
fi

# 2. Symlink termux.properties
mkdir -p "$HOME/.termux"
if [[ -f "$HOME/.termux/termux.properties" && ! -L "$HOME/.termux/termux.properties" ]]; then
  cp "$HOME/.termux/termux.properties" "$HOME/.termux/termux.properties.bak"
fi
ln -sfn "$REPO_DIR/termux/termux.properties" "$HOME/.termux/termux.properties"
echo "Linked ~/.termux/termux.properties -> $REPO_DIR/termux/termux.properties"

# 3. Nerd Font for Neovim/Snacks/tmux icons
if [[ $SKIP_FONT -eq 0 && ! -f "$HOME/.termux/font.ttf" ]]; then
  log "Installing IosevkaTerm Nerd Font Mono (~/.termux/font.ttf)"
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT
  curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/IosevkaTerm.zip" \
    -o "$TMP_DIR/font.zip"
  unzip -oq "$TMP_DIR/font.zip" "IosevkaTermNerdFontMono-Regular.ttf" -d "$TMP_DIR"
  mv "$TMP_DIR/IosevkaTermNerdFontMono-Regular.ttf" "$HOME/.termux/font.ttf"
fi

# 4. SSH key + Tailscale hosts
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
if [[ ! -f "$HOME/.ssh/id_ed25519" ]]; then
  log "Generating Ed25519 SSH key"
  ssh-keygen -t ed25519 -N "" -f "$HOME/.ssh/id_ed25519"
fi

SSH_CONF="$HOME/.ssh/config"
touch "$SSH_CONF"
chmod 600 "$SSH_CONF"
if ! grep -q '^Host pc$' "$SSH_CONF"; then
  cat >> "$SSH_CONF" <<EOF

Host pc
  HostName ${PC_HOST}
  User ${PC_USER}
  ServerAliveInterval 30
  ServerAliveCountMax 3
EOF
fi
if ! grep -q '^Host vps$' "$SSH_CONF"; then
  cat >> "$SSH_CONF" <<EOF

Host vps
  HostName ${VPS_HOST}
  User ${VPS_USER}
  ServerAliveInterval 30
  ServerAliveCountMax 3
EOF
fi

# 5. UTF-8 locale + 1-word aliases in ~/.bashrc
BASHRC="$HOME/.bashrc"
touch "$BASHRC"
if ! grep -q 'env-dev-linux termux aliases' "$BASHRC"; then
  cat >> "$BASHRC" <<'EOF'

# env-dev-linux termux aliases
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
alias pc='mosh pc -- tmux new-session -A -s main'
alias vps='mosh vps -- tmux new-session -A -s main'
EOF
fi

# 6. Termux:Widget shortcuts (~/.shortcuts)
mkdir -p "$HOME/.shortcuts"
cat > "$HOME/.shortcuts/pc" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
exec mosh pc -- tmux new-session -A -s main
EOF
cat > "$HOME/.shortcuts/vps" <<'EOF'
#!/data/data/com.termux/files/usr/bin/bash
exec mosh vps -- tmux new-session -A -s main
EOF
chmod +x "$HOME/.shortcuts/pc" "$HOME/.shortcuts/vps"

# 7. Apply Termux settings
if command -v termux-reload-settings >/dev/null 2>&1; then
  termux-reload-settings
fi

log "Done! Next manual steps:"
echo "  1. Copy your SSH key once (with Tailscale connected on Android):"
echo "       ssh-copy-id pc"
echo "       ssh-copy-id vps"
echo "  2. Reload shell: source ~/.bashrc"
echo "  3. Connect anytime with: pc   or   vps"
