local M = {}

-- Not in Xcode's theme files (it draws these itself), so approximations.
local ui = {
  dark = {
    strong = '#FFFFFF',
    folder = '#5EC8FF',
    selected = '#0059D1', -- selected menu row in macOS
    gutter = '#747478',
    find = '#FFFB00',
    info = '#7B7BFF',
    green = '#84B360',
    diff_add = '#2F4036',
    diff_change = '#333F55',
    diff_delete = '#4A3034',
  },
  light = {
    strong = '#000000',
    folder = '#0A84FF',
    selected = '#0064E1',
    gutter = '#8A8A8E',
    find = '#FFFB00',
    info = '#5252D6',
    green = '#2D8504',
    diff_add = '#DDF3DF',
    diff_change = '#E0EAFB',
    diff_delete = '#FBE1DF',
  },
}

---The color halfway between two others.
---@param a string
---@param b string
---@return string
local function blend(a, b)
  local result = '#'
  for i = 2, 6, 2 do
    result = result .. ('%02X'):format((tonumber(a:sub(i, i + 1), 16) + tonumber(b:sub(i, i + 1), 16)) / 2)
  end
  return result
end

---The palette plus the colors Xcode has no setting for. Where possible those are borrowed from
---the theme's own syntax colors, so that High Contrast gets stronger ones too.
---@param palette table<string, string>
---@param variant string
---@return table<string, string>
local function extend(palette, variant)
  local dark = vim.endswith(variant, 'dark')
  local c = vim.tbl_extend('error', palette, ui[dark and 'dark' or 'light'])
  c.float = dark and blend(c.bg, c.popup) or c.popup
  c.secondary = blend(c.gutter, c.fg)
  c.error = c.string
  c.warning = dark and c.number or c.attribute -- numbers are blue in the light themes
  c.ok = vim.startswith(variant, 'default') and c.green or c.comment -- gray in Default
  return c
end

