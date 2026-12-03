-- HTML and CSS have no LazyVim extra: configure their language servers directly.
-- Mason installs them automatically on first use.
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        html = {},
        cssls = {},
        emmet_language_server = {}, -- expand abbreviations such as ul>li*3
      },
    },
  },
}
