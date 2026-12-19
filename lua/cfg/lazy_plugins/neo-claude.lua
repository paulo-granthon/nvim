return {
  vim.tbl_extend('force', require('cfg.util').local_plugin('paulo-granthon/neo-claude'), {
    cmd = 'NeoClaude',
    opts = {
      on_close = function(_, empty) if empty then vim.cmd.edit('.') end end,
    },
  }),
}
