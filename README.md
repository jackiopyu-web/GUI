# AsterUI

AsterUI is an original Roblox Luau interface library built with native Roblox UI instances. It is designed for projects in Roblox Studio and does not rely on executor-only APIs or external libraries.

## Installation

1. Create a **ModuleScript** named `Library` in `ReplicatedStorage`.
2. Paste the contents of `src/Library.lua` into that ModuleScript.
3. Create a **LocalScript** in `StarterPlayerScripts`.
4. Copy the example from `examples/Example.client.lua` and run the place in Studio.

## Quick start

```lua
local AsterUI = require(game:GetService("ReplicatedStorage"):WaitForChild("Library"))
local window = AsterUI.new({ Title = "My Project" })

local tab = window:Tab("Main")
tab:Button("Click me", function()
    window:Notify("Hello", "AsterUI is ready.")
end)
```

## API

- `AsterUI.new({ Title?, Name?, Accent? })` creates a window.
- `window:Tab(name)` creates a tab and returns its section methods.
- `tab:Label(text)` adds a section label.
- `tab:Paragraph(title, body)` adds descriptive text.
- `tab:Button(text, callback)` adds a button.
- `tab:Toggle(text, default, callback)` adds a toggle.
- `tab:Slider(text, min, max, default, callback)` adds a slider.
- `tab:Dropdown(text, options, callback)` cycles through the supplied options.
- `tab:Input(text, placeholder, callback)` adds a text input.
- `window:Notify(title, message, duration?)` shows a notification.
- `window:SetAccent(color3)` changes the accent color.
- `window:Minimize()`, `window:Show()`, and `window:Destroy()` control the window lifecycle.

## Notes

- This is a starter library, not a finished production UI framework.
- Test each control in Roblox Studio and adapt the layout to your game's needs.
- UI callbacks are protected with `pcall`; callback errors are sent to the Studio output.
- The slider and touch behavior should be tested on the target devices before release.

## License

MIT
