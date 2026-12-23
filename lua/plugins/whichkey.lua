-- which-key: shows available keybindings after a prefix (<leader>, g, z, ...).
local pack = require("config.pack")
pack.add({ "folke/which-key.nvim" })

pack.later(function()
  require("which-key").setup({
    preset = "helix",
    spec = {
      {
        mode = { "n", "x" },
        { "<leader>c", group = "code" },
        { "<leader>ci", group = "claude" },
        { "<leader>f", group = "file/find" },
        { "<leader>g", group = "git" },
        { "<leader>gh", group = "hunks" },
        { "<leader>s", group = "search" },
        { "<leader>u", group = "ui" },
        { "<leader>x", group = "diagnostics/quickfix" },
        { "[", group = "prev" },
        { "]", group = "next" },
        { "g", group = "goto" },
        { "z", group = "fold" },
        {
          "<leader>b",
          group = "buffer",
          expand = function()
            return require("which-key.extras").expand.buf()
          end,
        },
        {
          "<leader>w",
          group = "windows",
          proxy = "<c-w>",
          expand = function()
            return require("which-key.extras").expand.win()
          end,
        },
        -- shorter than Neovim's own description of gx
        { "gx", desc = "Open with system app" },
      },
    },
  })
end)
