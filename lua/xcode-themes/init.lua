local M = {}

---@class xcode-themes.Opts
---@field transparent? boolean Let the terminal background show through
---@field bold_keywords? boolean Bold keywords, like Xcode
---@field overrides? table<string, vim.api.keyset.highlight> Highlight groups to replace or add

---@type xcode-themes.Opts
M.opts = {
  transparent = false,
  bold_keywords = true,
  overrides = {},
}

---@param opts? xcode-themes.Opts
function M.setup(opts)
  M.opts = vim.tbl_extend('force', M.opts, opts or {})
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
  local groups = require('xcode-themes.groups').get(palette, background, M.opts)
  for name, spec in pairs(vim.tbl_extend('force', groups, M.opts.overrides)) do
    vim.api.nvim_set_hl(0, name, spec)
  end

  require('xcode-themes.swift').setup()
end

return M
