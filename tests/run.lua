-- nvim --clean -l tests/run.lua
vim.opt.rtp:prepend(vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h:h'))

local failed = 0
local function test(name, fn)
  local ok, err = pcall(fn)
  failed = failed + (ok and 0 or 1)
  print((ok and 'ok   ' or 'FAIL ') .. name .. (ok and '' or '\n     ' .. err))
end
local function eq(want, got)
  assert(vim.deep_equal(want, got), ('want %s, got %s'):format(vim.inspect(want), vim.inspect(got)))
end
local function hl(name)
  return vim.api.nvim_get_hl(0, { name = name })
end
local function hex(color)
  return tonumber(color:sub(2), 16)
end

local themes = require 'xcode-themes'
local palettes = require 'xcode-themes.palettes'
local defaults = vim.deepcopy(themes.opts)
local default_guicursor = vim.o.guicursor

for variant, palette in pairs(palettes) do
  test('loads xcode-' .. variant, function()
    vim.cmd.colorscheme('xcode-' .. variant)
    eq('xcode-' .. variant, vim.g.colors_name)
    eq(variant:match '%a+$', vim.o.background)
    eq(hex(palette.bg), hl('Normal').bg)
    eq(hex(palette.comment), hl('Comment').fg)
    for i = 0, 15 do
      assert((vim.g['terminal_color_' .. i] or ''):match '^#%x%x%x%x%x%x$', 'terminal_color_' .. i)
    end
  end)
end

test('high contrast has its own terminal colors', function()
  local groups = require 'xcode-themes.groups'
  for _, background in ipairs { 'dark', 'light' } do
    local classic = groups.terminal(palettes['classic-' .. background], 'classic-' .. background)
    local high = groups.terminal(palettes['high-contrast-' .. background], 'high-contrast-' .. background)
    for i = 2, 7 do
      assert(classic[i] ~= high[i], background .. ' color ' .. i - 1)
    end
  end
end)

test('high contrast has its own diagnostic and diff colors', function()
  for _, background in ipairs { 'dark', 'light' } do
    local seen = {}
    for _, style in ipairs { 'classic', 'high-contrast' } do
      vim.cmd.colorscheme('xcode-' .. style .. '-' .. background)
      for _, name in ipairs { 'DiagnosticError', 'DiagnosticWarn', 'DiagnosticOk', 'Added', 'Removed' } do
        local fg = hl(name).fg
        assert(fg and fg ~= seen[name], background .. ' ' .. name)
        seen[name] = fg
      end
    end
  end
end)

test('every palette has the same keys', function()
  local keys = vim.tbl_keys(palettes['default-dark'])
  table.sort(keys)
  for _, palette in pairs(palettes) do
    local other = vim.tbl_keys(palette)
    table.sort(other)
    eq(keys, other)
  end
end)

test('colors the cursor, once', function()
  vim.o.guicursor = default_guicursor
  vim.cmd.colorscheme 'xcode-classic-light'
  vim.cmd.colorscheme 'xcode-classic-dark'
  local _, count = vim.o.guicursor:gsub(':Cursor', '')
  eq(1, count)
end)

test('black text is readable on the cursor', function()
  local function luminance(color)
    local sum = 0
    for i, weight in ipairs { 0.2126, 0.7152, 0.0722 } do
      local v = bit.band(bit.rshift(color, 24 - 8 * i), 255) / 255
      sum = sum + weight * (v <= 0.04045 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4)
    end
    return sum
  end
  for variant in pairs(palettes) do
    vim.cmd.colorscheme('xcode-' .. variant)
    local contrast = (luminance(hl('Cursor').bg) + 0.05) / 0.05
    assert(contrast >= 4.5, variant .. ': ' .. contrast)
  end
end)

test('keeps a custom or empty guicursor', function()
  for _, value in ipairs { '', 'a:block-Cursor', 'n:block-lCursor' } do
    vim.o.guicursor = value
    vim.cmd.colorscheme 'xcode-classic-light'
    eq(value, vim.o.guicursor)
  end
end)

test('options', function()
  themes.setup { transparent = true, bold_keywords = false, overrides = { Comment = { italic = true } } }
  vim.cmd.colorscheme 'xcode-classic-dark'
  eq(nil, hl('Normal').bg)
  assert(hl('NormalFloat').bg and hl('Pmenu').bg, 'popups stay solid')
  eq(nil, hl('Statement').bold)
  eq(nil, hl('Comment').fg)
  eq(true, hl('Comment').italic)
  themes.setup(defaults)
  vim.cmd.colorscheme 'xcode-classic-dark'
  eq(true, hl('Statement').bold)
end)

test('cursor option', function()
  local function cursor(value, variant)
    themes.setup { cursor = value }
    vim.cmd.colorscheme('xcode-' .. variant)
    return hl('Cursor').bg
  end
  eq(0x007AFF, cursor('auto', 'classic-light'))
  eq(0xFFFFFF, cursor('auto', 'classic-dark'))
  eq(0x000000, cursor('xcode', 'classic-light'))
  eq(0x007AFF, cursor('xcode', 'default-light'))
  eq(0x007AFF, cursor('xcode', 'default-dark'))
  eq(0xFF2D55, cursor('#FF2D55', 'classic-light'))
  eq(false, (pcall(themes.setup, { cursor = 'nonsense' })))
  eq(false, (pcall(themes.setup, { cursor = true })))
  themes.setup(defaults)
end)

test('terminal_background is undone by other colorschemes', function()
  local function autocmds()
    return #vim.api.nvim_get_autocmds { group = 'xcode-themes-terminal' }
  end
  vim.cmd.colorscheme 'xcode-classic-light'
  eq(0, autocmds())
  themes.setup { terminal_background = true }
  vim.cmd.colorscheme 'xcode-classic-light'
  assert(autocmds() > 0)
  vim.cmd.colorscheme 'habamax'
  eq(0, autocmds())
  themes.setup(defaults)
end)

test('rejects options of the wrong type', function()
  eq(false, (pcall(themes.setup, { transparent = 'yes' })))
end)

os.exit(failed == 0 and 0 or 1)
