-- NOTE: Telescope's own keymaps now live in lua/cfg/lazy_plugins/telescope.lua
-- (lazy-loaded). The maps below are plain search/replace helpers built on cfg.util;
-- they do NOT touch telescope, so they stay eager here. (Candidate to relocate to
-- lua/cfg/remaps/ later.)
local util_ok, util_or_err = pcall(require, 'cfg.util')
if not util_ok then return print('failed to import cfg.util from plugin.telescope') end
local util = util_or_err

local esc_seach = vim.api.nvim_replace_termcodes('<Esc>?', true, false, true)
local esc_find = vim.api.nvim_replace_termcodes('<Esc>:%s/', true, false, true)
local replace = vim.api.nvim_replace_termcodes('/', true, false, true)

vim.keymap.set('v', '?', function()
  local selected_text = util.get_selected_text()
  vim.api.nvim_feedkeys(esc_seach, 'n', false)
  vim.api.nvim_feedkeys(selected_text, 'n', false)
end)

vim.keymap.set('v', '<C-s>', function()
  local selected_text = util.get_selected_text()
  vim.api.nvim_feedkeys(esc_find, 'n', false)
  vim.api.nvim_feedkeys(selected_text, 'n', false)
  vim.api.nvim_feedkeys(replace, 'n', false)
end)
