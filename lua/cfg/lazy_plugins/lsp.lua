return {
  -- Lua
  'folke/lazydev.nvim',

  -- LSP
  {
    'neovim/nvim-lspconfig',
    dependencies = {
      -- LSP Support
      { 'neovim/nvim-lspconfig' }, -- Required
      { 'mason-org/mason.nvim' }, -- Optional, setup lives in `plugin/mason.lua`
      { 'WhoIsSethDaniel/mason-tool-installer.nvim' },
      { 'mason-org/mason-lspconfig.nvim' }, -- Optional

      -- Autocompletion
      { 'hrsh7th/nvim-cmp' }, -- Required
      { 'hrsh7th/cmp-buffer' },
      { 'hrsh7th/cmp-path' },
      { 'hrsh7th/cmp-nvim-lsp' }, -- Required
      { 'hrsh7th/cmp-nvim-lua' },
      { 'L3MON4D3/LuaSnip' }, -- Required
    },
    config = function()
      require('lsp')
    end
  },
}
