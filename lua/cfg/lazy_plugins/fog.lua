local util = require('cfg.util')

return {
  -- Marks code nobody here has looked at yet. Paints through iris effects, so
  -- iris has to be on the runtimepath first.
  vim.tbl_extend('force', util.local_plugin('c0dorna/fog.nvim'), {
    dependencies = { util.local_plugin('c0dorna/iris.nvim') },
    opts = {},
    -- `;` is the secondary leader. Not lazy on keys: fog has to be watching
    -- from the first buffer on to know which saves were made here.
    lazy = false,
    keys = {
      { ';f', '<cmd>Fog<cr>', desc = 'Fog: minimap' },
      { ';n', '<cmd>Fog next<cr>', desc = 'Fog: next place to explore' },
      { ';p', '<cmd>Fog prev<cr>', desc = 'Fog: previous place to explore' },
      { ';a', '<cmd>Fog ack<cr>', desc = 'Fog: acknowledge the block under the cursor' },
      { ';a', ':Fog ack<cr>', mode = 'x', silent = true, desc = 'Fog: acknowledge the selection' },
      { ';A', '<cmd>Fog ack file<cr>', desc = 'Fog: acknowledge what was seen in this file' },
    },
  }),
}
