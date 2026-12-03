-- lua/plugins/language/web.lua
  local ok_null, null_ls = pcall(require, "null-ls")

  local on_attach = require("plugins/language/onattach").on_attach

  -- Global defaults for all LSP servers
  vim.lsp.config('*', {
    capabilities = require("cmp_nvim_lsp").default_capabilities(),
    on_attach = on_attach,
  })

  -- ts_ls specific config
  vim.lsp.config('ts_ls', {
    filetypes = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
    -- Neovim 0.12: root_dir receives (bufnr, on_dir) and must call on_dir().
    root_dir = function(bufnr, on_dir)
      local root = vim.fs.root(bufnr, { "package.json", "tsconfig.json", "jsconfig.json", ".git" })
      if root then
        on_dir(root)
      end
    end,
  })

  if ok_null then
    null_ls.setup({
      sources = {
        null_ls.builtins.formatting.prettier,
      },
    })
  end
