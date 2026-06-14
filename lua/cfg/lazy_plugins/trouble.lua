return {
  -- for Errors and Warnings (lazy-loaded on :Trouble / its keymap)
  {
    'folke/trouble.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    cmd = 'Trouble',
    keys = {
      { '<leader>xq', '<cmd>Trouble diagnostics<cr>', desc = 'Trouble: diagnostics', silent = true, noremap = true },
    },
    opts = {
      height = 16,
      padding = false,
      action_keys = {
        toggle_fold = { 'zA', 'za', '=' },
      },
    },
  },
}
