local on_attach = require('plugins/language/onattach').on_attach

vim.lsp.config('clangd', {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--header-insertion=iwyu",
    "--completion-style=detailed",
    "--function-arg-placeholders",
    "--fallback-style=llvm"
  },
  filetypes = { "c", "cpp", "cc" },
  -- Neovim 0.12: root_dir receives (bufnr, on_dir) and must call on_dir().
  root_dir = function(bufnr, on_dir)
    local root = vim.fs.root(bufnr, { "compile_commands.json", "compile_flags.txt", ".git" })
    if root then
      on_dir(root)
    end
  end,
  on_attach = on_attach,
})
vim.lsp.enable('clangd')
