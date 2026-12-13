return {
  {
    "folke/snacks.nvim",
    opts = {
      dashboard = {
        preset = {
          header = [[
███▄    █ ██▒   █▓ ██▓ ███▄ ▄███▓
 ██ ▀█   █▓██░   █▒▓██▒▓██▒▀█▀ ██▒
▓██  ▀█ ██▒▓██  █▒░▒██▒▓██    ▓██░
▓██▒  ▐▌██▒ ▒██ █░░░██░▒██    ▒██
▒██░   ▓██░  ▒▀█░  ░██░▒██▒   ░██▒
░ ▒░   ▒ ▒   ░ ▐░  ░▓  ░ ▒░   ░  ░
░ ░░   ░ ▒░  ░ ░░   ▒ ░░  ░      ░
   ░   ░ ░     ░░   ▒ ░░      ░
         ░      ░   ░         ░
               ░]],
        },
      },
      picker = {
        hidden = true,
        sources = {
          files = {
            hidden = true, -- Show hidden/dotfiles
          },
          explorer = {
            on_change = function(picker)
              local root = picker.layout and picker.layout.root
              if not (root and root:valid()) then
                return
              end
              local width = 0
              for _, line in ipairs(vim.api.nvim_buf_get_lines(picker.list.win.buf, 0, -1, false)) do
                width = math.max(width, vim.fn.strdisplaywidth(line))
              end
              local min_width, max_width, padding = 20, 40, 2
              local target = math.min(max_width, math.max(min_width, width + padding))
              if target ~= vim.api.nvim_win_get_width(root.win) then
                vim.fn.win_execute(root.win, ("vertical resize %d"):format(target))
              end
            end,
          },
        },
      },
    },
  },
}
