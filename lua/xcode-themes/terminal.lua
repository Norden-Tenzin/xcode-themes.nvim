local M = {}

local RESET = '\27]111\27\\'
local active ---@type string? Sequence that sets our color, while in use

local function send(sequence)
  if #vim.api.nvim_list_uis() == 0 then
    return -- Starting up or headless. UIEnter sends it later.
  end
  if vim.api.nvim_ui_send then
    vim.api.nvim_ui_send(sequence)
  else
    io.stdout:write(sequence)
    io.stdout:flush()
  end
end

local function reset()
  if active then
    send(RESET)
  end
end

---Give the terminal's own background the theme's color, until Neovim exits, is suspended,
---or loads another colorscheme.
---@param color string? nil to stop
function M.set_background(color)
  local group = vim.api.nvim_create_augroup('xcode-themes-terminal', { clear = true })
  if not color then
    reset()
    active = nil
    return
  end
  active = ('\27]11;%s\27\\'):format(color)
  send(active)
  vim.api.nvim_create_autocmd({ 'UIEnter', 'VimResume' }, {
    group = group,
    callback = function()
      send(active)
    end,
  })
  vim.api.nvim_create_autocmd({ 'VimLeavePre', 'VimSuspend' }, { group = group, callback = reset })
  vim.api.nvim_create_autocmd('ColorScheme', {
    group = group,
    callback = function()
      if not vim.startswith(vim.g.colors_name or '', 'xcode-') then
        M.set_background(nil)
      end
    end,
  })
end

return M
