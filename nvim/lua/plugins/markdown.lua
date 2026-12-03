-- Use the repo-tracked markdownlint-cli2 config (disables MD013 line-length noise).
return {
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters = {
        ["markdownlint-cli2"] = {
          args = { "--config", vim.fn.stdpath("config") .. "/.markdownlint-cli2.yaml", "-" },
        },
      },
    },
  },
}
