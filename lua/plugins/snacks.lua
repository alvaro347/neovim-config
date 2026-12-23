-- snacks.nvim: dashboard, notifier, bufdelete, terminal, toggles, words, indent guides, ...
-- Loaded first from init.lua because it defines the global `Snacks` other plugin files use.
local pack = require("config.pack")
pack.add({ "folke/snacks.nvim" })

vim.g.snacks_animate = false -- no snacks animations

local util = require("config.util")

-- <C-h/j/k/l> in a floating terminal are passed through, in a split they switch windows
local function term_nav(dir)
  ---@param self snacks.terminal
  return function(self)
    return self:is_floating() and "<c-" .. dir .. ">" or vim.schedule(function()
      vim.cmd.wincmd(dir)
    end)
  end
end

require("snacks").setup({
  bigfile = {
    -- snacks' default without its :NoMatchParen, which turns matchparen off in every buffer
    setup = function(ctx)
      vim.b[ctx.buf].matchparen_timeout = 10
      vim.b[ctx.buf].matchparen_insert_timeout = 10
      Snacks.util.wo(0, { foldmethod = "manual", statuscolumn = "", conceallevel = 0 })
      vim.b[ctx.buf].completion = false -- blink.cmp
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(ctx.buf) then
          vim.bo[ctx.buf].syntax = ctx.ft
        end
      end)
    end,
  },
  -- a module listed here is enabled
  quickfile = {},
  indent = {},
  input = {},
  notifier = {},
  scope = {},
  statuscolumn = {},
  words = {},
  terminal = {
    win = {
      keys = {
        nav_h = { "<C-h>", term_nav("h"), desc = "Go to Left Window", expr = true, mode = "t" },
        nav_j = { "<C-j>", term_nav("j"), desc = "Go to Lower Window", expr = true, mode = "t" },
        nav_k = { "<C-k>", term_nav("k"), desc = "Go to Upper Window", expr = true, mode = "t" },
        nav_l = { "<C-l>", term_nav("l"), desc = "Go to Right Window", expr = true, mode = "t" },
        hide_slash = { "<C-/>", "hide", desc = "Hide Terminal", mode = "t" },
        hide_underscore = { "<c-_>", "hide", desc = "which_key_ignore", mode = "t" },
      },
    },
  },
  dashboard = {
    preset = {
      pick = util.pick_open,
      header = [[

███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗
████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║
██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║
██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║
██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║
╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝
                                                  
]],
      -- stylua: ignore
      ---@type snacks.dashboard.Item[]
      keys = {
        { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
        { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
        { icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
        { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles', { root = false })" },
        { icon = " ", key = "c", desc = "Config", action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})" },
        { icon = "󰒲 ", key = "l", desc = "Plugins", action = ":packupdate ++offline" },
        { icon = "󰒲 ", key = "u", desc = "Update Plugins", action = ":packupdate" },
        { icon = " ", key = "q", desc = "Quit", action = ":qa" },
      },
    },
    sections = {
      { section = "header" },
      { section = "keys", gap = 0, padding = 2 },
      { icon = " ", title = "Recent Files", section = "recent_files", indent = 2, padding = 2 },
    },
  },
})

local map = vim.keymap.set
-- stylua: ignore start
map("n", "<leader>n", function() Snacks.notifier.show_history() end, { desc = "Notification History" })

-- rename the file; the language server updates imports
map("n", "<leader>cR", function() Snacks.rename.rename_file() end, { desc = "Rename File" })

-- buffers
map("n", "<leader>bd", function() Snacks.bufdelete() end, { desc = "Delete Buffer" })
map("n", "<leader>bo", function() Snacks.bufdelete.other() end, { desc = "Delete Other Buffers" })
map("n", "<leader>bi", function() Snacks.bufdelete.invisible() end, { desc = "Delete Invisible Buffers" })

-- toggle options
Snacks.toggle.option("spell", { name = "Spelling" }):map("<leader>us")
Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
Snacks.toggle.diagnostics():map("<leader>ud")
Snacks.toggle.inlay_hints():map("<leader>uh")

-- git
if vim.fn.executable("lazygit") == 1 then
  map("n", "<leader>gg", function() Snacks.lazygit({ cwd = util.git() }) end, { desc = "Lazygit (Root Dir)" })
end
map({ "n", "x" }, "<leader>gB", function() Snacks.gitbrowse() end, { desc = "Git Browse (open)" })
map({ "n", "x" }, "<leader>gY", function()
  Snacks.gitbrowse({ open = function(url) vim.fn.setreg("+", url) end, notify = false })
end, { desc = "Git Browse (copy)" })

-- terminal (<c-_>: what some terminals send for <c-/>)
map({ "n", "t" }, "<c-/>", function() Snacks.terminal.focus(nil, { cwd = util.root() }) end, { desc = "Terminal (Root Dir)" })
map({ "n", "t" }, "<c-_>", function() Snacks.terminal.focus(nil, { cwd = util.root() }) end, { desc = "which_key_ignore" })

-- stylua: ignore end
