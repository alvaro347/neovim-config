-- lualine: statusline.
local pack = require("config.pack")
pack.add({ "nvim-lualine/lualine.nvim" })

local icons = require("config.icons")

-- PERF: lualine dofile()s its own modules; plain require goes through the vim.loader cache
require("lualine_require").require = require

--- Name of the file's git repository, nil outside one
local function repo_name()
  local root = vim.fs.root(0, ".git")
  return root and vim.fs.basename(root)
end

--- Folder of the file inside its git repository (elsewhere from ~), shortened to first/…/last
local function folder()
  local file = vim.bo.buftype == "" or vim.bo.filetype == "directory"
  if not file or vim.api.nvim_buf_get_name(0) == "" then
    return ""
  end
  local dir = vim.fn.expand("%:p:h")
  local root = vim.fs.root(0, ".git")
  dir = root and vim.fs.relpath(root, dir) or vim.fn.fnamemodify(dir, ":~")
  if dir == "." then
    return ""
  end
  local parts = vim.split(dir, "/", { plain = true })
  if #parts > 2 then
    dir = parts[1] .. "/…/" .. parts[#parts]
  end
  return (dir:gsub("%%", "%%%%")) .. "/"
end

--- Statusline theme derived from the current colorscheme, filled with the cursorline bg.
--- lualine's built-in "auto" theme is not enough here: it returns a colorscheme-shipped
--- lualine theme whenever one exists (zenbones ships one), and otherwise builds its
--- sections from the `Normal` and `StatusLine` backgrounds — which the transparent themes
--- here leave unset, so it falls back to `#000000` and paints a solid black strip. Build
--- the theme instead: the mode accent keeps the outside blocks, and every other section
--- takes the background of the selected line (`CursorLine`), a group colorschemes fill
--- even in transparent mode, so the bar reads as one surface in the same tone as the
--- cursorline instead of letting the terminal show through mid-statusline.
local function statusline_theme()
  local utils = require("lualine.utils.utils")
  --- First `fg` among `groups`, or `fallback`
  local function fg(groups, fallback)
    return utils.extract_color_from_hllist("fg", groups, fallback)
  end
  --- Perceived brightness of `#rrggbb`, 0..1
  local function brightness(hex)
    local r, g, b = hex:match("^#(%x%x)(%x%x)(%x%x)$")
    if not r then
      return 0
    end
    return (tonumber(r, 16) * 2 + tonumber(g, 16) * 3 + tonumber(b, 16)) / 6 / 255
  end

  local text = fg({ "Normal", "StatusLine" }, "#cccccc")
  local dim = fg({ "Comment", "NonText" }, text)
  -- the background for the whole bar: the selected line, from a group the colorscheme
  -- fills even in transparent mode (`Normal`/`StatusLine` have no bg there)
  local block = utils.extract_color_from_hllist("bg", { "CursorLine", "ColorColumn", "Visual" }, "#1c1c1c")
  --- Readable text on an accent-coloured block
  local function on_accent(accent)
    return brightness(accent) > 0.5 and block or text
  end

  -- One accent per mode, first candidate group that resolves to a colour no earlier
  -- mode already took (themes reuse one colour for several groups — gruvbox-material
  -- paints both `Function` and `String` green, which would make normal and insert
  -- indistinguishable)
  local candidates = {
    { "normal", { "Function", "Directory", "Identifier", "Type" } },
    { "insert", { "String", "MoreMsg", "Constant" } },
    { "visual", { "Special", "Boolean", "Constant", "Type" } },
    { "replace", { "Number", "Type", "Special" } },
    { "command", { "Statement", "Keyword", "Identifier" } },
  }
  local accents, taken = {}, {}
  for _, entry in ipairs(candidates) do
    local mode, groups = entry[1], entry[2]
    local accent, first
    for _, group in ipairs(groups) do
      local color = fg({ group })
      first = first or color
      if color and not taken[color] then
        accent = color
        break
      end
    end
    accent = accent or first or text
    taken[accent] = true
    accents[mode] = accent
  end
  accents.terminal = accents.insert

  local theme = {}
  for mode, accent in pairs(accents) do
    theme[mode] = {
      a = { bg = accent, fg = on_accent(accent), gui = "bold" }, -- mode / the clock
      b = { bg = block, fg = accent }, -- branch / progress + location
      c = { bg = block, fg = text }, -- the fill: path, diagnostics, diff
    }
  end
  theme.inactive = {
    a = { bg = block, fg = dim, gui = "bold" },
    b = { bg = block, fg = dim },
    c = { bg = block, fg = dim },
  }
  return theme
end

-- LSP symbol path under the cursor (trouble.nvim), created once trouble is loaded
local symbols
local trouble_symbols = {
  function()
    return symbols.get()
  end,
  cond = function()
    if not symbols and package.loaded.trouble then
      symbols = require("trouble").statusline({
        mode = "symbols",
        groups = {},
        title = false,
        filter = { range = true },
        format = "{kind_icon}{symbol.name:Normal}",
        hl_group = "lualine_c_normal",
      })
    end
    return symbols ~= nil and symbols.has()
  end,
}

require("lualine").setup({
  options = {
    theme = statusline_theme, -- a function, so lualine re-derives it on every `:colorscheme`
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch" },
    lualine_c = {
      {
        function()
          return "󱉭 " .. repo_name():gsub("%%", "%%%%")
        end,
        cond = function()
          return repo_name() ~= nil
        end,
        color = function()
          return { fg = Snacks.util.color("Special") }
        end,
      },
      {
        "diagnostics",
        symbols = {
          error = icons.diagnostics.Error,
          warn = icons.diagnostics.Warn,
          info = icons.diagnostics.Info,
          hint = icons.diagnostics.Hint,
        },
      },
      { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
      { folder, separator = "", padding = { left = 1, right = 0 } },
      { "filename", color = { gui = "bold" }, symbols = { unnamed = "" }, padding = { left = 0, right = 1 } },
      trouble_symbols,
    },
    lualine_x = {
      {
        "diff",
        symbols = { added = icons.git.added, modified = icons.git.modified, removed = icons.git.removed },
        -- counts from gitsigns instead of running git diff
        source = function()
          local gs = vim.b.gitsigns_status_dict
          return gs and { added = gs.added, modified = gs.changed, removed = gs.removed }
        end,
      },
    },
    lualine_y = {
      { "progress", separator = " ", padding = { left = 1, right = 0 } },
      { "location", padding = { left = 0, right = 1 } },
    },
    lualine_z = {
      function()
        return " " .. os.date("%R")
      end,
    },
  },
  extensions = { "neo-tree", "fzf" },
})
