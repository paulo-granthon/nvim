return {
  -- nvim-dap stays eager: it is general-purpose (rustaceanvim wires DAP through it too).
  'mfussenegger/nvim-dap',
  -- jdtls is only ever used from ftplugin/java.lua, so load it on java buffers.
  { 'mfussenegger/nvim-jdtls', ft = 'java' },
}
