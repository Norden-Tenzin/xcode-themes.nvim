# xcode-themes.nvim

Xcode's editor themes for Neovim, including the part that makes Xcode look like Xcode:
names are colored by whether they are declared here, come from your project, or come
from the SDK or standard library.

- Colors are extracted from Xcode's own theme files and converted to sRGB.
- Uses treesitter and LSP semantic tokens. Checked with Swift, Rust and TypeScript.
- Extra Swift rules for `// MARK:`, `@State`, declarations and argument labels.

## Colorschemes

| Dark | Light |
|---|---|
| `xcode-default-dark` | `xcode-default-light` |
| `xcode-classic-dark` | `xcode-classic-light` |
| `xcode-high-contrast-dark` | `xcode-high-contrast-light` |

## Setup

Needs Neovim with truecolor, a treesitter parser for your language, and a language server
for the project/SDK split. With lazy.nvim:

```lua
{
  dir = '~/code/xcode-themes.nvim',
  lazy = false,
  priority = 1000,
  config = function()
    require('xcode-themes').setup {
      transparent = false, -- let the terminal background show through
      bold_keywords = true,
      overrides = {}, -- e.g. { Comment = { fg = '#84B360', italic = true } }
    }
    vim.cmd.colorscheme 'xcode-classic-dark'
  end,
}
```

## Limits

- Line number, search, diff and diagnostic colors are not all in Xcode's theme files, so some are approximations.
- Project/SDK colors appear once the language server has loaded.
- Xcode shows doc comments in Helvetica. A terminal cannot.

## Updating the palettes

On a Mac with Xcode installed:

```sh
swift tools/generate-palettes.swift > lua/xcode-themes/palettes.lua
```

## License

[MIT](LICENSE). Not affiliated with or endorsed by Apple. Xcode is a trademark of Apple Inc.
