---@type LazySpec
return {
  -- pinned to master: AstroNvim's snapshot (v2.7.0) predates the nvim
  -- 0.12 treesitter API changes and crashes on TSNode:start(); drop
  -- this once a fixed aerial release lands in the snapshot
  {
    "stevearc/aerial.nvim",
    commit = "28fe6e822ae344544c379d60fcb13c9519a1f08a",
  },
}
