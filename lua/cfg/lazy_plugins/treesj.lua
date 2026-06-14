return {
  -- To expand or collapse blocks of code (lazy-loaded on :TSJ* / its keymaps)
  {
    'Wansmer/treesj',
    dependencies = { 'nvim-treesitter' },
    cmd = { 'TSJToggle', 'TSJSplit', 'TSJJoin' },
    keys = {
      { '<leader>tso', '<cmd>TSJToggle<cr>', desc = 'TreeSJ: toggle' },
      { '<leader>tsj', '<cmd>TSJSplit<cr>', desc = 'TreeSJ: split' },
      { '<leader>tsk', '<cmd>TSJJoin<cr>', desc = 'TreeSJ: join' },
      { '<leader>tsO', function() require('treesj').toggle({ split = { recursive = true } }) end, desc = 'TreeSJ: toggle recursive' },
      { '<leader>tsJ', function() require('treesj').split({ split = { recursive = true } }) end, desc = 'TreeSJ: split recursive' },
    },
    opts = {
      use_default_keymaps = false,
      check_syntax_error = false,
      max_join_length = 512,
      cursor_behavior = 'hold',
      notify = true,
      dot_repeat = false,
      on_error = nil,
    },
  },
}
