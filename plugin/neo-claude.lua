-- Copies the Claude subscription token (from `claude setup-token`) into the
-- neo-claude repo's CI secret, so the compat workflow can start Claude.
-- The token lives in the gitignored `lua/env/neo-claude.lua`:
--   return { oauth_token = [[...]] }
-- It goes to `gh` through stdin and is never printed.
vim.api.nvim_create_user_command('NeoClaudeSyncSecret', function()
  local ok, env = pcall(require, 'env.neo-claude')
  if not (ok and type(env) == 'table' and env.oauth_token) then
    return vim.notify('NeoClaudeSyncSecret: lua/env/neo-claude.lua with `oauth_token` not found', vim.log.levels.ERROR)
  end
  local r = vim.system(
    { 'gh', 'secret', 'set', 'CLAUDE_CODE_OAUTH_TOKEN', '-R', 'paulo-granthon/neo-claude' },
    { stdin = vim.trim(env.oauth_token), text = true }
  ):wait()
  vim.notify(
    r.code == 0 and 'NeoClaudeSyncSecret: CI secret updated' or ('NeoClaudeSyncSecret: gh failed: ' .. r.stderr),
    r.code == 0 and vim.log.levels.INFO or vim.log.levels.ERROR
  )
end, { desc = 'Copy the Claude token from env/neo-claude.lua to the neo-claude CI secret' })
