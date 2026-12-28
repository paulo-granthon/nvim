return {
  vim.tbl_extend('force', require('cfg.util').local_plugin('c0dorna/bureauless.nvim'), {
    cmd = { 'BL', 'Bureauless' },
    opts = {
      on_close = function(_, empty) if empty then vim.cmd.edit('.') end end,
      on_split = function() vim.cmd.edit('.') end,
    },
  }),
}
