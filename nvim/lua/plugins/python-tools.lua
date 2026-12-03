-- Mason cannot build Python virtualenvs on this machine (python3-venv missing),
-- so basedpyright and sqlfluff come from `uv tool install` and are used from PATH.
-- To go back to Mason, run `sudo apt install python3-venv` and delete this file.
return {
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = vim.tbl_filter(function(pkg)
        return pkg ~= "sqlfluff" and pkg ~= "basedpyright"
      end, opts.ensure_installed or {})
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = { servers = { basedpyright = { mason = false } } },
  },
}
