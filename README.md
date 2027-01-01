# AsterUI v6

AsterUI is an original, modern Roblox UI library built with native Roblox UI instances. It is intended for Roblox Studio projects and standard LocalScripts. It does not use executor-only APIs or external assets.

## Install it correctly

The demo will not appear if the module is placed in the wrong service or if the example is run as a normal Script.

1. In Roblox Studio, open **Explorer**.
2. Find **ReplicatedStorage** and insert a **ModuleScript**.
3. Rename that ModuleScript to exactly **Library**.
4. Open `src/Library.lua` from this repository, copy all of its code, and paste it into the ModuleScript.
5. Find **StarterPlayer > StarterPlayerScripts** and insert a **LocalScript**.
6. Copy `examples/Example.client.lua` into that LocalScript.
7. Press **Play** (F5) in Studio. The interface appears during the running game, not while simply editing the place.

Expected Explorer layout:

```text
ReplicatedStorage
└── Library              (ModuleScript)

StarterPlayer
└── StarterPlayerScripts
    └── AsterUIExample   (LocalScript)
```

## Quick start

```lua
local AsterUI = require(game:GetService("ReplicatedStorage"):WaitForChild("Library"))

local window = AsterUI.new({
    Title = "My Project",
    Subtitle = "CUSTOM INTERFACE",
})

local tab = window:Tab("Main")
tab:Paragraph("Hello", "Your interface is ready.")
tab:Button("Notify", function()
    window:Notify("AsterUI", "The button works.")
end)
```

## Components

- `AsterUI.new({ Title?, Subtitle?, Name?, Accent? })`
- `window:Tab(name)`
- `tab:Label(text)`
- `tab:Paragraph(title, body)`
- `tab:Button(text, callback)`
- `tab:Toggle(text, default, callback)`
- `tab:Slider(text, min, max, default, callback)`
- `tab:Dropdown(text, options, callback)`
- `tab:Input(text, placeholder, callback)`
- `tab:Keybind(text, defaultKey, callback)` — click the key field, then press a keyboard key.
- `tab:Progress(text, initialPercent, color?)` — returns `Get()` and `Set(percent)`.
- `tab:Separator()`
- `tab:Search(placeholder?)` — filters visible controls on the current tab.
- `window:Notify(title, message, duration?, type?)` — returns a handle with `Close()` and `Instance`.
- `window:LoadingScreen(title?, message?, duration?)` — shows an animated startup overlay and returns a `Close()` handle.
- `window:SetAccent(color3)`
- `window:SetStatus(text, color?)` — updates the sidebar status label and optional status dot color.
- `window.SearchBox` — global search TextBox that filters controls across all tabs as you type.
- `window.SearchResults` — number of matching controls in the most recent search.
- `window:SetTitle(text)`, `window:SetSubtitle(text)`, `window:SetVisible(boolean)`, `window:Toggle()`
- `window:Minimize()`, `window:Show()`, `window:Destroy()`

## Included in v6

- Global live search bar at the top of the content area; searches labels and button text across every tab.
- Matching controls are filtered immediately, and the first tab containing a match is opened automatically.

## Included in v5

- Refined dark layout with gradient header accents and a compact sidebar status indicator
- Improved input-listener cleanup when the window is destroyed
- Guarded minimize/restore transitions to prevent rapid repeated toggles
- Responsive scaling for smaller screens
- Draggable header with mouse and touch input
- Floating restore button when minimized
- Tab navigation with slide-in transitions and scrolling pages
- Per-tab live search for filtering controls
- Optional animated startup/loading overlay
- Animated buttons, minimize/restore transitions, and stacked notification cards
- Notification types: `success`, `error`, `warning`, and `info`
- Notification countdown bars and manual close handles
- Keybind capture, progress indicators, and separators
- Toggle, slider, dropdown, and text input components

## Notes

This is an actively developed starter library. The source has not been runtime-tested in Roblox Studio in this environment. Test it in Studio on desktop and mobile before publishing. Check the Studio Output window if a callback or setup step reports an error.

## License

MIT
