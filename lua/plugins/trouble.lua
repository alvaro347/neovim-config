-- trouble: diagnostics panel (<leader>xx, <leader>xX) and the symbol path in the statusline (lualine.lua).
local pack = require("config.pack")
pack.add({ "folke/trouble.nvim" })

-- setup() must run before anything requires a trouble.sources.* module (fzf.lua does),
-- otherwise the sources register their modes into a config that setup() then replaces.
require("trouble").setup({
  modes = {
    lsp = {
      win = { position = "right" },
    },
  },
})

local map = vim.keymap.set
map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Diagnostics (Trouble)" })
map("n", "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", { desc = "Buffer Diagnostics (Trouble)" })
