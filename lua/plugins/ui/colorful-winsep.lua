-- 不参与“分屏边框”计算的侧边栏 filetype：
-- 和这些窗口相邻的那一侧不画边框，聚焦到它们时也隐藏全部边框
local sidebar_filetypes = { "neo-tree", "NvimTree", "aerial", "Outline", "edgy" }

local function is_sidebar(winnr)
  local buf = vim.fn.winbufnr(winnr)
  return buf ~= -1 and vim.tbl_contains(sidebar_filetypes, vim.bo[buf].filetype)
end

return {
  "nvim-zh/colorful-winsep.nvim",
  opts = {
    border = "rounded", -- 圆角：╭ ╮ ╰ ╯
    excluded_ft = vim.list_extend({ "packer", "TelescopePrompt", "mason" }, vim.deepcopy(sidebar_filetypes)),
  },
  config = function(_, opts)
    -- 插件没有“忽略相邻窗口”的选项，这里覆盖它的两个工具函数：
    -- 1. 相邻窗口是侧边栏时，视为“没有相邻窗口”，这一侧就不画边框
    -- 2. 插件在“只有 2 个窗口”时会进入指示器模式，只画半条边框；
    --    这里让它永远认为不是 2 个窗口，边框始终画满整条
    local utils = require "colorful-winsep.utils"
    local has_adjacent_win = utils.has_adjacent_win
    utils.has_adjacent_win = function(direction)
      if not has_adjacent_win(direction) then return false end
      return not is_sidebar(vim.fn.winnr(direction))
    end
    utils.count_windows = function() return 0 end

    require("colorful-winsep").setup(opts)
  end,
}
