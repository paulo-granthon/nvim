-- Throwaway playground for exercising iris.nvim.
-- Delete this file and its `require` in `cfg.init` to remove it entirely.
--
-- Two halves:
--   1. `:IrisAudit` and `:IrisCheck`, which measure iris's state rather than
--      asking you to judge it by eye. Reset used to leave highlight groups
--      behind, and the only way to see that was to count them.
--   2. `<leader>z` maps covering every target, so each one is a keystroke away.
--
-- Applied effects stack on purpose; combining them is how a look gets found.
-- `<leader>zr` unwinds the whole stack and should return the editor to exactly
-- where it started. That is the invariant `:IrisCheck` verifies.

local iris_ok, iris = pcall(require, 'iris')
if not iris_ok then return print(iris .. '\n\n' .. debug.traceback()) end

local pieces_ok, n = pcall(require, 'iris.node')
local recipes_ok, r = pcall(require, 'iris.recipes')
local fx_ok = pieces_ok and recipes_ok
if not fx_ok then return print(tostring(n) .. '\n' .. tostring(r) .. '\n\n' .. debug.traceback()) end

local adapters = require('iris.adapters')
local state = require('iris.state')
local scheduler = require('iris.scheduler')

-- Everything iris owns that could outlive a reset. Each of these leaked at
-- some point, so each is counted rather than trusted.
local function audit()
  local generated = 0
  for name, def in pairs(vim.api.nvim_get_hl(0, {})) do
    if vim.startswith(name, state.GENERATED_PREFIX) and next(def) ~= nil then generated = generated + 1 end
  end

  local marks = 0
  for _, kind in ipairs({ 'background', 'cells', 'void' }) do
    local adapter = adapters.get(kind)
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_valid(buf) then marks = marks + #vim.api.nvim_buf_get_extmarks(buf, adapter.namespace(), 0, -1, {}) end
    end
  end

  local painted = 0
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_get_hl_ns({ winid = win }) > 0 then painted = painted + 1 end
  end

  return {
    applied = #iris.applied(),
    generated = generated,
    marks = marks,
    painted_windows = painted,
    cursor_hijacked = vim.o.guicursor:find('IrisCursor', 1, true) ~= nil,
    timer = scheduler.running(),
    -- A named set is written into the global namespace and restored from a
    -- pristine copy, so a set left transformed is a leak the same way a
    -- generated group is.
    airline = vim.inspect(vim.api.nvim_get_hl(0, { name = 'airline_a', link = false })),
  }
end

local function format(a) return ('applied=%d generated_groups=%d extmarks=%d painted_windows=%d cursor=%s timer=%s'):format(a.applied, a.generated, a.marks, a.painted_windows, tostring(a.cursor_hijacked), tostring(a.timer)) end

vim.api.nvim_create_user_command('IrisAudit', function() vim.api.nvim_echo({ { 'iris: ' .. format(audit()), 'Normal' } }, false, {}) end, { desc = 'iris: print what iris currently owns' })

-- Applies one of everything, resets, and checks the editor came back. This is
-- the regression that mattered most: leftovers here meant colours drifted
-- further out of true on every colorscheme change until Neovim was restarted.
vim.api.nvim_create_user_command('IrisCheck', function()
  iris.reset()
  local before = audit()

  iris.apply('window', { n.brightness({ factor = 0.5 }) })
  iris.apply('background', { r.oceanic({ speed = 0.3 }) })
  iris.apply('cells', { r.galaxy({ density = 0.2 }) })
  iris.apply('void', { r.galaxy({ density = 0.3 }) })
  iris.apply('cursor', { r.rainbow({ speed = 2, min_saturation = 0.8 }) })
  iris.apply('chrome', { n.brightness({ factor = 0.6 }) })
  iris.apply('group:airline', { n.brightness({ factor = 0.6 }) })
  local loaded = audit()

  iris.reset()
  local after = audit()

  -- Compared against the baseline rather than against zero. A configured
  -- binding paints legitimately, so "clean" means iris gave back exactly what
  -- it took, not that the editor ended up bare.
  local clean = after.applied == before.applied
    and after.generated == before.generated
    and after.marks == before.marks
    and after.painted_windows == before.painted_windows
    and after.cursor_hijacked == before.cursor_hijacked
    and after.timer == before.timer
    and after.airline == before.airline

  vim.api.nvim_echo({
    { 'iris check\n', 'Title' },
    { '  before ' .. format(before) .. '\n', 'Comment' },
    { '  loaded ' .. format(loaded) .. '\n', 'Comment' },
    { '  after  ' .. format(after) .. '\n', 'Comment' },
    { clean and '  PASS: reset returned to the baseline\n' or '  FAIL: after does not match before\n', clean and 'DiagnosticOk' or 'ErrorMsg' },
  }, true, {})
end, { desc = 'iris: apply one of everything, reset, and verify nothing leaked' })

-- `<leader>z` is the only leader prefix this config leaves free.
local function map(suffix, desc, rhs) vim.keymap.set('n', '<leader>z' .. suffix, rhs, { desc = 'iris: ' .. desc }) end

local function apply(target, effects)
  return function() iris.apply(target, effects()) end
end

-- window: a highlight namespace. A recolor effect lands there; a field or
-- point effect has no cells to go to in a namespace, so it is sent to the pane
-- that window shows.
map('w', 'window dim hard', apply('window', function() return { n.brightness({ factor = 0.3 }), n.saturation({ factor = 0.4 }) } end))
map('W', 'window rainbow', apply('window', function() return { r.rainbow({ speed = 0.25, strength = 0.4 }) } end))

