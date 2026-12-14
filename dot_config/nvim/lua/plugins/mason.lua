-- Customize Mason

---@type LazySpec
return {
  -- use mason-tool-installer for automatically installing Mason packages
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    -- overrides `require("mason-tool-installer").setup(...)`
    opts = {
      -- Make sure to use the names found in `:Mason`
      ensure_installed = {
        -- install language servers
        "lua-language-server",
        "pyright",
        "clangd",

        -- install formatters
        "stylua",
        "black",
        "isort",
        "ruff",
        "shfmt",
        "prettierd",

        -- install debuggers
        "debugpy",

        -- install any other package
        "tree-sitter-cli",
        "eslint-lsp",
        "tailwindcss-language-server",
        "typescript-language-server",
      },
    },
  },
}
