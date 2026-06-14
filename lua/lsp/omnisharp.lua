local env_ok, env = pcall(require, 'env.omnisharp')
local omnisharp_bin = (env_ok and env.omnisharp_bin) or '/usr/lib/omnisharp-roslyn/OmniSharp'

vim.lsp.config('omnisharp', {
  cmd = { omnisharp_bin, '--languageserver', '--hostPID', tostring(vim.fn.getpid()) },
})