-- The flat transforms. `hue` rotates by a fixed amount; `toward` moves a
-- fraction of the way to a target and is the one to reach for when you want
-- "a bit more green" rather than "green".
map('u', 'window hue +60', apply('window', function() return { n.hue({ shift = 60 }) } end))
map('U', 'window half-way to green', apply('window', function() return { n.toward({ hue = 120, amount = 0.5 }) } end))
-- On a spatial target a recolor effect transforms whatever is under the cell,
-- and under a transparent pane that is black. Black has no hue and no
-- lightness to scale, so `hue` and `brightness` correctly paint nothing there
-- and only a named colour or a lightness gives black somewhere to go. `0` is
-- the one that looks broken and is not; the rest are the ones to use.
map('0', 'background half-way to green (nothing, on a transparent pane)', apply('background', function() return { n.toward({ hue = 120, amount = 0.5 }) } end))
map('2', 'background toward a green', apply('background', function() return { n.toward({ color = '#2a6b3f', amount = 0.5 }) } end))
map('3', 'void toward a green', apply('void', function() return { n.toward({ color = '#2a6b3f', amount = 0.5 }) } end))
map('4', 'cells toward a green', apply('cells', function() return { n.toward({ color = '#2a6b3f', amount = 0.5 }) } end))

-- background: one continuous surface, behind the text and past it. This is the
-- one to use for a wave; cells and void each cover only half a pane.
map('b', 'background oceanic', apply('background', function() return { r.oceanic({ speed = 0.25 }) } end))
map('B', 'background solar', apply('background', function() return { r.solar({ speed = 0.15 }) } end))

-- Speed is cycles per second, and the range is meant to be usable at both
-- extremes. These two are the ends of it.
map('1', 'background oceanic very slow', apply('background', function() return { r.oceanic({ speed = 0.02 }) } end))
map('5', 'background oceanic very fast', apply('background', function() return { r.oceanic({ speed = 3 }) } end))
map('9', 'background oceanic very fast', apply('background', function() return { r.oceanic({ speed = 3 }) } end))

-- cells: over the text. void: past end of line. A point effect in the void
-- lights individual cells and leaves the rest transparent.
map('s', 'cells galaxy', apply('cells', function() return { r.galaxy({ density = 0.08, speed = 0.3 }) } end))
map('S', 'window galaxy', apply('window', function() return { r.galaxy({ density = 0.08, speed = 0.3 }) } end))
map('Z', 'background galaxy', apply('background', function() return { r.galaxy({ density = 0.08, speed = 0.3 }) } end))
map('v', 'void oceanic', apply('void', function() return { r.oceanic({ speed = 0.25 }) } end))
map('V', 'void galaxy', apply('void', function() return { r.galaxy({ density = 0.15, speed = 0.4 }) } end))

-- cursor: min_saturation is what makes this visible. A white cursor is a grey,
-- and a grey has no hue to rotate.
map('c', 'cursor rainbow', apply('cursor', function() return { r.rainbow({ speed = 2, min_saturation = 0.8 }) } end))

-- chrome is Neovim's own statusline, tabline and winbar. Anything airline
-- paints is the `airline` set, which iris ships.
map('h', 'chrome dim', apply('chrome', function() return { n.brightness({ factor = 0.6 }) } end))
map('H', 'airline dim', apply('group:airline', function() return { n.brightness({ factor = 0.6 }) } end))
map('g', 'airline half-way to green', apply('group:airline', function() return { n.toward({ hue = 120 }) } end))

-- Scope. Without one a recolor effect transforms every channel of every group,
-- which is why an unscoped rainbow also cycles Visual, MatchParen and Search.
map('f', 'window rainbow, foregrounds only', function() iris.apply({ target = 'window', channels = { 'fg' }, effects = { r.rainbow({ speed = 0.25 }) } }) end)
map('F', 'window hue, treesitter captures only', function() iris.apply({ target = 'window', groups = { '@*' }, effects = { n.hue({ shift = 60 }) } }) end)
map(
  'x',
  'window rainbow, sparing the selection',
  function()
    iris.apply({
      target = 'window',
      except = { 'Cursor', 'CursorLine', 'Visual', 'MatchParen', 'Search', 'IncSearch' },
      effects = { r.rainbow({ speed = 0.25 }) },
    })
  end
)

-- The transparency gate. Both should look the same on an opaque theme and
-- differ on a transparent one: the second never touches a cell the terminal
-- shows through.
map('p', 'void stars, transparent included', apply('void', function() return { r.galaxy({ density = 0.1, speed = 0.4 }) } end))
map('P', 'void stars, transparent excluded', apply('void', function() return { r.galaxy({ density = 0.1, speed = 0.4, transparent = false }) } end))

-- Should be refused: the cursor is one cell the editor draws itself, so a
-- point effect has nowhere to go. Expect one clear error and no paint.
map('E', 'expect refusal: point on cursor', apply('cursor', function() return { r.galaxy() } end))

map('r', 'reset applied', function()
  iris.reset()
  vim.api.nvim_echo({ { 'iris: ' .. format(audit()), 'Comment' } }, false, {})
end)
map('a', 'audit state', '<cmd>IrisAudit<CR>')
map('k', 'check reset is clean', '<cmd>IrisCheck<CR>')
map('i', 'inspect current window', '<cmd>Iris inspect<CR>')
map('t', 'tune brightness', '<cmd>Iris tune brightness<CR>')
