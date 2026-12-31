local util = require('cfg.util')

return {
  util.local_plugin('c0dorna/hyper.nvim'),

  -- iris drives every visual effect. It ships no bindings at all, so the dim
  -- below is ours to declare: without it nothing is painted. `plugin/colors.lua`
  -- refreshes iris after the theme paints, since effects resolve against the
  -- highlights that are live at the time.
  --
  -- `opts` is a function because the effect constructors live in the plugin
  -- itself, which is not on the runtimepath while this file is being read.
  vim.tbl_extend('force', util.local_plugin('c0dorna/iris.nvim'), {
    opts = function()
      local n = require('iris.node')

      return {
        fps = 30,

        -- Animation stops when Neovim goes to the background. Set this false
        -- and give `unfocused_fps` a small number to keep it running cheaply
        -- instead of stopping.
        pause_on_focus_lost = true,
        unfocused_fps = nil,

        -- iris ships an `airline` set covering `airline_*`, so there is nothing
        -- to declare here any more: `target = 'group:airline'` reaches whatever
        -- airline happens to publish. Named sets of our own go here.
        --   groups = { signs = { 'GitSigns*' } },
        --
        -- Caveat before switching one on: airline repaints its groups on mode
        -- change, so an effect can transform a colour airline has already
        -- replaced. `lua/iris/integrations/airline.lua` is the designed path
        -- and is not wired up.

        bindings = {
          -- The effect that motivated the plugin: proportional dimming that
          -- survives a transparent background, because it scales rather than
          -- subtracting. hyper's `transparent = true` stays load-bearing.
          -- Two links in one chain: saturation first, then brightness over
          -- what it produced. iris ships pieces now rather than effects, so
          -- this is the wiring rather than a list.
          -- A Bureauless session is two windows on one buffer: the one without the
          -- focus is not dimmed while the other has it.
          {
            when = function(s)
              return not s.focused and not (s.filetype == 'bureauless' and vim.bo.filetype == 'bureauless')
            end,
            target = 'window',
            graph = n.brightness({ factor = 0.5, color = n.saturation({ factor = 0.5 }) }),
          },
          -- A short flash on the Bureauless window that gains the focus.
          {
            when = require('iris').when.all_of('focused', 'filetype:bureauless'),
            once = 0.15,
            target = 'window',
            graph = n.brightness({ factor = n.since({ from = 1.45, to = 1.0 }) }),
          },
          -- The focused Bureauless window's frame breathes slowly.
          {
            when = 'always',
            target = 'group:bureauless_focus',
            graph = n.brightness({
              factor = n.math({ a = 0.8, b = n.math({ a = n.wave({ frequency = 0, speed = 0.35 }), b = 0.45, op = 'mul' }) }),
            }),
          },
        },
        groups = { bureauless_focus = { 'BureaulessFocus', 'BureaulessFocusLog' } },
      }
    end,
  }),
}
