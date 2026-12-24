-- grug-far: search and replace across files (<leader>sr, :GrugFar). Loaded on first use.
local pack = require("config.pack")
pack.lazy({ "MagicDuck/grug-far.nvim" }, { cmd = { "GrugFar", "GrugFarWithin" } })

vim.keymap.set({ "n", "x" }, "<leader>sr", function()
  pack.load("grug-far.nvim")
  local ext = vim.bo.buftype == "" and vim.fn.expand("%:e")
  require("grug-far").open({
    transient = true,
    prefills = { filesFilter = ext and ext ~= "" and "*." .. ext or nil },
  })
end, { desc = "Search and Replace" })

-- Every shortcut set in this config on one page, grouped by file (= plugin), read fresh each time.
-- Edit a line, then \l saves it to its file (\s: all edits); <CR> goes to the file; zM/zR fold/unfold the groups.
vim.keymap.set("n", "<leader>sK", function()
  pack.load("grug-far.nvim")
  require("grug-far").open({
    transient = true,
    startInInsertMode = false,
    -- own tab, in the config folder: short file names, and the cwd elsewhere stays as it is
    windowCreationCommand = "tab split | tcd " .. vim.fn.fnameescape(vim.fn.stdpath("config")),
    prefills = { search = [=[(map|keymap\.set)\(["{]]=], flags = "--sort path" },
  })
end, { desc = "My Key Maps (edit)" })
