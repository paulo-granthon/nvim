return {
  -- lazy-loaded on its custom `;`-prefixed keymaps; lazy stubs them, loads the plugin
  -- on first press, then Comment.nvim's own mappings (created in config) take over.
  {
    'numToStr/Comment.nvim',
    keys = {
      { ';cc', mode = 'n', desc = 'Comment: toggle line' },
      { ';bc', mode = 'n', desc = 'Comment: toggle block' },
      { ';c', mode = { 'n', 'x' }, desc = 'Comment: line (op-pending)' },
      { ';b', mode = { 'n', 'x' }, desc = 'Comment: block (op-pending)' },
      { ';cO', mode = 'n', desc = 'Comment: above' },
      { ';co', mode = 'n', desc = 'Comment: below' },
      { ';ca', mode = 'n', desc = 'Comment: end of line' },
    },
    config = function()
      require('Comment').setup({
        toggler = { line = ';cc', block = ';bc' },
        opleader = { line = ';c', block = ';b' },
        extra = { above = ';cO', below = ';co', eol = ';ca' },
      })
    end,
  },
}
