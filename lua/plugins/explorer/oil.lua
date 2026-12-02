return {
  {
    "stevearc/oil.nvim",
    opts = function(_, opts)
      return require("astrocore").extend_tbl(opts, {
        keymaps = {
          ["<BS>"] = "actions.parent",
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
