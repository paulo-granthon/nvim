vim.lsp.config('gopls', {
  settings = {
    gopls = {
      usePlaceholders = true,
      buildFlags = { '-tags=integration' },
      gofumpt = true,
    },
  },
})

-- Organize imports + format on save, natively (replaces the old go.nvim goimport hook).
vim.api.nvim_create_autocmd('BufWritePre', {
  group = vim.api.nvim_create_augroup('go_organize_imports', { clear = true }),
  pattern = '*.go',
  callback = function()
    local bufnr = vim.api.nvim_get_current_buf()
    local clients = vim.lsp.get_clients({ bufnr = bufnr, name = 'gopls' })
    if #clients == 0 then return end

    local enc = clients[1].offset_encoding or 'utf-16'
    local params = vim.lsp.util.make_range_params(0, enc)
    params.context = { only = { 'source.organizeImports' }, diagnostics = {} }

    local result = vim.lsp.buf_request_sync(bufnr, 'textDocument/codeAction', params, 1000)
    for _, res in pairs(result or {}) do
      for _, action in pairs(res.result or {}) do
        if action.edit then vim.lsp.util.apply_workspace_edit(action.edit, enc) end
      end
    end
    vim.lsp.buf.format({ async = false, bufnr = bufnr })
  end,
})
