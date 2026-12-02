return {
  {
    "stevearc/oil.nvim",
    opts = function(_, opts)
      return require("astrocore").extend_tbl(opts, {
        use_default_keymaps = false,
        keymaps = {
          ["<BS>"] = { "actions.parent", mode = "n" },
          ["l"] = { "actions.select", mode = "n" },
          ["<CR>"] = "actions.select",
          ["h"] = { "actions.parent", mode = "n" },
          ["r"] = { "actions.refresh", mode = "n" },
          ["s"] = { "actions.select", mode = "n", opts = { vertical = true } },
          ["S"] = { "actions.select", mode = "n", opts = { horizontal = true } },
          ["q"] = { "actions.close", mode = "n" },
          ["."] = { "actions.toggle_hidden", mode = "n" },
          ["<C-s>"] = { require("oil").save(), mode = "n" },
          ["?"] = { "actions.show_help", mode = "n" },
          ["<C-p>"] = "actions.preview",
          ["_"] = { "actions.open_cwd", mode = "n" },
          ["`"] = { "actions.cd", mode = "n" },
          ["g~"] = { "actions.cd", opts = { scope = "tab" }, mode = "n" },
          ["gs"] = { "actions.change_sort", mode = "n" },
          ["gx"] = "actions.open_external",
          ["g."] = { "actions.toggle_hidden", mode = "n" },
          ["g\\"] = { "actions.toggle_trash", mode = "n" },
        },
      })
    end,
  },
  {
    "AstroNvim/astrocore",
    opts = function(_, opts)
      opts.mappings = opts.mappings or {}
      opts.mappings.n = opts.mappings.n or {}
      opts.mappings.n["<Leader>O"] = {
        function() require("oil").open_float() end,
        desc = "Open folder in Oil (float)",
      }
    end,
  },
}
