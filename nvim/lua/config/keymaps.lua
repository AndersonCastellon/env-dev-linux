-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua

local map = vim.keymap.set

-- Exit Insert mode quickly without reaching for Escape
map("i", "jk", "<Esc>", { desc = "Exit Insert mode" })

-- Keep cursor centered when jumping or searching in large files
map("n", "<C-d>", "<C-d>zz", { desc = "Half-page down and center" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half-page up and center" })
map("n", "n", "nzzzv", { desc = "Next search result and center" })
map("n", "N", "Nzzzv", { desc = "Previous search result and center" })

-- Do not overwrite the clipboard register when deleting a character or pasting over selection
map("n", "x", '"_x', { desc = "Delete character without yanking" })
map("x", "p", '"_dP', { desc = "Paste without overwriting register" })
