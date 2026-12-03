-- 通过 zoxide 切换 nvim 的工作目录（项目 root）
-- :Z foo bar   -> 等价于 shell 里的 `z foo bar`，然后 :cd 到结果目录
-- :Z           -> 打开 snacks 的 zoxide picker 交互选择
-- :Z -         -> 回到上一个目录

local function chdir(dir)
  vim.cmd.cd(vim.fn.fnameescape(dir))
  -- 让 zoxide 记录这次访问，保持和 shell 的频率数据一致
  vim.system { "zoxide", "add", dir }
  vim.notify("cwd: " .. vim.fn.fnamemodify(dir, ":~"), vim.log.levels.INFO, { title = "zoxide" })
end

local function pick()
  require("snacks").picker.zoxide {
    confirm = function(picker, item)
      picker:close()
      if item then chdir(item.file) end
    end,
  }
end

return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    commands = {
      Z = {
        function(args)
          if #args.fargs == 0 then return pick() end
          if args.args == "-" then
            vim.cmd.cd "-"
            return vim.notify(
              "cwd: " .. vim.fn.fnamemodify(vim.fn.getcwd(), ":~"),
              vim.log.levels.INFO,
              { title = "zoxide" }
            )
          end

          -- 已存在的路径直接 cd，否则交给 zoxide 查询
          local path = vim.fn.fnamemodify(vim.fn.expand(args.args), ":p")
          if vim.fn.isdirectory(path) == 1 then return chdir(path) end

          local cmd = vim.list_extend({ "zoxide", "query", "--exclude", vim.fn.getcwd(), "--" }, args.fargs)
          local res = vim.system(cmd, { text = true }):wait()
          local dir = vim.trim(res.stdout or "")
          if res.code ~= 0 or dir == "" then
            vim.notify("zoxide: no match for " .. args.args, vim.log.levels.WARN, { title = "zoxide" })
            return
          end
          chdir(dir)
        end,
        nargs = "*",
        complete = function(arglead)
          local res = vim.system({ "zoxide", "query", "--list", "--", arglead }, { text = true }):wait()
          return vim.split(res.stdout or "", "\n", { trimempty = true })
        end,
        desc = "cd to directory via zoxide",
      },
    },
    mappings = {
      n = {
        ["<Leader>fz"] = { pick, desc = "Zoxide: change cwd" },
      },
    },
  },
}
