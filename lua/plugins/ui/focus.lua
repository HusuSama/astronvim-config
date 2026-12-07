local ignore_filetypes = { "neo-tree" }
local ignore_buftypes = { "nofile", "prompt", "popup" }

--- 判断是否在进行diff操作，如果是diff操作不启用focus
local function in_diff_tab()
  -- 处理 diffview 插件
  local diffview = package.loaded["diffview.lib"]
  if diffview and diffview.get_current_view then
    if diffview.get_current_view() ~= nil then return true end
  end

  -- 处理 codediff 插件
  local codediff = package.loaded["codediff"]
  if codediff and codediff.get_session then
    if codediff.get_session() ~= nil then return true end
  end
end

local augroup = vim.api.nvim_create_augroup("FocusDiable", { clear = true })

vim.api.nvim_create_autocmd("WinEnter", {
  group = augroup,
  callback = function(_)
    if vim.tbl_contains(ignore_buftypes, vim.bo.buftype) then
      vim.w.focus_disable = true
    else
      vim.w.focus_disable = false
    end
  end,
  desc = "Disable focus autoresize for BufType",
})

vim.api.nvim_create_autocmd("FileType", {
  group = augroup,
  callback = function(_)
    if vim.tbl_contains(ignore_filetypes, vim.bo.filetype) then
      vim.b.focus_disable = true
    else
      vim.b.focus_disable = false
    end
  end,
  desc = "Disable focus autoresize for FileType",
})

-- 聚焦窗口占编辑区的比例
local focus_ratio = 0.8
-- 常驻侧边栏：计算比例时扣除它们占用的宽度
local sidebar_filetypes = { "neo-tree", "NvimTree", "aerial", "Outline" }

-- 当前 tab 中侧边栏占用的列数（窗口宽度 + 1 列分隔线）
local function sidebar_width()
  local total = 0
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if
      vim.api.nvim_win_get_config(win).relative == ""
      and vim.tbl_contains(sidebar_filetypes, vim.bo[buf].filetype)
    then
      total = total + vim.api.nvim_win_get_width(win) + 1
    end
  end
  return total
end

local function focus_size()
  return {
    width = math.floor((vim.o.columns - sidebar_width()) * focus_ratio),
    height = math.floor((vim.o.lines - vim.o.cmdheight) * focus_ratio),
  }
end

return {
  "nvim-focus/focus.nvim",
  version = false,
  opts = function()
    local size = focus_size()
    return {
      autoresize = {
        enable = true,
        width = size.width, -- > 0 时使用固定宽度，代替默认的黄金比例
        height = size.height,
      },
    }
  end,
  config = function(_, opts)
    local focus = require "focus"
    focus.setup(opts)

    -- 每次调整前按当前可用宽度重新计算：
    -- focus 的自动命令通过 require("focus").resize() 调用，包一层即可覆盖所有场景
    local resize = focus.resize
    focus.resize = function(...)
      -- 如果是在 diff 操作，直接跳过配置
      if in_diff_tab() then return end
      local size = focus_size()
      focus.config.autoresize.width = size.width
      focus.config.autoresize.height = size.height
      return resize(...)
    end

    local function refresh()
      vim.schedule(function() focus.resize() end)
    end

    -- 窗口尺寸变化、侧边栏打开/关闭时重新调整
    vim.api.nvim_create_autocmd("VimResized", {
      group = augroup,
      callback = refresh,
      desc = "Recompute focus.nvim size on VimResized",
    })
    vim.api.nvim_create_autocmd("WinClosed", {
      group = augroup,
      callback = function(args)
        local win = tonumber(args.match)
        if win and vim.api.nvim_win_is_valid(win) then
          local ft = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
          if vim.tbl_contains(sidebar_filetypes, ft) then refresh() end
        end
      end,
      desc = "Recompute focus.nvim size when sidebar closes",
    })
    vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
      group = augroup,
      callback = function(args)
        if not vim.tbl_contains(sidebar_filetypes, vim.bo[args.buf].filetype) then return end
        vim.schedule(function()
          -- 焦点可能在侧边栏内（focus 对其禁用），这时改为调整上一个窗口
          local target = vim.api.nvim_get_current_win()
          if vim.tbl_contains(sidebar_filetypes, vim.bo.filetype) then target = vim.fn.win_getid(vim.fn.winnr "#") end
          if target ~= 0 and vim.api.nvim_win_is_valid(target) then
            vim.api.nvim_win_call(target, function() focus.resize() end)
          end
        end)
      end,
      desc = "Recompute focus.nvim size when sidebar opens",
    })
  end,
}
