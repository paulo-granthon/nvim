return {
  -- Rust utilities (rustaceanvim self-defers via its own ftplugin/rust; it wires
  -- rust-analyzer + DAP and must NOT be configured with require('setup')).
  {
    'mrcjkb/rustaceanvim',
    version = '^9',
    lazy = false,
  },
  {
    'saecki/crates.nvim',
    tag = 'v0.3.0',
    dependencies = { 'nvim-lua/plenary.nvim' },
    config = function() require('crates').setup() end,
  },
}
