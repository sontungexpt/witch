# Witch

The main theme for [stinvim](https://github.com/sontungexpt/stinvim).

Easy to use, easy to config, easy to extend.

## Features

- 🎨 **Five built-in palettes** — umber, dark, light, parchment, nocturne for any lighting condition
- 🧩 **Modular by design** — load only the highlight groups you actually use
- ⚡ **Lazy & fast** — modules load on demand, keeping startup snappy
- 🪟 **Focus-friendly** — dim inactive windows so your buffer stands out
- 🌈 **Your own colors** — define custom palettes and switch between them instantly
- 📊 **Lualine ready** — statusline themes for every palette, re-applied on each switch
- 🔧 **Fully extendable** — add custom highlight builders for any plugin
- 🔄 **Live palette switching** — change colors on the fly with `:Witch <palette>`

## Preview

| Palette     | Preview                                               |
| ----------- | ----------------------------------------------------- |
| `dark`      | ![witch dark](./docs/readme/witch-dark.png)           |
| `light`     | ![witch light](./docs/readme/witch-light.png)         |
| `umber`     | ![witch umber](./docs/readme/witch-umber.png)         |
| `parchment` | ![witch parchment](./docs/readme/witch-parchment.png) |
| `nocturne`  | ![witch nocturne](./docs/readme/witch-nocturne.png)   |

https://github.com/sontungexpt/witch/assets/92097639/ebf730fc-3218-427f-b8a5-ae0fa5895532

> The colors in the preview may appear different from those in your Vim due to potential errors during color conversion.

## Requirements

- **Neovim >= 0.10**

## Installation

### lazy.nvim

```lua
{
    "sontungexpt/witch",
    priority = 1000,   -- load before other plugins so colors apply first
    lazy = false,      -- required: a colorscheme must load during startup
    opts = {},         -- passed to require("witch").setup()
}
```

### vim.pack (Neovim 0.12+)

```lua
-- Note: unlike lazy.nvim, vim.pack does not call setup() for you.
vim.pack.add({
    { src = "https://github.com/sontungexpt/witch" },
})
require("witch").setup({})
```

No configuration is required — with `opts = {}` Witch applies the default `umber` palette. Switch palettes anytime with `:Witch light`, `:Witch dark`, `:Witch parchment`, `:Witch nocturne`, or `:Witch umber`. Press `<Tab>` after `:Witch` to fuzzy-match over the built-in palette names.

> **Note:** Because Witch is a colorscheme, it must be loaded at startup (`lazy = false`). You cannot lazy-load it with lazy.nvim's `event` or `ft` — colors need to exist before any buffer is rendered. Lazy-loading happens inside Witch at the **module** level (see [Lazy-loading rules](#lazy-loading-rules) below), where individual highlight modules wait for their own `ft`, `event`, or `link_contains` triggers.

## Setup

The smallest working config:

```lua
require("witch").setup({
    palette = "umber",   -- "umber" (default) | "dark" | "light" | "parchment" | "nocturne"
})
```

All options with their defaults:

```lua
require("witch").setup({
    -- Active palette name.
    -- Built-in: "umber" (default), "dark", "light", "parchment", "nocturne".
    palette = "umber",

    -- User-defined custom palettes. Keys must start with an uppercase
    -- letter (e.g., `MyPalette`) and are referenced as `myPalette`.
    palettes = {},

    -- Dim inactive windows.
    dim = {
        enabled = true,
        level = 0.35,       -- 0 = no dimming, 1 = fully dimmed
        fade_bg = true,      -- also fade background groups
        excluded = {
            -- Both formats work:
            -- filetypes = { "NvimTree" }
            -- or
            filetypes = { NvimTree = true },

            -- Same with filetypes
            buftypes  = { nofile = true, prompt = true, terminal = true },
        },
    },

    -- Per-module configuration. Enabled by default:
    -- core, diagnostic, treesitter, lsp, terminal, markup, blink-cmp, bracket, indentline.
    -- User module tables are deep-merged with the built-in defaults (which
    -- also carry a `build` string pointing at each builder file), so omitting
    -- `build` here keeps the built-in lazy-loaded builders.
    modules = {
        core       = { lazy = false, enabled = true },
        diagnostic = { event = "DiagnosticChanged", link_contains = "Diagnostic", enabled = true },
        treesitter = { event = "FileType", enabled = true },
        lsp        = { event = "LspAttach", enabled = true },
        ["blink-cmp"] = { event = { "InsertEnter", "CmdlineEnter" }, enabled = true },
        terminal   = { event = "TermOpen", enabled = true },
        bracket    = { event = "CursorHold", enabled = true },
        indentline = { event = "CursorHold", enabled = true },
        markup     = { ft = { "markdown", "latex", "tex", "html", "typst", "org", "rst", "xml" }, enabled = true },

        -- Disabled by default — add `enabled = true` to use them.
        nvimtree   = { ft = "NvimTree" },
        mason      = { ft = "mason" },
        cmp        = { event = { "InsertEnter", "CmdlineEnter" } },
        dap        = {},   -- no trigger: load with require("witch").load_module_once("dap")
        notify     = { event = "CursorHold" },
        noice      = { event = "CursorHold" },
        navic      = { event = "LspAttach" },
        ["url-open"] = { event = "CursorHold" },
    },
})
```

## Dim inactive windows

Enabled by default, dims out-of-focus windows so the buffer you are typing in stands out.

- **Activated lazily** — dimming is set up on the first `WinNew` event, not during `setup`.
- `level` — dim intensity from `0` (off) to `1` (fully dimmed). Default `0.35`.
- `fade_bg = true` — also fade background highlight groups. The focused window stays untouched.
- `excluded.filetypes` / `excluded.buftypes` — never dim matching buffers. Each accepts a list (`{ "NvimTree" }`) or a map (`{ NvimTree = true }`).
- `:WitchDimToggle` — toggle dimming at runtime. Only registered when `dim.enabled = true` (and only after the first `WinNew`).

```lua
require("witch").setup({
    dim = {
        enabled = true,
        level = 0.25,                        -- gentler dim
        fade_bg = false,                     -- keep background colors, dim text only
        excluded = {
            filetypes = { "NvimTree", "TelescopePrompt" },
            buftypes = { "terminal" },
        },
    },
})
```

Set `dim.enabled = false` to turn the feature off entirely.

## Modules

Each entry in `modules` is a `Module`. Your table is deep-merged into the built-in defaults, so you only set the fields you want to change:

```lua
-- Disable a built-in module
modules = {
    markup = { enabled = false },
}
```

```lua
--- @class Module
--- @field enabled? boolean                 Whether the module is enabled. Built-in modules ship their own defaults; a fresh custom module needs `enabled = true` to load.
--- @field build?   string|fun(palette, palette_name): table[]  Highlight builder — a function used directly, or a string require path to a file that returns the builder function (loaded lazily).
--- @field lazy?    boolean                 If `false`, load during setup.
--- @field ft?      string|string[]         Filetype(s) that trigger loading.
--- @field event?   string|string[]|table<string, string|string[]>  Event trigger(s).
--- @field link_contains? string|string[]  Load when another plugin sets a highlight whose `link` target contains one of these strings (plain substring match).
```

### Built-in modules

All modules below ship with Witch. Each is defined under `lua/witch/builder/core/<name>.lua` or `lua/witch/builder/extra/<name>.lua` as a file that **returns its builder function**, and the default config points each module's `build` at that file (as a string path) — so a builder file is `require`d only when the module loads, not at startup. You can enable, disable, override triggers, replace its `build`, or point its `build` at your own builder file from `setup`.

| Name          | Highlights                                                                                                                                 |
| ------------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| `core`        | Base editor groups — `Normal`, `Comment`, `Visual`, `Search`, `StatusLine`, popups, borders, etc. **Required** — every palette expects it. |
| `treesitter`  | Tree-sitter capture groups — `@function`, `@keyword`, `@variable`, `@type`, `@string`, …                                                   |
| `diagnostic`  | Diagnostic groups (`DiagnosticError`, `DiagnosticWarn`, …). Loaded on demand when another plugin links to `Diagnostic*`, and on `DiagnosticChanged`. |
| `lsp`         | LSP semantic tokens and LSP UI groups (references, code lens, signature, …).                                                               |
| `blink-cmp`   | [blink.cmp](https://github.com/Saghen/blink.cmp) completion menu.                                                                          |
| `cmp`         | [nvim-cmp](https://github.com/hrsh7th/nvim-cmp) completion menu (alternative to `blink-cmp`).                                              |
| `terminal`    | `:terminal` buffer groups — `TermCursor`, terminal color table.                                                                            |
| `bracket`     | [rainbow-delimiters.nvim](https://github.com/HiPhish/rainbow-delimiters.nvim) — `RainbowDelimiter*` nesting colors.                       |
| `indentline`  | Indent guide characters (`IblIndent`, `IblScope`, `SnacksIndent*`, …).                                                                     |
| `markup`      | Markup-specific groups — headings, code blocks, links, tables.                                                                             |
| `nvimtree`    | [nvim-tree.lua](https://github.com/nvim-tree/nvim-tree.lua) explorer.                                                                      |
| `mason`       | [mason.nvim](https://github.com/mason-org/mason.nvim) UI groups.                                                                           |
| `mason-scout` | [mason-scout](https://github.com/sontungexpt/mason-scout) UI groups.                                                                       |
| `dap`         | [nvim-dap](https://github.com/mfussenegger/nvim-dap) + [nvim-dap-ui](https://github.com/rcarriga/nvim-dap-ui).                             |
| `notify`      | [nvim-notify](https://github.com/rcarriga/nvim-notify) popups.                                                                             |
| `noice`       | [noice.nvim](https://github.com/folke/noice.nvim) cmdline and popup groups.                                                                |
| `navic`       | [nvim-navic](https://github.com/SmiteshP/nvim-navic) breadcrumb icons and text.                                                            |
| `url-open`    | [url-open](https://github.com/sontungexpt/url-open) — inline link detection and confirm window groups.                                    |

To list them at runtime:

```vim
:lua vim.print(vim.tbl_keys(require("witch.config").modules))
```

### Lualine

Lualine support ships out of the box — no module entry and no configuration required. Witch provides a theme file for every built-in palette under `lua/lualine/themes/`, and since `g.colors_name` is `witch-<palette>`, lualine's default `theme = "auto"` picks the right one and reloads it on every palette switch (Witch emits a `ColorScheme` event per switch):

```lua
require("lualine").setup()  -- `theme = "auto"` just works
```

For user-defined custom palettes (which have no theme file), pass a dynamic theme instead:

```lua
require("lualine").setup({
    options = {
        theme = function()
            return require("witch.lualine").get() -- always follows the active palette
        end,
    },
})
```

The builder lives in `lua/witch/lualine.lua`:

| Function                    | Returns                                                        |
| --------------------------- | -------------------------------------------------------------- |
| `get([name], [opts])`       | Theme for a palette by name (built-in or custom); active palette if omitted. |
| `build(palette, [opts])`    | Theme from a raw palette table.                                |

#### Theme options

| Option         | Default | Description                                                                                          |
| -------------- | ------- | ---------------------------------------------------------------------------------------------------- |
| `native`       | `true`  | Take bar/section colors from the applied core `StatusLine` / `StatusLineNC` groups so the statusline blends with the rest of the UI. Set `false` to derive them from the palette instead. |
| `transparent`  | `false` | Use `NONE` for the bar background so lualine sections sit directly on the terminal background.        |

```lua
require("lualine").setup({
    options = {
        theme = function()
            return require("witch.lualine").get(nil, { transparent = true })
        end,
    },
})
```

### `build`

Optional. `build` is either a **function** or a **string**:

- **Function** — called as `build(palette, palette_name)` and must create and return the highlight table inside its body (see below). Use this for inline builders.
- **String** — a require path to a file that returns the builder function. The file is `require`d only when the module loads, so splitting a bulky builder into its own file keeps startup fast. The referenced file must `return function(palette, palette_name) ... end` directly (not a table, not a `{ build = fn }` wrapper).

All built-in modules ship with a default `build` string (e.g. `core` → `"witch.builder.core"`), so their builder files are loaded on demand instead of at startup. If `build` is omitted entirely, no highlights are applied (the `WitchModuleLoaded` event still fires).

If `build` is a function, it **must** create and return the highlight table **inside the function body**:

```lua
build = function(palette, palette_name)
    return {
        { "MyGroup", fg = palette.fg, bg = palette.bg, bold = true },
        { "MyOtherGroup", link = "Normal" },
    }
end
```

Each entry is `{ group_name, <nvim_set_hl options> }`. `group_name` is stripped before `nvim_set_hl` is called.

#### ❌ Do not close over an outer table

```lua
local my_highlights = { { "MyGroup", fg = "#ffffff" } }  -- BAD

build = function(palette, palette_name)
    return my_highlights   -- ❌ closure over an outer table
end
```

#### Why

1. **The plugin mutates your table.** `load_module` does `hl[1] = nil` on each entry before calling `nvim_set_hl` (to strip `group_name`, which is not a valid `nvim_set_hl` field). After the first load, every entry in your outer table has `[1] = nil`. On the next `:Witch <palette>` (or the next `setup` call), `hl_name` is `nil` → `nvim_set_hl(0, nil, ...)` errors or silently corrupts your highlights. Reusing the same table across calls is **unsafe by construction** — Witch cannot guarantee it won't rewrite entries.
2. **Memory** — Witch consumes the returned table then drops it. An outer table stays allocated for the whole session even though `nvim_set_hl` already copied its values. Building inside `build` lets the GC reclaim it immediately.
3. **Never reused** — `nvim_set_hl` copies colors into Neovim's store; the Lua table is dead weight afterwards.
4. **Palette correctness** — `build` runs again on every `:Witch <palette>`. An outer table holds stale colors and will re-apply them on palette switch.
5. **No hidden state** — `setup` can be called multiple times; outer tables are captured once and never refresh.

##### String form: lazy-loaded builder file

If `build` is a string, treat it like the old `path`: point it at a builder file in any runtimepath directory (e.g. `lua/builders/my-highlights.lua` in your Neovim config):

```lua
-- lua/builders/my-highlights.lua
return function(palette, palette_name)
    return {
        { "MyGroup", fg = palette.fg, bg = palette.bg },
        { "MyOtherGroup", link = "Normal" },
    }
end
```

Then set `build` to that path (dots instead of slashes, no `.lua` extension):

```lua
require("witch").setup({
    modules = {
        ["my-highlights"] = {
            enabled = true,
            build = "builders.my-highlights",
            event = "InsertEnter",   -- or `lazy = false` to load immediately, or `event = { User = "VeryLazy" }` for lazy.nvim
        },
    },
})
```

Notes for the string form:

- **Lazy by construction** — until the module's trigger fires (or `load_module_once` is called), the file is never `require`d and its code is never executed.
- **Same rules as the function form** — whatever the file returns is called as `build(palette, palette_name)` on every load and every palette switch, so the returned function must create and return its highlight table inside its body (see [❌ Do not close over an outer table](#-do-not-close-over-an-outer-table)).
- Any require path that Neovim can resolve works — your config's `lua/` directory, a plugin, etc.

### Lazy-loading rules

Each module answers one question: **when should its highlights be applied?**

- `lazy = false` — apply during `setup` (used by `core`, which everything else depends on)
- otherwise — wait for a trigger given by `ft` (a filetype), `event` (a Neovim event), or `link_contains` (a highlight-link match)

If `lazy` is not `false` and you give **no** `ft`, `event`, or `link_contains` trigger, the module is enabled but **never loads** on its own — a trigger is required, or you can load it yourself at any time (see [Manual lazy-loading](#manual-lazy-loading-with-load_module_once)).

> These `ft`, `event`, and `link_contains` fields belong to **Witch's own module loader**, not lazy.nvim's plugin-level `event`/`ft`. They only control when Witch applies that module's highlight groups. Witch itself (the colorscheme) still loads at startup via lazy.nvim's `lazy = false` — you cannot lazy-load a colorscheme with lazy.nvim's `event` or `ft`.

Typical recipes:

```lua
modules = {
    -- Load right away
    core = { lazy = false, enabled = true },

    -- Load when a buffer with this filetype opens
    nvimtree = { ft = "NvimTree", enabled = true },

    -- Load when an event fires
    lsp     = { event = "LspAttach", enabled = true },
    bracket = { event = "CursorHold", enabled = true },   -- after you pause on a line

    -- Load on the first of several events
    ["blink-cmp"] = { event = { "InsertEnter", "CmdlineEnter" }, enabled = true },

    -- Load when another plugin links to a matching highlight group
    diagnostic = { event = "DiagnosticChanged", link_contains = "Diagnostic", enabled = true },
}
```

#### All accepted forms

`ft` accepts a single filetype or a list — the module loads when **any** of them opens:

```lua
ft = "NvimTree"
ft = { "markdown", "tex", "html" }
```

`event` accepts these shapes:

| You write                                        | What happens                                  |
| ------------------------------------------------ | --------------------------------------------- |
| `event = "LspAttach"`                            | Load when `LspAttach` fires (any buffer).     |
| `event = { "InsertEnter", "CmdlineEnter" }`      | Load when the **first** of them fires.        |
| `event = { InsertEnter = true }`                 | Same as the single-event form, written explicitly. |
| `event = { BufEnter = "*.lua" }`                 | Load when `BufEnter` fires for a `*.lua` buffer. |
| `event = { BufEnter = { "*.lua", "*.md" } }`     | Load on the first matching glob pattern.      |
| `event = { User = "LazyLoad" }`                 | Load when that `User` event fires (e.g. from lazy.nvim). |
| `event = { User = { "LazyLoad", "VeryLazy" } }` | Load on the first of these `User` events. |
| `event = { User = true }`                        | Load on **any** `User` event.                 |

`link_contains` accepts a string or a list of plain substrings — the module loads when another plugin calls `vim.api.nvim_set_hl()` with a `link` target containing any of them:

```lua
link_contains = "Diagnostic"
link_contains = { "Diagnostic", "Lsp" }
```

A few behaviors worth knowing:

- A module loads **at most once per session**; afterwards its highlights are simply re-applied on every palette switch.
- Filetypes of buffers that are already open when you call `setup` are detected too — those modules load immediately instead of waiting for the next `FileType`.
- `link_contains` watches `vim.api.nvim_set_hl()` calls (plain substring match). It won't catch `:highlight link` commands or pre-captured API references.
- This is all internal plumbing, but if you're curious: filetype, plain-event and `User` triggers share one batched autocmd each; glob-pattern triggers get a private autocmd that removes itself after the first match.

### Using lazy.nvim's `VeryLazy`

If you want a module to load when lazy.nvim finishes loading all plugins, use `event = { User = "VeryLazy" }`:

```lua
modules = {
    ["blink-cmp"] = { event = { User = "VeryLazy" }, enabled = true },
}
```

This fires once lazy.nvim has finished loading — handy for completion highlights that only matter once your completion plugin is ready.

### Manual lazy-loading with `load_module_once`

For plugins that don't map cleanly to a filetype or event, you can drive the loading yourself. Enable the module **without** a trigger (so Witch doesn't touch it), then call `require("witch").load_module_once(name)` whenever the moment is right:

```lua
require("witch").setup({
    modules = {
        -- Enabled, but no `ft`/`event` — stays dormant until you call it
        ["my-module"] = {
            enabled = true,
            build = function(palette, palette_name)
                return {
                    { "MyGroup", fg = palette.fg },
                }
            end,
        },
    },
})

-- Load it from anywhere: an autocmd, a keymap, or a plugin callback
vim.api.nvim_create_autocmd("User", {
    pattern = "MyPluginReady",
    callback = function()
        require("witch").load_module_once("my-module")
    end,
})
```

What to expect from the call:

- **Load-once semantics** — the highlights are applied the first time; every further call for the same module is a no-op.
- **Palette-switch aware** — once a module has been loaded this way, Witch remembers it and re-applies its highlights automatically on every `:Witch <palette>`, exactly like its own lazy triggers do.
- **Works for any module** — built-in names (`notify`, `navic`, …) or your custom ones. For example, load a built-in module right after its plugin loads:

```lua
require("witch").load_module_once("notify")
```

- Fires `User WitchModuleLoaded` (with the module name as data), so your own overrides can react to it — see [Events](#events).

> **Tip:** this is the same function Witch's internal triggers call, so a manually loaded module is indistinguishable from an auto-loaded one — no duplicate work, no double bookkeeping.

## Palettes

### Built-in

| Name        | Description           |
| ----------- | --------------------- |
| `umber`     | Warm dark palette (default).  |
| `dark`      | Dark palette. |
| `light`     | Light palette.        |
| `parchment` | Warm light palette.   |
| `nocturne`  | Cool dark palette.    |

### Custom

Add your own palette under `palettes`. Keys must start with an uppercase letter; at runtime the palette is referenced by the same name with the first letter lowercased (key `MyPalette` → `myPalette`):

```lua
require("witch").setup({
    palettes = {
        -- Key starts with an uppercase letter; referenced as `myPalette`.
        MyPalette = {
            bg       = "#161f31",
            fg       = "#c9d8ee",
            comment  = "#5c6a7d",
            keyword  = "#c678dd",
            -- ...
        },
    },
    palette = "myPalette",
})
```

> **Important:** a custom palette is used **as-is** — its fields are **not** merged with any built-in palette. Any field you leave out simply stays unset, so groups relying on it render without that color. The easiest way to build one is to start from a built-in palette and extend it:

```lua
local palette = require("witch.palette.umber")

require("witch").setup({
    palettes = {
        MyPalette = vim.tbl_extend("force", palette, {
            comment = "#5c6a7d",   -- override only what you want
            keyword = "#c678dd",
        }),
    },
    palette = "myPalette",
})
```

> **Tip:** custom palettes have no auto-detected lualine theme file — see [Lualine](#lualine) for the dynamic `theme` function that follows the active palette.

> **Notes for custom palettes:**
>
> - `:Witch myPalette` switches to your palette, but custom palettes have no `:colorscheme witch-<name>` entry. You can also switch with `require("witch").apply_palette("myPalette")`.
> - Keys in `palettes` must start with an uppercase letter (`MyPalette`); everywhere else the palette is referenced with the first letter lowercased (`myPalette`).

### Palette schema

Every palette is a single flat table of named color slots. A palette must define every field it needs — see the `vim.tbl_extend` recipe above for how to derive one from a built-in palette.

#### `Color`

Each field accepts one of two forms:

| Form           | Example     | Notes              |
| -------------- | ----------- | ------------------ |
| Hex string     | `"#1e1e2e"` | `"#rrggbb"` format |
| 24-bit integer | `0x1e1e2e`  | `0xrrggbb` format  |

```lua
palettes = {
    MyPalette = {
        bg = "#1e1e2e",   -- hex string
        fg = 0xcdd6f4,    -- 24-bit integer
    },
},
```

#### UI Surfaces

| Field | Description |
| --- | --- |
| `bg`                | Canonical editor background. |
| `bg_float`          | Floating windows and secondary popups. |
| `bg_block`          | Recessed surfaces — code blocks, terminal, quotes. |
| `bg_panel`          | Sidebars, explorers and secondary panels. |
| `bg_bar`            | Statusline, tabline and winbar. |
| `bg_gutter`         | Sign column, line number and fold column. |
| `bg_visual`         | Visual selection and selected text. |
| `bg_popup_selected` | Selected completion/menu item. |
| `bg_cursorline`     | `CursorLine` and `CursorColumn`. |
| `bg_reference`      | LSP reference highlights. |
| `bg_signature`      | Active LSP signature parameter. |
| `bg_diff_add`       | Added-line background. |
| `bg_diff_change`    | Changed-line background. |
| `bg_diff_delete`    | Deleted-line background. |

#### Text hierarchy

| Field | Description |
| --- | --- |
| `fg`           | Primary editor text. |
| `fg_strong`    | Important text, headings and emphasis. |
| `fg_muted`     | Secondary text and navigation metadata. |
| `fg_subtle`    | Low-emphasis but readable secondary text. |
| `fg_disabled`  | Disabled text that remains identifiable. |
| `fg_invisible` | Non-essential structural decoration only. |

#### Cursor

| Field | Description |
| --- | --- |
| `cursor`      | Cursor background. |
| `cursor_text` | Foreground rendered underneath the cursor. |

#### Borders and separators

| Field | Description |
| --- | --- |
| `border`        | Standard floating-window and panel border. |
| `border_focus`  | Focused window / active panel border. |
| `border_subtle` | Quiet separators, splits and scrollbar details. |

#### Syntax — comments & literals

| Field | Description |
| --- | --- |
| `comment`  | Comments and documentation. |
| `string`   | String and character literals. |
| `number`   | Number and floating-point literals. |
| `boolean`  | Boolean literals. |
| `constant` | Constants and enum members. |

#### Syntax — language structure

| Field | Description |
| --- | --- |
| `keyword`  | Keywords, statements, conditionals and imports. |
| `preproc`  | Preprocessor, annotations, decorators and macros. |
| `operator` | Operators. |

#### Syntax — callable entities

| Field | Description |
| --- | --- |
| `fn`         | Functions, methods and calls. |
| `fn_builtin` | Built-in functions. |

#### Syntax — types

| Field | Description |
| --- | --- |
| `type`         | Types, structs, classes and interfaces. |
| `type_builtin` | Built-in types. |

#### Syntax — variables & members

| Field | Description |
| --- | --- |
| `variable`         | Ordinary identifiers. |
| `variable_builtin` | Built-in variables (`self`, `this`, …). |
| `parameter`        | Function parameters. |
| `property`         | Object fields and struct members. |
| `namespace`        | Modules, packages and namespaces. |

#### Syntax — special tokens & punctuation

| Field | Description |
| --- | --- |
| `special`   | Escape sequences and special characters. |
| `delimiter` | Brackets and punctuation. |
| `link`      | Navigation links and references. |

#### Diagnostics

| Field | Description |
| --- | --- |
| `error`       | LSP `ERROR`, `healthError` and `SpellBad`. |
| `warn`        | LSP `WARN`, `healthWarning` and `SpellCap`. |
| `info`        | LSP `INFO` and `SpellLocal`. |
| `hint`        | LSP `HINT` and `SpellRare`. |
| `todo`        | `TODO`, `FIXME` and related annotations. |
| `unnecessary` | Unnecessary code and semantically dimmed content. |

> Diagnostics should primarily use foregrounds, signs and undercurl. Avoid large, highly saturated diagnostic backgrounds.

#### Search

| Field | Description |
| --- | --- |
| `search`           | Search foreground. |
| `search_bg`        | Ordinary search background. |
| `search_active`    | Active search foreground. |
| `search_active_bg` | Active search background. |

> Keep search states distinguishable without excessive luminance.

#### Raw accents

Raw hues for reusable semantic accents. Use only when no dedicated semantic field is appropriate — examples: rainbow delimiters, git signs, plugin badges.

| Field | | Field | | Field |
| --- | --- | --- | --- | --- |
| `red`     | | `cyan`    | | `pink`    |
| `orange`  | | `blue`    | | `teal`    |
| `yellow`  | | `purple`  | | `brown`   |
| `green`   | | `magenta` | | `gray`    |

#### Terminal ANSI

| Field | Description | Field | Description |
| --- | --- | --- | --- |
| `term_0`  | ANSI black          | `term_8`  | ANSI bright black   |
| `term_1`  | ANSI red            | `term_9`  | ANSI bright red     |
| `term_2`  | ANSI green          | `term_10` | ANSI bright green   |
| `term_3`  | ANSI yellow         | `term_11` | ANSI bright yellow  |
| `term_4`  | ANSI blue           | `term_12` | ANSI bright blue    |
| `term_5`  | ANSI magenta        | `term_13` | ANSI bright magenta |
| `term_6`  | ANSI cyan           | `term_14` | ANSI bright cyan    |
| `term_7`  | ANSI white          | `term_15` | ANSI bright white   |

### 💡 Example: dim unused functions

`unnecessary` is the slot mapped to `DiagnosticUnnecessary` — the group LSP uses to flag unused functions, variables and parameters. To dim them, derive a palette from a built-in and override just that field:

```lua
local palette = require("witch.palette.umber")

require("witch").setup({
    palettes = {
        MyPalette = vim.tbl_extend("force", palette, {
            unnecessary = "#565f89",  -- e.g. reuse your comment color
        }),
    },
    palette = "myPalette",
})
```

Because Witch already maps `unnecessary` → `DiagnosticUnnecessary` in the `lsp` module, unused code is dimmed automatically — no need for `neodim` or similar plugins.

### 🔍 Inspecting the active palette

Print the active palette table:

```vim
:lua vim.print(require("witch").active_palette())
```

Or use `:Inspect` on a specific token to see which highlight group and color is actually rendered.

### 📌 Notes

- Overriding palette fields is the **recommended** way to customize — colors propagate consistently across the whole UI (diagnostics, floats, borders, diffs, …). Use the `vim.tbl_extend("force", builtin, { ... })` recipe from the [Custom](#custom) section to tweak a built-in palette.
- To build a palette from scratch, copy a built-in file from `lua/witch/palette/` and edit it — it doubles as a reference for every available slot.
- If you want a completely different variant (e.g. a new light mode), override the `bg*` and `fg*` fields first — they drive most of the visual difference.

## Custom modules

Give your module a unique name and a `build` function:

```lua
require("witch").setup({
    modules = {
        ["my-highlights"] = {
            lazy = false,
            enabled = true,
            build = function(palette, palette_name)
                return {
                    { "MyGroup", fg = palette.fg, bg = palette.bg },
                    { "MyOtherGroup", link = "Normal" },
                }
            end,
        },
    },
})
```

The `build` function is called every time the module is loaded **and** every time the active palette changes (so your groups stay in sync with `:Witch <palette>`).

If the builder grows large, move it into its own file and reference it with a string `build` instead of inlining a function.

## Commands

| Command                       | Description                                                                                                                 |
| ----------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| `:Witch <palette>`            | Switch to the given palette. An unknown name is silently ignored. |
| `:colorscheme witch-<palette>` | Standard colorscheme entry points for the built-ins only (`witch-dark`, `witch-light`, `witch-umber`, `witch-parchment`, `witch-nocturne`) — equivalent to `:Witch <palette>` after setup. |
| `:WitchDimToggle`             | Toggle dimming of inactive windows. Only registered when `dim.enabled = true`, on the first `WinNew`.                       |

`g.colors_name` is set to `witch-<palette>` after each palette switch, so `:colorscheme` (no args) reports the active palette. Every switch (via `:Witch <palette>` or `apply_palette`) also emits a `ColorScheme` autocmd with `witch-<palette>` as the pattern, so ecosystem plugins (lualine, nvim-tree, …) pick up the switch.

## Events

| `User` event          | Data         | Fired when                                                               |
| --------------------- | ------------ | ------------------------------------------------------------------------ |
| `WitchModuleLoaded`   | module name  | A module finishes building its highlights.                               |
| `WitchPaletteChanged` | palette name | `:Witch <palette>` (or `require("witch").apply_palette(...)`) completes. |

Example — react to a specific module:

```lua
vim.api.nvim_create_autocmd("User", {
    pattern = "WitchModuleLoaded",
    callback = function(ev)
        if ev.data == "nvimtree" then
            -- e.g. force NvimTree to re-render after its colors changed
            require("nvim-tree.view").redraw()
        end
    end,
})
```

### Overriding Highlights

Because Witch loads modules lazily, setting a highlight directly at startup (e.g., `vim.api.nvim_set_hl(0, "@comment", ...)`) will be overwritten when Witch eventually loads that module.

If you only want to tweak a few specific highlight groups (without writing a whole custom module), you can catch the `WitchModuleLoaded` event and use `nvim_set_hl` to surgically override the colors _after_ the module has finished loading.

```lua
vim.api.nvim_create_autocmd("User", {
    pattern = "WitchModuleLoaded",
    callback = function(ev)
        if ev.data == "treesitter" then
            -- Override specific Treesitter groups after Witch applies them
            vim.api.nvim_set_hl(0, "@comment", { fg = "#5c6370", italic = true })
            vim.api.nvim_set_hl(0, "@keyword", { fg = "#c678dd", bold = true })
        elseif ev.data == "lsp" then
            -- Tweak LSP diagnostic undercurls
            vim.api.nvim_set_hl(0, "DiagnosticUnderlineError", { undercurl = true, sp = "#e06c75" })
        end
    end,
})
```

This approach ensures your overrides survive palette switches and lazy-loading.

> **Note:** If you find yourself overriding _too many_ highlight groups, it is highly recommended to create a [Custom module](#custom-modules) instead. Alternatively, if you want to completely replace an existing module's highlights, you can simply override its `build` function directly in your `setup()`. The autocmd override approach is meant for quick, minor tweaks only.

### `WitchPaletteChanged` event

Witch emits a `User WitchPaletteChanged` event every time the palette is switched (via `:Witch <palette>` or `witch.apply_palette(name)`). The event's `data` field holds the new palette name (e.g. `"dark"`). It is also covered by the standard `ColorScheme` autocommand, since Witch sets `g.colors_name = "witch-<palette>"` on each switch.

```lua
vim.api.nvim_create_autocmd("User", {
    pattern = "WitchPaletteChanged",
    callback = function(ev)
        -- ev.data is the new palette name, e.g. "dark"
        print("Switched to palette: " .. ev.data)
    end,
})
```

## API

```lua
local witch = require("witch")

witch.setup(opts)              -- configure + apply
witch.apply_palette(name)      -- switch to a palette programmatically
witch.available_palette_names() -- list of all palette names (built-in + custom)
witch.active_palette_name()    -- e.g. "dark"
witch.active_palette()         -- the active palette table
witch.palette(name)            -- any palette table by name (built-in or custom), nil if unknown
witch.load_module_once(name)   -- apply a module's highlights once; see Manual lazy-loading
```

## Migration from v1

| v1                                  | v2                                                         |
| ----------------------------------- | ---------------------------------------------------------- |
| `theme.style = "dark"`              | `palette = "dark"`                                         |
| `theme.enabled = true`              | handled by per-module `enabled`                            |
| `theme.extras = { bracket = true }` | `modules = { bracket = { enabled = true, lazy = false } }` |
| `theme.customs = { mod }`           | `modules = { [name] = { build = fn } }`                    |
| `theme.on_highlight = fn`           | per-module `build` function                                |
| `more_themes = { X = {} }`          | `palettes = { X = {} }`                                    |
| `dim_inactive`                      | `dim` (same fields, plus `fade_bg`)                        |
| `switcher`                          | removed (`:Witch` is always available)                     |
| `User WitchHighlightDone`           | `User WitchModuleLoaded`                                   |

## Contributing

Witch is intentionally minimal — I only add features I actually use. That said, contributions are welcome.

### How to contribute

1. Fork the repo and create a branch: `git checkout -b your-feature`
2. Make your changes and test them in Neovim
3. Commit with a clear message and open a pull request

### What's welcome

- New highlight builder modules (see [Custom modules](#custom-modules) for the `build` format)
- Tweaks to existing palettes or new built-in palettes
- Bug fixes and luadoc/type annotation improvements
- README fixes and clarifications

### Before you open a PR

- Please run your changes in a real Neovim session (`nvim -u NONE` + `require("witch").setup({})`)
- If you're adding a new highlight group or palette, include a screenshot or short video showing the result
- Keep changes small and focused — one feature or fix per PR

Thanks for helping make Witch better!

## License

This project is licensed under the MIT License — see the [LICENSE](./LICENSE) file for details.
