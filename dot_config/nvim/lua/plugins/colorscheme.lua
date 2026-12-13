return {
  -- Unused default LazyVim colorschemes - do not load
  { "folke/tokyonight.nvim", enabled = false },
  { "catppuccin", enabled = false },
  {
    "vague2k/vague.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      transparent = false,
    },
  },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "vague" },
  },
}
