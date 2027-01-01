# AsterUI v9

AsterUI is a polished, GUI-only interface library for script projects. It focuses on the visual layer and reusable controls: windows, tabs, search, buttons, toggles, sliders, dropdowns, inputs, keybind displays, progress bars, and notifications.

The library does not include executor integrations, game automation, bypasses, or gameplay functions. Supply your own harmless UI callbacks.

## Design highlights

- Original AsterUI implementation; visual inspiration only from VanadoraHub's public preview pages

- Crimson-noir visual system: near-black and wine surfaces, coral accents, a compact icon rail, and refined card controls inspired by the public VanadoraHub design previews
- Draggable window with mouse and touch support
- Responsive scaling for compact screens
- Animated tab navigation and interactive surfaces
- Global search across tabs and component rows
- Floating restore button and animated minimize/restore
- Stacked notifications with type accents and countdown bars
- Reusable controls with callback protection
- Explicit connection cleanup through `window:Destroy()`
- Optional `config.Parent` for a caller-provided UI container

## Direct source URL

Raw library source:
`https://raw.githubusercontent.com/jackiopyu-web/GUI/main/src/Library.lua`

The URL identifies the source file; it is not itself a Roblox ModuleScript. For a standalone run that does not rely on `script.Parent`, use [examples/AsterUI.Standalone.lua](examples/AsterUI.Standalone.lua). It bundles the library and showcase in one file and avoids the nil-parent require error.

For a standard Roblox project, use `src/Library.lua` as a ModuleScript and require it from a LocalScript in the same hierarchy.

## Quick start

```lua
local AsterUI = require(path.to.Library)

local window = AsterUI.new({
    Title = "My Script UI",
    Subtitle = "CONTROL CENTER",
    Accent = Color3.fromRGB(139, 92, 246),
})

local tab = window:Tab("Main")
tab:Paragraph("Hello", "Your interface is ready.")
tab:Button("Show notification", function()
    window:Notify("AsterUI", "The button callback ran.", 4, "success")
end)
```

## Constructor

```lua
AsterUI.new({
    Title = "AsterUI",       -- window title
    Subtitle = "SCRIPT UI",  -- small header subtitle
    Name = "AsterUI",        -- ScreenGui name
    Icon = "A",              -- emblem and restore-button text
    Accent = Color3,         -- optional accent color
    Parent = screenGuiParent,-- optional UI parent; defaults to LocalPlayer.PlayerGui
    DisplayOrder = 80,
})
```

## Components

| Method | Description |
|---|---|
| `window:Tab(name)` | Creates a navigation tab and returns its section |
| `section:Label(text)` | Small section heading |
| `section:Paragraph(title, body)` | Heading with supporting text |
| `section:Button(text, callback)` | Clickable action button |
| `section:Toggle(text, default, callback)` | Toggle; returns `Get()` and `Set(value)` |
| `section:Slider(text, min, max, default, callback)` | Slider; returns `Get()` and `Set(value)` |
| `section:Dropdown(text, options, callback)` | Dropdown; returns `Get()` and `Set(value)` |
| `section:Input(text, placeholder, callback)` | Text input; callback receives text and Enter state |
| `section:Keybind(text, defaultKey, callback)` | Key display/capture; callback receives the key |
| `section:Progress(text, percent, color?)` | Progress bar; returns `Get()` and `Set(percent)` |
| `section:Separator()` | Divider |
| `section:Search(placeholder?)` | Sets the global search placeholder |

## Window methods

- `window:Notify(title, message, duration?, type?)` — types: `success`, `error`, `warning`, `info`; returns `Close()` and `Instance`.
- `window:SetTitle(text)`
- `window:SetSubtitle(text)`
- `window:SetStatus(text, color?)`
- `window:SetAccent(color3)`
- `window:SetVisible(boolean)`, `window:Toggle()`
- `window:Minimize()`, `window:Show()`
- `window:Destroy()`

The global search field is also exposed as `window.SearchBox`; the latest number of matching rows is `window.SearchResults`.

## Example

See [examples/Example.client.lua](examples/Example.client.lua) for a showcase of the available components and UI-only demo callbacks.

## Runtime note

This source is written against standard Roblox client UI APIs. It has been statically reviewed for structure, but it has not been executed in a Roblox runtime here. Test on desktop and touch devices before publishing, and check the runtime output for environment-specific issues.

## License

MIT
