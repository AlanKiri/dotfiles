-- AstroLSP allows you to customize the features in AstroNvim's LSP configuration engine
-- Configuration documentation can be found with `:h astrolsp`

---@type LazySpec
return {
  "AstroNvim/astrolsp",
  ---@type AstroLSPOpts
  opts = {
    features = {
      inlay_hints = true, -- show inlay hints (e.g. parameter names) like Zed
    },
    -- language servers to enable through lspconfig
    -- resolved from PATH, so both mason-installed and system binaries work
    servers = { "clangd" },
    ---@diagnostic disable: missing-fields
    config = {
      clangd = {
        -- background index powers cross-file go-to-definition/completion
        cmd = { "clangd", "--background-index" },
      },
    },
  },
}
