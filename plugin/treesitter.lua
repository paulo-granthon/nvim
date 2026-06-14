local ts_ok, ts_or_err = pcall(require, 'nvim-treesitter')
if not ts_ok then return print(ts_or_err .. '\n\n' .. debug.traceback()) end
local ts = ts_or_err

-- Parsers we always want available.
local ensure = { 'c', 'lua', 'vim', 'vimdoc', 'query', 'javascript', 'typescript' }

-- On the `main` branch there is no `ensure_installed`/`auto_install`; we install
-- only the missing parsers ourselves. `install()` is async (no `:wait`), so this
-- never blocks startup - parsers land in the background on first run.
-- The `main` branch compiles parsers via the `tree-sitter` CLI, so skip (and warn
-- once) when it is missing rather than spamming compile errors every startup.
if vim.fn.executable('tree-sitter') == 1 then
  local installed = {}
  for _, lang in ipairs(ts.get_installed('parsers')) do installed[lang] = true end
  local missing = vim.tbl_filter(function(lang) return not installed[lang] end, ensure)
  if #missing > 0 then ts.install(missing) end
else
  vim.schedule(function()
    vim.notify(
      'treesitter: `tree-sitter` CLI not found; parser install skipped. '
        .. 'Bundled parsers (lua, c, vim, vimdoc, query, markdown) still highlight.',
      vim.log.levels.WARN
    )
  end)
end

-- Highlighting is provided by Neovim core on the `main` branch; opt in per buffer.
-- `pcall` keeps filetypes without an installed parser from erroring.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('treesitter_highlight', { clear = true }),
  callback = function() pcall(vim.treesitter.start) end,
})
