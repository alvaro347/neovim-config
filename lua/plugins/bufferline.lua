-- bufferline: buffer tabs at the top (<S-h>/<S-l> to cycle, <leader>bp/bP to pin).
local pack = require("config.pack")
pack.add({ "akinsho/bufferline.nvim" })

local icons = require("config.icons")

require("bufferline").setup({
  options = {
    -- stylua: ignore
    close_command = function(n) Snacks.bufdelete(n) end,
    -- stylua: ignore
    right_mouse_command = function(n) Snacks.bufdelete(n) end,
    diagnostics = "nvim_lsp",
    always_show_bufferline = false,
    diagnostics_indicator = function(_, _, diag)
      local ret = (diag.error and icons.diagnostics.Error .. diag.error .. " " or "")
        .. (diag.warning and icons.diagnostics.Warn .. diag.warning or "")
      return vim.trim(ret)
    end,
    offsets = {
      { filetype = "neo-tree", text = "Neo-tree", highlight = "Directory", text_align = "left" },
    },
  },
})

local map = vim.keymap.set
-- stylua: ignore start
map("n", "<leader>bp", "<Cmd>BufferLineTogglePin<CR>", { desc = "Toggle Pin" })
map("n", "<leader>bP", "<Cmd>BufferLineGroupClose ungrouped<CR>", { desc = "Delete Non-Pinned Buffers" })
map("n", "<S-h>", "<cmd>BufferLineCyclePrev<cr>", { desc = "Prev Buffer" })
map("n", "<S-l>", "<cmd>BufferLineCycleNext<cr>", { desc = "Next Buffer" })
-- one step per count: cycle(n) jumps to the first/last buffer when n steps past the end
map("n", "[b", function() for _ = 1, vim.v.count1 do require("bufferline").cycle(-1) end end, { desc = "Prev Buffer" })
map("n", "]b", function() for _ = 1, vim.v.count1 do require("bufferline").cycle(1) end end, { desc = "Next Buffer" })
-- stylua: ignore end
