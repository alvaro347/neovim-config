-- todo-comments: highlight and search TODO/FIX/HACK/... comments (]t/[t, <leader>st).
local pack = require("config.pack")
pack.add({ "nvim-lua/plenary.nvim", "folke/todo-comments.nvim" })

pack.later(function()
  require("todo-comments").setup({})
end)

local map = vim.keymap.set
-- stylua: ignore start
map("n", "]t", function() require("todo-comments").jump_next() end, { desc = "Next Todo Comment" })
map("n", "[t", function() require("todo-comments").jump_prev() end, { desc = "Previous Todo Comment" })
map("n", "<leader>st", function() require("todo-comments.fzf").todo() end, { desc = "Todo" })
-- stylua: ignore end
