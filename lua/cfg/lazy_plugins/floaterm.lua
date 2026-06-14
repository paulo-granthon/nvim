return {
  -- keymaps live in plugin/floaterm.lua as :Floaterm... strings; cmd trigger loads it
  {
    'voldikss/vim-floaterm',
    cmd = {
      'FloatermNew',
      'FloatermToggle',
      'FloatermNext',
      'FloatermPrev',
      'FloatermKill',
      'FloatermSend',
      'FloatermShow',
      'FloatermHide',
    },
  },
}
