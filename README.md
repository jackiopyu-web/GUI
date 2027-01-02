# AsterUI v11

AsterUI is an original, GUI-only interface library for script projects. Version 10 introduces a dashboard-oriented visual system inspired by the layout language of the user-provided VanadoraHub reference, while keeping AsterUI's own implementation and API.

The library focuses on the visual layer and reusable controls. It does not include executor integrations, game automation, bypasses, or gameplay functions.

## Design system

- Void Island palette: near-black surfaces, muted wine panels, coral-red highlights, and soft border contrast
- Compact vertical navigation rail and wide editorial content area
- New `Hero` cards for featured dashboard content
- New three-column `Stats` cards for concise metrics
- VoidHub-inspired compact Dynamic Island restore pill with logo tile, live dot, and waveform
- Refined typography, layered gradients, rounded surfaces, and restrained motion
- Draggable window with mouse and touch support
- Responsive scaling for compact screens
- Animated navigation, global search, minimize/restore, and stacked notifications

## Direct source

Raw library:
`https://raw.githubusercontent.com/jackiopyu-web/GUI/main/src/Library.lua`

Standalone bundle:
`https://raw.githubusercontent.com/jackiopyu-web/GUI/main/examples/AsterUI.Standalone.lua`

For a standard Roblox client project, place `src/Library.lua` in a ModuleScript and require it from a LocalScript. The standalone file bundles the library and showcase and does not require a sibling ModuleScript.

## Quick start

```lua
local AsterUI = require(path.to.Library)

local window = AsterUI.new({
    Title = "My Interface",
    Subtitle = "CONTROL CENTER",
    Accent = Color3.fromRGB(238, 75, 83),
})

local overview = window:Tab("Overview")
overview:Hero("Welcome", "A focused dashboard introduction.", "Continue", function()
    window:Notify("AsterUI", "Action selected.", 3, "success")
end)

overview:Stats({
    {Label = "Modules", Value = "08"},
    {Label = "Status", Value = "READY"},
    {Label = "Version", Value = "10"},
})
```

## Section methods

| Method | Description |
|---|---|
| `section:Hero(title, body, actionText, callback, eyebrow?)` | Large featured dashboard card |
| `section:Stats(items)` | Up to three compact metric cards |
| `section:Label(text)` | Small section heading |
| `section:Paragraph(title, body)` | Heading with supporting text |
| `section:Button(text, callback)` | Clickable action button |
| `section:Toggle(text, default, callback)` | Toggle with Get/Set |
| `section:Slider(text, min, max, default, callback)` | Slider with Get/Set |
| `section:Dropdown(text, options, callback)` | Dropdown with Get/Set |
| `section:Input(text, placeholder, callback)` | Text input |
| `section:Keybind(text, defaultKey, callback)` | Key display and capture |
| `section:Progress(text, percent, color?)` | Progress bar with Get/Set |
| `section:Separator()` | Divider |
| `section:Search(placeholder?)` | Sets global search placeholder |

## Window methods

- `window:Notify(title, message, duration?, type?)`
- `window:SetTitle(text)`, `window:SetSubtitle(text)`
- `window:SetStatus(text, color?)`, `window:SetAccent(color3)`
- `window:SetVisible(boolean)`, `window:Toggle()`
- `window:Minimize()`, `window:Show()`, `window:Destroy()`

## Runtime note

The source is written against standard Roblox client UI APIs. It has not been executed in a Roblox runtime in this environment. Validate on desktop and touch devices before publishing.

## License

MIT
