-- conform: formats on save and with <leader>cf; the only thing that formats on save. Per buffer it runs the
-- formatters below or, when none is available, the LSP server's formatting (e.g. dartls via flutter-tools).
-- Project config wins: prettierd only where the project configures prettier, stylua uses a repo's
-- stylua.toml, dartls takes the line width from analysis_options.yaml (formatter: page_width, else 80).
-- stylua/shfmt/prettierd come from mason. Indentation per language: lua/config/languages.lua.
local pack = require("config.pack")
pack.add({ "stevearc/conform.nvim" })

-- Per-language formatting ------------------------------------------------------------------------------

-- prettierd only where the project configures prettier (require_cwd below); elsewhere the LSP formats
local web = { "prettierd" }

local formatters_by_ft = {
  lua = { "stylua" },
  sh = { "shfmt" },
  css = web,
  html = web,
  javascript = web,
  javascriptreact = web,
  json = web,
  jsonc = web,
  less = web,
  markdown = web,
  scss = web,
  typescript = web,
  typescriptreact = web,
  yaml = web,
}
-- dart: no entry; dartls (started by flutter-tools) formats it through the LSP fallback

-- Not formatted on save; <leader>cf still formats them
-- dart: dart format re-joins hand-split widgets (Dart 3.7+ ignores trailing commas unless the repo's
-- analysis_options.yaml has formatter: trailing_commas: preserve) and splits long lines
local no_save = { sh = true, yaml = true, proto = true, dart = true }

-- conform ----------------------------------------------------------------------------------------------

require("conform").setup({
  default_format_opts = { timeout_ms = 3000, lsp_format = "fallback" },
  notify_no_formatters = false,
  formatters_by_ft = formatters_by_ft,
  formatters = {
    prettierd = { require_cwd = true },
    -- Indentation comes from the buffer (lua/config/languages.lua, or a repo's .editorconfig), so typing
    -- and formatting agree. A repo's own stylua.toml wins: no overrides are passed then.
    stylua = {
      prepend_args = function(_, ctx)
        if vim.fs.root(ctx.dirname, { "stylua.toml", ".stylua.toml" }) then
          return {}
        end
        local style = vim.bo[ctx.buf].expandtab and "Spaces" or "Tabs"
        return { "--indent-type", style, "--indent-width", tostring(ctx.shiftwidth) }
      end,
    },
  },
  format_on_save = function(buf)
    if not no_save[vim.bo[buf].filetype] then
      return {} -- default_format_opts
    end
  end,
})

-- gq: conform's where it has a formatter for the file; elsewhere Neovim's default (the LSP's gq, or plain
-- text formatting). Decided when the file opens: after adding a .prettierrc, :e the file.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("user_conform_gq", { clear = true }),
  pattern = vim.tbl_keys(formatters_by_ft),
  callback = function(ev)
    if #require("conform").list_formatters(ev.buf) > 0 then
      vim.bo[ev.buf].formatexpr = "v:lua.require'conform'.formatexpr()"
    end
  end,
})

vim.keymap.set({ "n", "x" }, "<leader>cf", function()
  require("conform").format()
end, { desc = "Format" })
