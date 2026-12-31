-- luacheck: globals vim

vim.opt.termguicolors = true

require('colorizer').setup({
  filetypes = { '*' },
  options = {
    parsers = {
      -- preset, enables `names`, `hex`, `rgb`, `hsl`, `oklch` and `css_var`
      css = true,
      -- `default` covers #RGB, #RGBA and #RRGGBB, 8 digit hex is opt-in
      hex = { default = true, rrggbbaa = true },
    },
    display = { mode = 'background' },
  },
})
