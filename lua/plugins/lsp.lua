-- LSP: diagnostics and per-server settings. Keymaps: config/keymaps.lua, pickers in fzf.lua. The servers are listed (and enabled) in
-- lua/config/lsp_servers.lua; base server configs come from nvim-lspconfig's lsp/ files.
local pack = require("config.pack")
pack.add({ "neovim/nvim-lspconfig" })
require("config.lsp_servers")

local icons = require("config.icons")

vim.diagnostic.config({
  virtual_text = { source = "if_many", prefix = "●" },
  severity_sort = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = icons.diagnostics.Error,
      [vim.diagnostic.severity.WARN] = icons.diagnostics.Warn,
      [vim.diagnostic.severity.HINT] = icons.diagnostics.Hint,
      [vim.diagnostic.severity.INFO] = icons.diagnostics.Info,
    },
  },
  -- every jump (]d [d ]D [D) shows the diagnostic it lands on
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
    end,
  },
})

-- No LSP document colours: ccc.lua is the only colorizer
vim.lsp.document_color.enable(false)

-- All servers: announce file-rename support so <leader>cR (Snacks.rename) can update imports.
-- blink.cmp adds its completion capabilities on top (blink.cmp/plugin/blink-cmp.lua).
vim.lsp.config("*", {
  capabilities = {
    workspace = { fileOperations = { didRename = true, willRename = true } },
    -- blink.cmp 1.x can't merge CompletionList defaults (applyKind, sent since Neovim 0.13): pyright's items
    -- lost their documentation. Drop this once blink supports it.
    textDocument = { completion = { completionList = { applyKindSupport = false } } },
  },
})

-- nvim-lspconfig already turns lua_ls inlay hints on (without semicolons)
vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      workspace = { checkThirdParty = false },
      completion = { callSnippet = "Replace" },
      doc = { privateName = { "^_" } },
      hint = { paramName = "Disable", arrayIndex = "Disable" },
    },
  },
})

-- ts_ls only returns inlay hints when these preferences are set
local ts_hints = {
  includeInlayParameterNameHints = "literals",
  includeInlayFunctionParameterTypeHints = true,
  includeInlayPropertyDeclarationTypeHints = true,
  includeInlayFunctionLikeReturnTypeHints = true,
  includeInlayEnumMemberValueHints = true,
}
vim.lsp.config("ts_ls", {
  settings = { typescript = { inlayHints = ts_hints }, javascript = { inlayHints = ts_hints } },
})

-- nvim-lspconfig also lists yaml.docker-compose/.gitlab/.helm-values, which nothing sets (:checkhealth warns)
vim.lsp.config("yamlls", { filetypes = { "yaml" } })

-- Inlay hints wherever the server has them (<leader>uh toggles)
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client:supports_method("textDocument/inlayHint", ev.buf) and vim.bo[ev.buf].buftype == "" then
      vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
    end
  end,
})
