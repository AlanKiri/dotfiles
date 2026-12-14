-- Customize Treesitter

---@type LazySpec
return {
  "nvim-treesitter/nvim-treesitter",
  opts = {
    ensure_installed = {
      "c",
      "cpp", -- .h files are detected as cpp
      "lua",
      "vim",
      -- add more arguments for adding more treesitter parsers
    },
  },
}
