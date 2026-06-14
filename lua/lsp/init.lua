-- Shared keymaps for every buffer a language server attaches to.
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('lsp_attach_keymaps', { clear = true }),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client then return end

    local opts = { buffer = args.buf, remap = false }

    vim.keymap.set('n', 'gd', function() vim.lsp.buf.definition() end, opts)
    vim.keymap.set('n', 'gi', function() vim.lsp.buf.implementation() end, opts)
    vim.keymap.set('n', 'gr', function() vim.lsp.buf.references() end, opts)
    vim.keymap.set('n', 'K', function() vim.lsp.buf.hover() end, opts)
    vim.keymap.set('n', '<leader>vd', function() vim.diagnostic.open_float() end, opts)
    vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
    vim.keymap.set('n', '<leader>gr', vim.lsp.buf.references, opts)
    vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, opts)
    vim.keymap.set({ 'n', 'v' }, '<leader>f', vim.lsp.buf.format, opts)
    vim.keymap.set('n', '[d', function() vim.diagnostic.jump({ count = 1 }) end, opts)
    vim.keymap.set('n', ']d', function() vim.diagnostic.jump({ count = -1 }) end, opts)
    vim.keymap.set('n', '<leader>vca', function() vim.lsp.buf.code_action() end, opts)
    vim.keymap.set('n', '<leader>vrn', function() vim.lsp.buf.rename() end, opts)
    vim.keymap.set('i', '<C-h>', function() vim.lsp.buf.signature_help() end, opts)
  end,
})

vim.api.nvim_create_user_command('LspInfo', 'checkhealth vim.lsp', {
  nargs = '*',
  desc = 'Check LSP health status',
})

vim.diagnostic.config({
  virtual_text = true,
})

-- Per-server settings (vim.lsp.config). Filetypes/cmd/root markers come from
-- nvim-lspconfig's bundled defaults; these only layer settings/overrides on top.
require('lsp.lua')
require('lsp.eslint')
require('lsp.gopls')
require('lsp.omnisharp')

-- Autostart on matching filetypes. vim.lsp.enable does NOT launch anything now; it
-- registers a FileType trigger, so each server starts only when a relevant buffer is
-- opened. (jdtls starts from ftplugin/java.lua; rust from rustaceanvim.)
vim.lsp.enable({ 'lua_ls', 'ts_ls', 'eslint', 'gopls', 'omnisharp', 'bashls' })
