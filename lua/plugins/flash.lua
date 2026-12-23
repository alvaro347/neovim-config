-- flash: jump anywhere with `s` + label, treesitter selection with `S`.
local pack = require("config.pack")
pack.add({ "folke/flash.nvim" })

pack.later(function()
  -- native f/t: flash's versions do not work with multiple cursors (:h multicursor)
  require("flash").setup({ modes = { char = { enabled = false } } })
end)

local map = vim.keymap.set
-- stylua: ignore start
map({ "n", "x", "o" }, "s", function() require("flash").jump() end, { desc = "Flash" })
-- no "x": visual S belongs to vim-surround (surround the selection)
map({ "n", "o" }, "S", function() require("flash").treesitter() end, { desc = "Flash Treesitter" })
-- stylua: ignore end
