-- Copy to `plugin_paths.lua` and adjust for this machine.
-- Keys are plugin names (the repo basename), values are absolute paths.
-- A plugin missing here, or pointing at a path that does not exist, falls back
-- to its upstream repo. See `cfg.util.local_plugin`.
return {
  ['agitate.nvim'] = '/usr/dev/agitate.nvim',
  ['fog-of-war.nvim'] = '/usr/dev/fog-of-war.nvim',
  ['hyper.nvim'] = '/usr/dev/hyper.nvim',
  ['iris.nvim'] = '/usr/dev/iris.nvim',
  ['bureauless.nvim'] = '/usr/dev/neo-claude',
}
