-- Shortcuts for Neovim's own functions, loaded from init.lua after all plugins. A plugin's shortcuts live
-- in its file, lua/plugins/<plugin>.lua. Neovim's defaults: :h default-mappings.

local map = vim.keymap.set

-- Moving ------------------------------------------------------------------------------------------------

-- by screen line in wrapped text
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { desc = "Down", expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })
map({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", { desc = "Up", expr = true, silent = true })

-- n always searches down and N up (:h v:searchforward), centered in Normal mode
map("n", "n", "'Nn'[v:searchforward].'zzzv'", { expr = true, desc = "Next Search Result" })
map({ "x", "o" }, "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map("n", "N", "'nN'[v:searchforward].'zzzv'", { expr = true, desc = "Prev Search Result" })
map({ "x", "o" }, "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })

-- half page, centered
if vim.fn.has("macunix") == 1 then
  map("n", "<D-d>", "<C-d>zz", { desc = "Half Page Down (centered)" })
  map("n", "<D-u>", "<C-u>zz", { desc = "Half Page Up (centered)" })
else
  map("n", "<C-d>", "<C-d>zz", { desc = "Half Page Down (centered)" })
  map("n", "<C-u>", "<C-u>zz", { desc = "Half Page Up (centered)" })
end

-- Windows and files -------------------------------------------------------------------------------------

for key, dir in pairs({ h = "Left", j = "Lower", k = "Upper", l = "Right" }) do
  map("n", "<C-" .. key .. ">", "<C-w>" .. key, { desc = "Go to " .. dir .. " Window" })
end

map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase Window Height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease Window Height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease Window Width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase Window Width" })

map("n", "<leader>-", "<C-W>s", { desc = "Split Window Below" })
map("n", "<leader>|", "<C-W>v", { desc = "Split Window Right" })
map("n", "<leader>wd", "<C-W>c", { desc = "Delete Window" })

map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New File" })

-- netrw in the file's folder (<F1>: its keys); pressed again: back to the file
vim.g.netrw_altfile = 1 -- <C-^> in netrw returns to the file, not to the previous folder
map("n", "<leader>pv", function()
  if vim.bo.filetype ~= "netrw" then
    return "<cmd>Explore<cr>"
  end
  return vim.fn.bufnr("#") > 0 and "<C-^>" or "<cmd>enew<cr>"
end, { expr = true, desc = "Netrw Toggle" })

-- `nvim <dir>` and :e <dir> open Neovim's own viewer (:h dir). Keep its folders out of bufferline, and drop the
-- folder it sets as current directory (after this event): pickers would open files relative to it.
vim.api.nvim_create_autocmd("User", {
  group = vim.api.nvim_create_augroup("user_dir", { clear = true }),
  pattern = "DirReadPost",
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.bo[ev.buf].bufhidden = "delete"
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(ev.buf) then
        vim.api.nvim_buf_call(ev.buf, function()
          vim.cmd("bcd!")
        end)
      end
    end)
  end,
})

-- Editing -----------------------------------------------------------------------------------------------

-- Escape also clears search highlights, stops a snippet and, in Normal mode, removes the extra cursors
-- (:h multicursor; gQ brings them back). Neovim's own key for that, <C-l>, moves windows here.
map({ "i", "n", "s" }, "<esc>", function()
  vim.cmd("noh")
  vim.snippet.stop()
  if vim.fn.mode() == "n" then
    vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
  end
  return "<esc>"
end, { expr = true, desc = "Escape, clear highlights and cursors" })

-- Multicursor: add a cursor here and select the next match of the selection, or of the word under the
-- cursor (same case). Again: one more match; to skip one: <Esc>, n, <C-n>. Then c, d, I or A edits them all.
map({ "n", "x" }, "<C-n>", function()
  if vim.v.cascading then
    return -- Neovim repeats mappings at every cursor; this one places them all itself
  end
  local ns = vim.api.nvim_create_namespace("nvim.multicursor")
  local cursors = vim.api.nvim_buf_get_extmarks(0, ns, 0, -1, {})
  local mode, word = vim.fn.mode(), vim.fn.expand("<cword>")
  if #cursors == 0 then
    local text, pat = word, "%s"
    if mode ~= "n" then
      text = table.concat(vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = mode }), "\n")
    elseif vim.fn.match(word, [[^\k\+$]]) == 0 then
      pat = [[\<%s\>]]
    end
    if text == "" then
      return
    end
    vim.fn.setreg("/", [[\C\V]] .. pat:format((vim.fn.escape(text, [[\]]):gsub("\n", [[\n]]))))
  end
  -- the cursors must be gone while this one moves, or they move along
  vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
  if mode ~= "n" then
    vim.cmd("normal! \27")
  end
  local pat = vim.fn.getreg("/")
  vim.fn.search(pat, "ceW")
  vim.fn.search(pat, "bcW")
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  vim.fn.search(pat, "w")
  vim.cmd("normal! zv")
  cursors[#cursors + 1] = { 0, row - 1, col }
  for _, c in ipairs(cursors) do
    vim.api.nvim_buf_set_extmark(0, ns, c[2], c[3], {})
  end
  vim.v.hlsearch = 1
  vim.api.nvim_feedkeys("gn", "ni", false) -- typed, not :normal, so it selects at every cursor
end, { desc = "Add Cursor, Next Match" })

-- Move [count] lines down/up and reindent; a selection at the buffer's edge just stays selected (the
-- plain ":move" fails there with E16 and drops it). "x", not "v": in Select mode typed keys replace it.
local function move_selection(down)
  return function()
    local top, bot = vim.fn.line("v"), vim.fn.line(".")
    top, bot = math.min(top, bot), math.max(top, bot)
    local n = math.min(vim.v.count1, down and vim.fn.line("$") - bot or top - 1)
    if n == 0 then
      return ""
    end
    return down and (":<C-u>'<,'>move '>+%d<cr>gv=gv"):format(n) or (":<C-u>'<,'>move '<-%d<cr>gv=gv"):format(n + 1)
  end
end
map("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move Down" })
map("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move Up" })
map("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move Down" })
map("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move Up" })
map("x", "<A-j>", move_selection(true), { expr = true, desc = "Move Down" })
map("x", "<A-k>", move_selection(false), { expr = true, desc = "Move Up" })