---@param palette table<string, string>
---@param variant string
---@param opts xcode-themes.Opts
---@return table<string, vim.api.keyset.highlight>
function M.get(palette, variant, opts)
  local c = extend(palette, variant)
  local bg = not opts.transparent and c.bg or nil
  local bold = opts.bold_keywords
  -- Xcode's cursor is a thin bar. Under a block the terminal picks the letter's color, often
  -- black, so by default replace a black cursor with the blue of the Default themes.
  local cursor = opts.cursor
  if cursor == 'auto' then
    cursor = c.cursor == '#000000' and '#007AFF' or c.cursor
  elseif cursor == 'xcode' then
    cursor = c.cursor
  end

  local groups = {
    -- Editor
    Normal = { fg = c.fg, bg = bg },
    -- Popups stay solid when the editor is transparent, or the code behind shows through.
    NormalFloat = { fg = c.fg, bg = c.float },
    FloatBorder = { fg = c.gutter, bg = c.float },
    FloatTitle = { fg = c.strong, bg = c.float, bold = true },
    Cursor = { fg = c.bg, bg = cursor },
    CursorLine = { bg = c.line },
    CursorColumn = { bg = c.line },
    ColorColumn = { bg = c.line },
    LineNr = { fg = c.gutter },
    CursorLineNr = { fg = c.strong, bg = c.line },
    SignColumn = {},
    FoldColumn = { fg = c.gutter },
    Folded = { fg = c.fg, bg = c.popup },
    Visual = { bg = c.selection },
    Search = { fg = c.strong, bg = c.border },
    IncSearch = { fg = '#000000', bg = c.find },
    CurSearch = { link = 'IncSearch' },
    MatchParen = { bg = c.border, underline = true },
    NonText = { fg = c.invisible },
    Whitespace = { fg = c.invisible },
    SpecialKey = { fg = c.invisible },
    EndOfBuffer = { fg = c.bg },
    Conceal = { fg = c.gutter },
    WinSeparator = { fg = c.border },
    StatusLine = { fg = c.fg, bg = c.popup },
    StatusLineNC = { fg = c.gutter, bg = c.line },
    WinBar = { fg = c.fg, bg = bg, bold = true },
    WinBarNC = { fg = c.gutter, bg = bg },
    TabLine = { fg = c.gutter, bg = c.line },
    TabLineFill = { bg = c.line },
    TabLineSel = { fg = c.strong, bg = c.popup },
    Pmenu = { fg = c.fg, bg = c.float },
    PmenuSel = { fg = '#FFFFFF', bg = c.selected },
    PmenuSbar = { bg = c.float },
    PmenuThumb = { bg = c.gutter },
    Directory = { fg = c.fg },
    Title = { fg = c.strong, bold = true },
    ErrorMsg = { fg = c.error },
    WarningMsg = { fg = c.warning },
    ModeMsg = { fg = c.fg, bold = true },
    MoreMsg = { fg = c.mark },
    Question = { fg = c.mark },
    QuickFixLine = { bg = c.popup },
    SpellBad = { undercurl = true, sp = c.error },
    SpellCap = { undercurl = true, sp = c.warning },
    SpellRare = { undercurl = true, sp = c.info },
    SpellLocal = { undercurl = true, sp = c.gutter },

    -- Syntax
    Comment = { fg = c.comment },
    String = { fg = c.string },
    Character = { fg = c.character },
    Number = { fg = c.number },
    Boolean = { fg = c.keyword, bold = bold },
    Constant = { fg = c.member },
    Identifier = { fg = c.fg },
    Function = { fg = c.member },
    Statement = { fg = c.keyword, bold = bold },
    Operator = { fg = c.fg },
    PreProc = { fg = c.preproc },
    Include = { fg = c.keyword, bold = bold },
    Type = { fg = c.type },
    StorageClass = { link = 'Statement' },
    Structure = { link = 'Statement' },
    Typedef = { link = 'Statement' },
    Special = { fg = c.fg },
    Delimiter = { fg = c.fg },
    SpecialComment = { fg = c.mark, bold = true },
    Todo = { fg = c.mark, bold = true },
    Underlined = { fg = c.url, underline = true },
    Error = { fg = c.error },

    -- Treesitter
    ['@variable'] = { fg = c.fg },
    ['@variable.builtin'] = { fg = c.keyword, bold = bold },
    ['@variable.parameter'] = { fg = c.fg },
    ['@variable.member'] = { fg = c.member },
    ['@property'] = { fg = c.member },
    ['@constant'] = { fg = c.member },
    ['@constant.builtin'] = { fg = c.keyword, bold = bold },
    ['@constant.macro'] = { fg = c.preproc },
    ['@module'] = { fg = c.fg },
    ['@label'] = { fg = c.fg },
    ['@constructor'] = { fg = c.fg },
    ['@function'] = { fg = c.decl_other },
    ['@function.call'] = { fg = c.member },
    ['@function.builtin'] = { fg = c.sys_member },
    ['@function.macro'] = { fg = c.preproc },
    ['@function.method'] = { fg = c.decl_other },
    ['@function.method.call'] = { fg = c.member },
    ['@type.builtin'] = { fg = c.sys_type },
    ['@type.definition'] = { fg = c.decl_type },
    ['@attribute'] = { fg = c.attribute },
    ['@keyword.directive'] = { fg = c.preproc },
    ['@keyword.operator'] = { link = 'Statement' },
    ['@keyword.conditional.ternary'] = { fg = c.fg },
    ['@character.special'] = { fg = c.fg },
    ['@punctuation.special'] = { fg = c.fg },
    ['@string.escape'] = { fg = c.string },
    ['@string.regexp'] = { fg = c.string },
    ['@string.special.url'] = { fg = c.url },
    ['@comment.documentation'] = { fg = c.doc },
    ['@comment.mark'] = { fg = c.mark, bold = true },
    ['@tag'] = { fg = c.keyword },
    ['@tag.builtin'] = { fg = c.keyword },
    ['@tag.delimiter'] = { fg = c.fg },
    ['@tag.attribute'] = { fg = c.attribute },
    ['@markup.heading'] = { fg = c.strong, bold = true },
    ['@markup.link'] = { fg = c.url },
    ['@markup.raw'] = { fg = c.number },

    -- Swift: see after/queries/swift/highlights.scm
    ['@declaration.type'] = { fg = c.decl_type },
    ['@declaration.other'] = { fg = c.decl_other },
    -- Until the LSP resolves them, types are most likely from the SDK.
    ['@type.swift'] = { fg = c.sys_type },
    ['@constructor.swift'] = { link = 'Statement' },
    ['@attribute.swift'] = {},
    ['@lsp.type.modifier.swift'] = {},

    -- LSP. Cleared groups defer to treesitter, which is more precise for them.
    ['@lsp.type.comment'] = {},
    ['@lsp.type.keyword'] = {},
    ['@lsp.type.string'] = {},
    ['@lsp.type.operator'] = {},
    ['@lsp.type.namespace'] = { fg = c.fg },
    ['@lsp.type.variable'] = { fg = c.fg },
    ['@lsp.type.parameter'] = { fg = c.fg },
    ['@lsp.type.macro'] = { fg = c.preproc },
    ['@lsp.type.builtinType'] = { fg = c.sys_type },
    ['@lsp.typemod.variable.static'] = { fg = c.member },
    ['@lsp.typemod.variable.defaultLibrary'] = { fg = c.sys_member },
    LspReferenceText = { bg = c.popup },
    LspReferenceRead = { bg = c.popup },
    LspReferenceWrite = { bg = c.popup },
    LspSignatureActiveParameter = { fg = c.strong, bold = true },
    LspInlayHint = { fg = c.gutter },

    -- Diagnostics
    DiagnosticError = { fg = c.error },
    DiagnosticWarn = { fg = c.warning },
    DiagnosticInfo = { fg = c.info },
    DiagnosticHint = { fg = c.gutter },
    DiagnosticOk = { fg = c.ok },
    DiagnosticUnderlineError = { undercurl = true, sp = c.error },
    DiagnosticUnderlineWarn = { undercurl = true, sp = c.warning },
    DiagnosticUnderlineInfo = { undercurl = true, sp = c.info },
    DiagnosticUnderlineHint = { undercurl = true, sp = c.gutter },

    -- Diffs
    DiffAdd = { bg = c.diff_add },
    DiffChange = { bg = c.diff_change },
    DiffDelete = { bg = c.diff_delete },
    DiffText = { bg = c.selection },
    Added = { fg = c.ok },
    Changed = { fg = c.url },
    Removed = { fg = c.error },

    -- Plugins
    IblIndent = { fg = c.popup },
    IblScope = { fg = c.gutter },
    NvimTreeFolderIcon = { fg = c.folder },
    NvimTreeIndentMarker = { fg = c.gutter },
    NeoTreeDirectoryIcon = { fg = c.folder },
    TelescopeNormal = { link = 'NormalFloat' },
    TelescopeBorder = { link = 'FloatBorder' },
    TelescopeTitle = { link = 'FloatTitle' },
    TelescopeSelection = { link = 'PmenuSel' },
    TelescopeMatching = { bold = true, underline = true },
    TelescopePromptPrefix = { fg = c.secondary },
    TelescopePromptCounter = { fg = c.secondary },
    TelescopeResultsComment = { fg = c.secondary },
    WhichKey = { fg = c.url, bold = true },
    WhichKeyDesc = { fg = c.fg },
    WhichKeyGroup = { fg = c.keyword },
    WhichKeySeparator = { fg = c.secondary },
    BlinkCmpMenuBorder = { link = 'FloatBorder' },
    BlinkCmpDocBorder = { link = 'FloatBorder' },
    BlinkCmpSignatureHelpBorder = { link = 'FloatBorder' },
    MinimapCurrentLine = { fg = c.mark },
  }

  -- The distinction Xcode is built around: declared here / from the project / from the SDK.
  for _, t in ipairs { 'class', 'struct', 'enum', 'interface', 'type', 'typeAlias', 'typeParameter', 'union' } do
    groups['@lsp.type.' .. t] = { fg = c.type }
    groups['@lsp.typemod.' .. t .. '.defaultLibrary'] = { fg = c.sys_type }
    groups['@lsp.typemod.' .. t .. '.declaration'] = { fg = c.decl_type }
  end
  for _, t in ipairs { 'function', 'method', 'member', 'property', 'enumMember' } do
    groups['@lsp.type.' .. t] = { fg = c.member }
    groups['@lsp.typemod.' .. t .. '.defaultLibrary'] = { fg = c.sys_member }
    groups['@lsp.typemod.' .. t .. '.declaration'] = { fg = c.decl_other }
  end

  return groups
end

---Colors 0-15 for `:terminal`.
---@param palette table<string, string>
---@param variant string
---@return string[]
function M.terminal(palette, variant)
  local dark = vim.endswith(variant, 'dark')
  local c = extend(palette, variant)
  local black, white = dark and c.popup or c.fg, dark and c.fg or c.gutter
  local bright_white = dark and c.strong or c.border
  return {
    black,
    c.error,
    c.ok,
    c.warning,
    c.url,
    c.keyword,
    c.decl_other,
    white,
    c.gutter,
    c.error,
    c.ok,
    c.warning,
    c.url,
    c.keyword,
    c.decl_type,
    bright_white,
  }
end

return M
