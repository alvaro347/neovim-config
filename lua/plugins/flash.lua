-- flash: jump anywhere with `s` + label, treesitter selection with `S`, f/t across lines.
local pack = require("config.pack")
pack.add({ "folke/flash.nvim" })

pack.later(function()
  -- f/t/F/T go past the current line; f or t again (or ;) repeats, , goes back. They do not work with multiple
  -- cursors, so while there are any (:h multicursor) these keys are Neovim's own.
  local keys = {}
  for _, key in ipairs({ "f", "F", "t", "T", ";", "," }) do
    keys[key] = "<Plug>(flash-" .. key .. ")"
    vim.keymap.set({ "n", "x", "o" }, key, function()
      local ns = vim.api.nvim_create_namespace("nvim.multicursor")
      return #vim.api.nvim_buf_get_extmarks(0, ns, 0, -1, { limit = 1 }) > 0 and key or keys[key]
    end, { expr = true, remap = true, desc = "Flash " .. key })
  end
  require("flash").setup({ modes = { char = { keys = keys } } })
end)

local map = vim.keymap.set
-- stylua: ignore start
map({ "n", "x", "o" }, "s", function() require("flash").jump() end, { desc = "Flash" })
-- no "x": visual S belongs to vim-surround (surround the selection)
map({ "n", "o" }, "S", function() require("flash").treesitter() end, { desc = "Flash Treesitter" })
-- stylua: ignore end
