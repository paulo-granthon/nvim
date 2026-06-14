local client_capabilities = vim.lsp.protocol.make_client_capabilities()

vim.lsp.config('eslint', {
  capabilities = client_capabilities,
  flags = { debounce_text_changes = 500 },
  on_attach = function(client, bufnr)
    client.server_capabilities.document_formatting = true
    if client.server_capabilities.document_formatting then
      vim.api.nvim_create_autocmd('BufWritePre', {
        group = vim.api.nvim_create_augroup('eslint_lsp', { clear = true }),
        buffer = bufnr,
        callback = function() vim.lsp.buf.format(nil) end,
      })
    end
  end,
})
