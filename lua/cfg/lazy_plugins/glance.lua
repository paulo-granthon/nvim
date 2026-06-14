return {
  -- peeking (keymaps live in plugin/glance.lua as <Cmd>Glance ...; the cmd trigger
  -- below makes those load glance on first use)
  {
    'dnlhc/glance.nvim',
    cmd = 'Glance',
    config = function() require('glance').setup() end,
  },
}
