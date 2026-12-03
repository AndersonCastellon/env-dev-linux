-- Options are loaded before lazy.nvim startup. Defaults:
-- https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
vim.opt.relativenumber = true
vim.opt.scrolloff = 8
vim.opt.wrap = false
vim.opt.timeoutlen = 400 -- how long which-key waits before showing the menu
vim.opt.spelllang = { "es", "en" }

-- Python language server: basedpyright (installed with `uv tool install basedpyright`)
vim.g.lazyvim_python_lsp = "basedpyright"
