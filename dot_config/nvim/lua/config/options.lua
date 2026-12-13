-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

vim.opt.wrap = true
vim.opt.linebreak = true                -- wrap at word boundaries
vim.opt.breakindent = true              -- keep indent on wrapped lines
vim.opt.breakindentopt = "shift:2"      -- shift wrapped lines by 2 spaces
vim.opt.showbreak = "↪ "                -- marker for wrapped lines
vim.opt.smoothscroll = true             -- scroll by screen lines

vim.opt.numberwidth = 1
vim.opt.signcolumn = "auto"
