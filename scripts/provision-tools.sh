#!/usr/bin/env bash
# Idempotent provisioning of the CLI toolchain used on the remote agents node.
# Run as the regular user (not root). Uses sudo only for apt packages.
#
# Usage: ./scripts/provision-tools.sh [--skip-apt] [--skip-gentle]
set -euo pipefail

SKIP_APT=0
SKIP_GENTLE=0
for arg in "$@"; do
  case "$arg" in
    --skip-apt) SKIP_APT=1 ;;
    --skip-gentle) SKIP_GENTLE=1 ;;
    -h|--help) sed -n '2,6p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

if [[ $EUID -eq 0 ]]; then
  echo "Run as a regular user, not root." >&2
  exit 1
fi

NVM_VERSION="${NVM_VERSION:-v0.40.3}"
LOCAL_BIN="$HOME/.local/bin"
mkdir -p "$LOCAL_BIN"

log() { printf '\n==> %s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

# 1. Base terminal utilities (apt)
if [[ $SKIP_APT -eq 0 ]]; then
  log "Installing apt packages"
  sudo apt-get update
  sudo apt-get install -y --no-install-recommends \
    tmux mosh openssh-server htop micro make curl git ca-certificates
fi

# 2. nvm + Node.js (latest stable) + latest npm
log "Setting up nvm and Node.js"
export NVM_DIR="$HOME/.nvm"
if [[ ! -s "$NVM_DIR/nvm.sh" ]]; then
  curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_VERSION}/install.sh" | bash
fi
# shellcheck disable=SC1091
. "$NVM_DIR/nvm.sh"
nvm install node
nvm alias default node
npm install -g npm@latest

# 3. GitHub CLI (official apt repository)
if ! have gh && [[ $SKIP_APT -eq 0 ]]; then
  log "Installing GitHub CLI"
  sudo mkdir -p -m 755 /etc/apt/keyrings
  curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
    | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null
  sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
    | sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null
  sudo apt-get update
  sudo apt-get install -y gh
fi

# 4. Claude Code (native installer, symlinked into ~/.local/bin)
if ! have claude; then
  log "Installing Claude Code"
  curl -fsSL https://claude.ai/install.sh | bash
fi

# 4b. Antigravity CLI (agy), official installer
if ! have agy; then
  log "Installing Antigravity CLI"
  curl -fsSL https://antigravity.google/cli/install.sh | bash
fi

# 5. Gentle Shell (bundled install with its own Node/npm/pnpm/Pi) + Gentle AI assets
if [[ $SKIP_GENTLE -eq 0 ]]; then
  log "Installing/upgrading Gentle Shell"
  if ! have gentle-shell; then
    # Bootstrap once through npm, then switch to the self-contained bundle.
    npm install -g gentle-pi@latest
  fi
  gentle-shell upgrade
  # After the bundled install, the global npm copy is redundant and can shadow it.
  npm uninstall -g gentle-pi >/dev/null 2>&1 || true
  hash -r

  log "Provisioning Gentle AI assets (engram, persona, Pi packages)"
  "$HOME/.gentle-shell/bin/gentle-shell" setup
fi

# 6. Make sure PATH entries exist for interactive shells
if ! grep -q 'HOME/.local/bin' "$HOME/.bashrc" 2>/dev/null; then
  # shellcheck disable=SC2016
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
fi

log "Done. Open a new shell, then run: ./scripts/audit-vps.sh"
