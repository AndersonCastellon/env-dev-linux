# Neovim + LazyVim IDE Setup (Linux)

Lightweight, clean, AI-free LazyVim configuration tracking stable releases (`version = "*"`),
designed as a daily IDE with Snacks file explorer/picker, Harpoon2, and tmux integration.

## Quick Install (Any Linux x86_64 PC)

```bash
git clone https://github.com/AndersonCastellon/env-dev-linux.git ~/env-dev-linux
cd ~/env-dev-linux
./scripts/install-nvim.sh
```

Ensure `~/.local/bin` is in your `$PATH` (and Node.js is available for npm-based LSPs like `vtsls`, `html-lsp`, `css-lsp`, `prettier`, and `tailwindcss-language-server`).

## Step-by-Step Breakdown

1. **System dependencies (`apt`):** `ripgrep`, `gcc`, `make`, `unzip`, `curl`, `git`, `python3`.
2. **Official latest stable binaries in `~/.local/bin`:**
   - **Neovim** (`neovim/neovim` release tarball under `~/.local/opt/nvim-<ver>`, symlinked to `~/.local/bin/nvim`).
   - **lazygit** (`jesseduffield/lazygit`) for `<leader>gg` Git TUI.
   - **fd** (`sharkdp/fd`) for fast file finding.
   - **tree-sitter CLI** (`tree-sitter/tree-sitter`) for compiling syntax parsers.
3. **Python tools via `uv`:** `basedpyright` and `sqlfluff` are installed with `uv tool install` so Mason does not require `python3-venv` on Debian/Ubuntu hosts (`nvim/lua/plugins/python-tools.lua`).
4. **Symlink config:** `~/.config/nvim` points to `nvim/` in this repository, so `git pull` updates the editor configuration immediately.
5. **Headless sync:** `nvim --headless "+Lazy! sync" +qa` installs the locked plugins, followed by Mason language servers (including `lua-language-server`).
6. **nvm over SSH:** the script sources `~/.nvm/nvm.sh` itself, because non-interactive SSH shells do not load `.bashrc` and Mason's npm-based servers fail with `Could not find executable "npm"` otherwise. Run `./scripts/provision-tools.sh` (nvm/Node) before this script on a fresh host.
7. **Fresh VPS:** `unzip` and `gcc` are mandatory (tree-sitter CLI is a zip; parsers are compiled). Install them with `sudo apt install -y --no-install-recommends ripgrep gcc unzip` before running the script, or it aborts midway.

## What Is Included

| File | Purpose |
| :--- | :--- |
| [`nvim/lua/config/lazy.lua`](../nvim/lua/config/lazy.lua) | LazyVim (`version = "*"`), language extras (Python, TS/JS, JSON, Docker, SQL, Markdown, YAML, TOML, Tailwind), productivity extras (`harpoon2`, `inc-rename`, `mini-surround`) |
| [`nvim/lua/config/options.lua`](../nvim/lua/config/options.lua) | Relative line numbers, `scrolloff = 8`, `timeoutlen = 400`, `basedpyright` selection |
| [`nvim/lua/config/keymaps.lua`](../nvim/lua/config/keymaps.lua) | `jk` -> `Esc`, centered `Ctrl+d/u` and `n/N`, non-overwriting `x` and Visual `p` |
| [`nvim/lua/plugins/explorer.lua`](../nvim/lua/plugins/explorer.lua) | Snacks explorer (show dotfiles, hide git-ignored) and Snacks picker |
| [`nvim/lua/plugins/web.lua`](../nvim/lua/plugins/web.lua) | `html`, `cssls`, and `emmet_language_server` LSPs |
| [`nvim/lua/plugins/python-tools.lua`](../nvim/lua/plugins/python-tools.lua) | Uses `basedpyright` and `sqlfluff` from `$PATH` (`uv`) instead of Mason |
| [`nvim/lua/plugins/tmux.lua`](../nvim/lua/plugins/tmux.lua) | `vim-tmux-navigator` (`Ctrl+h/j/k/l` across Neovim splits and tmux panes) |
| [`nvim/lua/plugins/smear-cursor.lua`](../nvim/lua/plugins/smear-cursor.lua) | `smear-cursor.nvim` (animated smear cursor trail on jumps and window switches) |
| [`nvim/TUTORIAL.es.md`](../nvim/TUTORIAL.es.md) | Complete practical keyboard shortcut tutorial in Spanish |

## Daily Keyboard Tutorial

See [`nvim/TUTORIAL.es.md`](../nvim/TUTORIAL.es.md) (available locally at `~/.config/nvim/TUTORIAL.es.md` after installation).
