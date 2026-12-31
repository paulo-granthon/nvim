------------------------------,------------
--     _______     _ __  _   /|_          -
--    /__  __/__  (_) /_| | / (_)___ ___  -
--      / // __ \/ / __/| |/ / / __ `__ \ -
--     / // / / / / /_ _| ` / / / / / / / -
--  __/ //_/_/_/_/\__/(_)  /_/_/ /_/ / /  -
-- /______/             | /          \|   -
------------------------|/-----------------
-------------------------------------------

local autocmd_ok, autocmd_or_err = pcall(require, 'cfg.autocmd')
if not autocmd_ok then return print(autocmd_or_err .. '\n\n' .. debug.traceback()) end

local set_ok, set_or_err = pcall(require, 'cfg.set')
if not set_ok then return print(set_or_err .. '\n\n' .. debug.traceback()) end

local remaps_ok, remaps_or_err = pcall(require, 'cfg.remaps')
if not remaps_ok then return print(remaps_or_err .. '\n\n' .. debug.traceback()) end

local lazy_ok, lazy_or_err = pcall(require, 'cfg.lazy')
if not lazy_ok then return print(lazy_or_err .. '\n\n' .. debug.traceback()) end

local filetypes_ok, filetypes_or_err = pcall(require, 'cfg.filetypes')
if not filetypes_ok then return print(filetypes_or_err .. '\n\n' .. debug.traceback()) end

local local_ok, local_or_err = pcall(require, 'cfg.local')
if not local_ok then return print(local_or_err .. '\n\n' .. debug.traceback()) end

local yank_ok, yank_or_err = pcall(require, 'cfg.yank')
if not yank_ok then return print(yank_or_err .. '\n\n' .. debug.traceback()) end

local panel_stack_ok, panel_stack_or_err = pcall(require, 'cfg.panel_stack')
if not panel_stack_ok then return print(panel_stack_or_err .. '\n\n' .. debug.traceback()) end

-- Throwaway iris.nvim playground. Safe to delete along with `cfg/iris_lab.lua`.
-- A failure here only prints: a playground must not stop the rest of the config.
local iris_lab_ok, iris_lab_or_err = pcall(require, 'cfg.iris_lab')
if not iris_lab_ok then print(iris_lab_or_err .. '\n\n' .. debug.traceback()) end
