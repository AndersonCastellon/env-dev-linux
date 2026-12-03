-- File explorer and picker: both are Snacks (bundled with LazyVim, no extra plugins).
--   <leader>e  toggle the file tree        <leader><space>  find files
--   <leader>/  grep in the project         <leader>,        switch buffers
return {
  {
    "folke/snacks.nvim",
    opts = {
      explorer = { replace_netrw = true },
      picker = {
        sources = {
          explorer = {
            hidden = true, -- show dotfiles
            ignored = false, -- hide git-ignored files (node_modules, .venv, ...)
            auto_close = false,
            layout = { layout = { position = "left", width = 34 } },
          },
          files = { hidden = true },
          grep = { hidden = true },
        },
      },
    },
  },
}
