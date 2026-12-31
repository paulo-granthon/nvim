local default_theme = 'hyper'

local theme_module_name_map = {
  ['modus'] = 'modus-themes',
}

-- Themes that clear the chrome backgrounds themselves, mapped to the options
-- their `load` needs. `nvim_set_hl` replaces a group instead of patching it, so
-- the manual `no_bg` fallback below wipes the foreground along with the
-- background. Themes listed here keep their foregrounds, which is what makes
-- dimming unfocused windows possible.
local theme_transparency_opts = {
  ['hyper'] = { transparent = true },
}

local function colorMyPencils(color)
  if not color then
    if not default_theme or default_theme:len() < 1 then
      vim.api.nvim_err_writeln('No default theme set')
      return
    end
    color = default_theme
  end

  local module_name = theme_module_name_map[color] or color
  local transparency_opts = theme_transparency_opts[color]

  local theme_ok, theme_or_err = pcall(require, module_name)
  if theme_ok then
    theme_or_err.load(transparency_opts)
    vim.cmd.colorscheme(color)
  else
    vim.api.nvim_err_writeln(theme_or_err)
  end

  -- fallback for themes that cannot clear their own backgrounds
  if not (theme_ok and transparency_opts) then
    local no_bg = { bg = 'none' }

    vim.api.nvim_set_hl(0, 'Normal', no_bg)
    vim.api.nvim_set_hl(0, 'NormalFloat', no_bg)
    vim.api.nvim_set_hl(0, 'EndOfBuffer', no_bg)

    vim.api.nvim_set_hl(0, 'TabLineFill', no_bg)
    vim.api.nvim_set_hl(0, 'TabLine', no_bg)
    vim.api.nvim_set_hl(0, 'TabLineSel', no_bg)

    vim.api.nvim_set_hl(0, 'SpecialKey', no_bg)
    vim.api.nvim_set_hl(0, 'NonText', no_bg)

    -- remove gitsigns backgrounds
    vim.api.nvim_set_hl(0, 'SignColumn', no_bg)
  end

  local line_nr_colors = {
    bg = nil,
    fg = 'gray',
  }

  -- LineNr keeps a deliberate white background that a blanket transparency flag
  -- would clear, so it is set here for every theme, after the theme paints.
  vim.api.nvim_set_hl(0, 'LineNrAbove', line_nr_colors)
  vim.api.nvim_set_hl(0, 'LineNr', { fg = 'black', bg = 'white', bold = true, italic = true })
  vim.api.nvim_set_hl(0, 'LineNrBelow', line_nr_colors)

  -- iris resolves its effects from the global namespace, so it has to recompute
  -- after the highlights set above. `iris.refresh` is startup safe by
  -- construction, so it needs no `vim_did_enter` guard.
  -- This call must stay last: iris caches the global highlights and only
  -- re-reads them on the first refresh after a colorscheme change, so anything
  -- set after this line would be invisible to it until the next one.
  local iris_ok, iris = pcall(require, 'iris')
  if iris_ok then iris.refresh() end
end

-- `colorMyPencils` is file local, so expose a command for it. Re-sourcing this
-- file also reloads the colors in a running instance.
vim.api.nvim_create_user_command('Colors', function(opts) colorMyPencils(opts.args ~= '' and opts.args or nil) end, { nargs = '?', complete = 'color', desc = 'reload the colorscheme and refresh window dimming' })

colorMyPencils()
