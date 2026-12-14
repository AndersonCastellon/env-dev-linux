#!/usr/bin/env bash
# Idempotent Neovim + LazyVim IDE setup for Linux (x86_64).
# Installs the latest official stable releases of Neovim, lazygit, fd, and tree-sitter CLI,
# installs Python LSP/lint tools via uv, symlinks ~/.config/nvim -> repo/nvim, and syncs plugins.
#
# Usage: ./scripts/install-nvim.sh [--skip-apt] [--skip-sync]
set -euo pipefail

SKIP_APT=0
SKIP_SYNC=0
for arg in "$@"; do
  case "$arg" in
    --skip-apt) SKIP_APT=1 ;;
    --skip-sync) SKIP_SYNC=1 ;;
    -h|--help) sed -n '2,6p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

if [[ $EUID -eq 0 ]]; then
  echo "Run as a regular user, not root." >&2
  exit 1
fi

ARCH="$(uname -m)"
if [[ "$ARCH" != "x86_64" ]]; then
  echo "Unsupported architecture: $ARCH (this script fetches x86_64 release binaries)." >&2
  exit 1
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOCAL_BIN="$HOME/.local/bin"
LOCAL_OPT="$HOME/.local/opt"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

mkdir -p "$LOCAL_BIN" "$LOCAL_OPT"
export PATH="$LOCAL_BIN:$PATH"

log() { printf '\n==> %s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

# Mason installs npm-based servers: load nvm so non-interactive shells (ssh host cmd) find npm.
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
# shellcheck disable=SC1091
[[ -s "$NVM_DIR/nvm.sh" ]] && . "$NVM_DIR/nvm.sh"

latest_tag() {
  curl -fsSL "https://api.github.com/repos/$1/releases/latest" \
    | python3 -c "import json,sys; print(json.load(sys.stdin)['tag_name'])"
}

# 1. Base system dependencies (ripgrep, compiler for treesitter, curl, unzip, python3)
if [[ $SKIP_APT -eq 0 ]]; then
  log "Installing base apt dependencies"
  sudo apt-get update
  sudo apt-get install -y --no-install-recommends \
    ripgrep gcc make unzip curl git python3 ca-certificates
fi

# 2. Latest official stable Neovim
NVIM_TAG="$(latest_tag neovim/neovim)"
NVIM_DIR="$LOCAL_OPT/nvim-${NVIM_TAG#v}"
if [[ ! -x "$NVIM_DIR/bin/nvim" ]]; then
  log "Installing Neovim ${NVIM_TAG}"
  curl -fsSL "https://github.com/neovim/neovim/releases/download/${NVIM_TAG}/nvim-linux-x86_64.tar.gz" \
    -o "$TMP_DIR/nvim.tar.gz"
  tar xzf "$TMP_DIR/nvim.tar.gz" -C "$LOCAL_OPT"
  rm -rf "$NVIM_DIR"
  mv "$LOCAL_OPT/nvim-linux-x86_64" "$NVIM_DIR"
fi
ln -sfn "$NVIM_DIR/bin/nvim" "$LOCAL_BIN/nvim"

# 3. Latest official lazygit, fd, and tree-sitter CLI
LG_TAG="$(latest_tag jesseduffield/lazygit)"
LG_VER="${LG_TAG#v}"
if ! have lazygit || [[ "$(lazygit --version 2>/dev/null)" != *"version=${LG_VER}"* ]]; then
  log "Installing lazygit ${LG_TAG}"
  curl -fsSL "https://github.com/jesseduffield/lazygit/releases/download/${LG_TAG}/lazygit_${LG_VER}_linux_x86_64.tar.gz" \
    | tar xz -C "$LOCAL_BIN" lazygit
fi

FD_TAG="$(latest_tag sharkdp/fd)"
if ! have fd || [[ "$(fd --version 2>/dev/null)" != "fd ${FD_TAG#v}"* ]]; then
  log "Installing fd ${FD_TAG}"
  curl -fsSL "https://github.com/sharkdp/fd/releases/download/${FD_TAG}/fd-${FD_TAG}-x86_64-unknown-linux-gnu.tar.gz" \
    | tar xz --strip-components=1 -C "$LOCAL_BIN" "fd-${FD_TAG}-x86_64-unknown-linux-gnu/fd"
fi

TS_TAG="$(latest_tag tree-sitter/tree-sitter)"
if ! have tree-sitter || [[ "$(tree-sitter --version 2>/dev/null)" != "tree-sitter ${TS_TAG#v}"* ]]; then
  log "Installing tree-sitter CLI ${TS_TAG}"
  curl -fsSL "https://github.com/tree-sitter/tree-sitter/releases/download/${TS_TAG}/tree-sitter-cli-linux-x64.zip" \
    -o "$TMP_DIR/ts.zip"
  unzip -oq "$TMP_DIR/ts.zip" -d "$LOCAL_BIN"
  chmod +x "$LOCAL_BIN/tree-sitter"
fi

# 4. uv + Python LSP/linter tools (avoids requiring python3-venv for Mason)
if ! have uv; then
  log "Installing uv"
  curl -LsSf https://astral.sh/uv/install.sh | sh
fi
log "Installing basedpyright and sqlfluff via uv"
uv tool install --upgrade basedpyright
uv tool install --upgrade sqlfluff

# 5. Symlink ~/.config/nvim -> repo/nvim
mkdir -p "$HOME/.config"
if [[ -e "$HOME/.config/nvim" && ! -L "$HOME/.config/nvim" ]]; then
  mv "$HOME/.config/nvim" "$HOME/.config/nvim.bak"
  echo "Backed up existing ~/.config/nvim to ~/.config/nvim.bak"
fi
ln -sfn "$REPO_DIR/nvim" "$HOME/.config/nvim"
echo "Linked ~/.config/nvim -> $REPO_DIR/nvim"

# 5b. Spanish spell dictionaries for Neovim (spelllang = es,en)
SPELL_DIR="$HOME/.local/share/nvim/site/spell"
mkdir -p "$SPELL_DIR"
for f in es.utf-8.spl es.utf-8.sug; do
  if [[ ! -f "$SPELL_DIR/$f" ]]; then
    curl -fsSL "https://ftp.nluug.nl/pub/vim/runtime/spell/${f}" -o "$SPELL_DIR/$f" || true
  fi
done

# 6. Sync LazyVim plugins & Mason servers
if [[ $SKIP_SYNC -eq 0 ]]; then
  log "Syncing LazyVim plugins (headless)"
  nvim --headless "+Lazy! sync" +qa
  log "Installing Mason language servers (headless)"
  nvim --headless "+lua require('lazy').load({plugins={'mason.nvim'}})" \
    "+MasonInstall vtsls html-lsp css-lsp emmet-language-server dockerfile-language-server docker-compose-language-service hadolint json-lsp prettier stylua shfmt marksman markdownlint-cli2 markdown-toc yaml-language-server taplo tailwindcss-language-server ruff lua-language-server" \
    "+sleep 60" +qa || true
fi

log "Done. Check ~/.config/nvim/TUTORIAL.es.md for the keyboard shortcut guide."
