-- Lazy-loaded via `keys`: at startup lazy only registers lightweight key stubs and
-- reads the functions below (no telescope require, no plugin load). The first time
-- you press one, lazy loads telescope, then runs the function. The keymap *behaviour*
-- only materialises once the plugin is in memory.
local function find_files() require('telescope.builtin').find_files({ hidden = true }) end
local function git_files() require('telescope.builtin').git_files() end

local function grep(prompt, use_regex)
  require('telescope.builtin').grep_string({ search = vim.fn.input(prompt), use_regex = use_regex })
end

local function grep_selection()
  require('telescope.builtin').grep_string({
    search = require('cfg.util').get_selected_text(),
    use_regex = true,
  })
end

return {
  {
    'nvim-telescope/telescope.nvim',
    tag = '0.1.5',
    dependencies = { 'nvim-lua/plenary.nvim' },
    cmd = 'Telescope',
    keys = {
      { '<leader>pf', find_files, desc = 'Telescope: find files' },
      { '<C-p>', git_files, desc = 'Telescope: git files' },
      { '<leader>ps', function() grep('Grep > ', false) end, desc = 'Telescope: grep string' },
      { '<leader>pr', function() grep('Regex > ', true) end, desc = 'Telescope: grep regex' },
      { '<leader>ps', grep_selection, mode = 'v', desc = 'Telescope: grep selection' },
    },
  },
}
