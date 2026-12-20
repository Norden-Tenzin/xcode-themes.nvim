# xcode-themes.nvim

Xcode's editor themes for Neovim, including the part that makes Xcode look like Xcode:
names are colored by whether they are declared here, come from your project, or come
from the SDK or standard library.

Using Ghostty? [xcode-themes.ghostty](https://github.com/Norden-Tenzin/xcode-themes.ghostty) gives your terminal the same colors.

- Colors are extracted from Xcode's own theme files and converted to sRGB.
- Themes the editor, diagnostics, diffs, spelling and `:terminal` too.
- Uses treesitter and LSP semantic tokens. Checked with Swift, Rust and TypeScript.
- Extra Swift rules for `// MARK:`, `@State`, declarations and argument labels.

![Default, Classic and High Contrast, dark](assets/dark.png)

![Default, Classic and High Contrast, light](assets/light.png)

Shown in Ghostty with rust-analyzer, nvim-tree and gitsigns, which are not included. The font is
[SF Mono with Nerd Font icons](https://github.com/shaunsingh/SFMono-Nerd-Font-Ligaturized).

## Colorschemes

| Dark | Light |
|---|---|
| `xcode-default-dark` | `xcode-default-light` |
| `xcode-classic-dark` | `xcode-classic-light` |
| `xcode-high-contrast-dark` | `xcode-high-contrast-light` |

Default and Classic differ in their comments, gray in Default and green in Classic, and in
their cursor.
High Contrast strengthens the text and most syntax colors, and darkens the dark background.

## Setup

Needs Neovim 0.11+, a truecolor terminal, a treesitter parser for your language, and a
language server for the project/SDK split. With lazy.nvim:

```lua
{
  'Norden-Tenzin/xcode-themes.nvim',
  lazy = false,
  priority = 1000,
  config = function()
    require('xcode-themes').setup {
      transparent = false, -- let the terminal background show through
      terminal_background = false, -- also color the border around Neovim, until you quit
      cursor = 'auto', -- or 'xcode', or a color like '#FF2D55'; see Cursor below
      bold_keywords = true,
      overrides = {}, -- e.g. { Comment = { fg = '#84B360', italic = true } }
    }
    vim.cmd.colorscheme 'xcode-classic-dark'
  end,
}
```

`setup` is optional; `:colorscheme xcode-classic-dark` works on its own. If you do call it,
call it before `:colorscheme`. See `:help xcode-themes` for all options.

### Cursor

| | Dark | Light |
|---|---|---|
| Default | Blue | Blue |
| Classic, High Contrast | White | Black |

These are Xcode's cursor colors. The black one is replaced with blue by default, because many
terminals draw the letter under the cursor in black, and it would disappear. To get the black
cursor, as in the screenshots:

1. Let your terminal match the letter to the background. The
   [xcode-themes.ghostty](https://github.com/Norden-Tenzin/xcode-themes.ghostty) themes already
   do. With another Ghostty theme, add `cursor-text = cell-background` to your config (1.2+).
2. Set `cursor = 'xcode'` in `setup`.

Or pick your own for every theme, such as `cursor = '#FF2D55'`.

The color is applied by adding `Cursor` to `'guicursor'`. If yours already names a cursor
highlight, it is left alone.

## Limits

- Line number, search, diff and diagnostic colors are not all in Xcode's theme files, so some are approximations.
- Project/SDK colors appear once the language server has loaded.
- Xcode shows doc comments in Helvetica. A terminal cannot.

## Updating the palettes

On a Mac with Xcode installed:

```sh
swift tools/generate-palettes.swift > lua/xcode-themes/palettes.lua
```

## Tests

```sh
nvim --clean -l tests/run.lua
```

## License

[MIT](LICENSE). Not affiliated with or endorsed by Apple. Xcode is a trademark of Apple Inc.
