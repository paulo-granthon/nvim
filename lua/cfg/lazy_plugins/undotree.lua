return {
  -- undo tree history (undodir/undofile + the <leader>u map live in plugin/undotree.lua;
  -- the map calls UndotreeToggle(), which the cmd trigger below loads on first use)
  {
    'mbbill/undotree',
    cmd = { 'UndotreeToggle', 'UndotreeShow', 'UndotreeHide', 'UndotreeFocus' },
  },
}