-- J joins lines without moving the cursor ([count] still joins that many lines)
map("n", "J", function()
  local view = vim.fn.winsaveview()
  local ok, err = pcall(vim.cmd.normal, { math.max(vim.v.count, 2) .. "J", bang = true })
  vim.fn.winrestview(view)
  if not ok then -- e.g. E21 in a help buffer: show it like the built-in J does, without a Lua traceback
    vim.api.nvim_echo({ { (tostring(err):gsub("^.-(E%d+:)", "%1")) } }, true, { err = true })
  end
end, { desc = "Join Lines (keep cursor)" })

-- keep the selection after indenting
map("x", "<", "<gv", { desc = "Indent Left" })
map("x", ">", ">gv", { desc = "Indent Right" })

-- grow/shrink the selection by syntax node (native an/in)
map("x", "+", "an", { remap = true, desc = "Grow Selection" })
map("x", "-", "in", { remap = true, desc = "Shrink Selection" })

map("n", "<leader>cc", "gcc", { remap = true, desc = "Comment Line" })

-- undo break-points
map("i", ",", ",<c-g>u")
map("i", ".", ".<c-g>u")
map("i", ";", ";<c-g>u")

-- Code (LSP and diagnostics) ----------------------------------------------------------------------------

map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line Diagnostics" })
map("n", "<leader>R", vim.lsp.buf.rename, { desc = "LSP Rename" })
map("n", "<leader>cA", function()
  vim.lsp.buf.code_action({ apply = true, context = { only = { "source" }, diagnostics = {} } })
end, { desc = "Source Action" })

-- only with a language server: elsewhere gD stays Neovim's text search
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user_lsp_keymaps", { clear = true }),
  callback = function(ev)
    map("n", "gD", vim.lsp.buf.declaration, { buf = ev.buf, desc = "Goto Declaration" })
  end,
})
