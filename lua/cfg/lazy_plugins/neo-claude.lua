return {
  vim.tbl_extend('force', require('cfg.util').local_plugin('paulo-granthon/neo-claude'), {
    cmd = 'NeoClaude',
    opts = {},
  }),
}
