local M = {}

---@class xcode-themes.Opts
---@field transparent? boolean Let the terminal background show through
---@field terminal_background? boolean Recolor the terminal's own background, seen around the edges
---@field black_cursor? boolean Black cursor in the light Classic and High Contrast themes, like Xcode. See `:help xcode-themes-cursor`
---@field bold_keywords? boolean Bold keywords, like Xcode
---@field overrides? table<string, vim.api.keyset.highlight> Highlight groups to replace or add

---@type xcode-themes.Opts
M.opts = {
  transparent = false,
  terminal_background = false,
  black_cursor = false,
  bold_keywords = true,
  overrides = {},
}

---@param opts? xcode-themes.Opts
function M.setup(opts)
  opts = opts or {}
  vim.validate('transparent', opts.transparent, 'boolean', true)
  vim.validate('terminal_background', opts.terminal_background, 'boolean', true)
  vim.validate('black_cursor', opts.black_cursor, 'boolean', true)
  vim.validate('bold_keywords', opts.bold_keywords, 'boolean', true)
  vim.validate('overrides', opts.overrides, 'table', true)
  M.opts = vim.tbl_extend('force', M.opts, opts)
end

---Called by the files in colors/. Use `:colorscheme xcode-<variant>` instead.
---@param variant string
function M.load(variant)
  local background = vim.endswith(variant, 'light') and 'light' or 'dark'

  -- Unset first: changing 'background' reloads whichever colorscheme is named here.
  vim.g.colors_name = nil
  vim.cmd 'highlight clear'
  vim.o.termguicolors = true
  vim.o.background = background
  vim.g.colors_name = 'xcode-' .. variant

  local palette = require('xcode-themes.palettes')[variant]
  local groups = require('xcode-themes.groups').get(palette, variant, M.opts)
  for name, spec in pairs(vim.tbl_extend('force', groups, M.opts.overrides)) do
    vim.api.nvim_set_hl(0, name, spec)
  end
  for i, color in ipairs(require('xcode-themes.groups').terminal(palette, variant)) do
    vim.g['terminal_color_' .. i - 1] = color
  end

  -- By default 'guicursor' names no highlight group, so the terminal picks the cursor color,
  -- often white on white in the light themes. Leave it alone if the user already set one.
  if vim.o.guicursor ~= '' and not vim.o.guicursor:find '[-:]l?Cursor' then
    vim.opt.guicursor:append 'n-v-c-sm-i-ci-ve-r-cr-o:Cursor'
  end

  require('xcode-themes.terminal').set_background(M.opts.terminal_background and palette.bg or nil)
  require('xcode-themes.swift').setup()
end

return M
