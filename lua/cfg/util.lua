local M = {}

function M.get_selection_text_by_line()
  local _, ls, cs = unpack(vim.fn.getpos('v'))
  local _, le, ce = unpack(vim.fn.getpos('.'))

  if ls > le or (ls == le and cs > ce) then
    ls, cs, le, ce = le, ce, ls, cs
  end

  return vim.api.nvim_buf_get_text(0, ls - 1, cs - 1, le - 1, ce, {})
end

function M.get_selected_text()
  local selected_text_table = M.get_selection_text_by_line()
  return table.concat(selected_text_table, '\n')
end

--- Spec for a plugin that is developed locally on some machines.
--- Resolves to the path in `env.plugin_paths` when it exists on disk, so local
--- edits are picked up, and to the upstream repo otherwise.
---@param repo string `owner/name` of the upstream repository
---@return table lazy.nvim plugin spec
function M.local_plugin(repo)
  local name = repo:match('[^/]+$')
  local env_ok, env = pcall(require, 'env.plugin_paths')
  local dir = env_ok and env[name]
  return (dir and vim.uv.fs_stat(dir)) and { dir = dir, name = name } or { repo }
end

return M
