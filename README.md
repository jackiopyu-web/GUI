# AsterUI v12

AsterUI is a GUI-only Luau interface library. Its visual direction takes inspiration from the uploaded VoidHub reference—compact dark surfaces, a slim navigation rail, clear component hierarchy, polished notifications, and a floating minimize/restore island—while keeping AsterUI's own implementation and API.

The VoidHub source was used as a design and API reference. Executor integrations, file/clipboard APIs, game automation, teleport/server-hop actions, and gameplay features are not included.

## Quick start

```lua
local AsterUI = require(path.to.Library)
local Window = AsterUI.CreateWindow({ Title = "My Interface", Subtitle = "COMPONENT SHOWCASE" })
local Main = Window:CreateTab({ Name = "Main" })
local Settings = Main:CreateGroupbox({ Name = "Settings" })

Settings:CreateToggle({
    Name = "Enabled",
    CurrentValue = false,
    Callback = function(value) print("Enabled:", value) end,
})

Settings:CreateSlider({
    Name = "Amount",
    Range = { 0, 100 },
    CurrentValue = 50,
    Callback = function(value) print("Amount:", value) end,
})

Settings:CreateDropdown({
    Name = "Mode",
    Options = { "Compact", "Balanced", "Comfortable" },
    Callback = function(value) print("Mode:", value) end,
})

Window:CreateNotification({
    Title = "Ready",
    Content = "The interface is ready.",
    Duration = 3,
    Type = "success",
})
```

## Window API

- AsterUI.CreateWindow(options) — create a window
- Window:CreateTab({ Name }) — add a navigation tab
- Window:CreateNotification(options) — show a notification
- Window:Minimize() — minimize to the floating island
- Window:Restore() / Window:Show() — restore the window
- Window:Toggle() — toggle visibility
- Window:Destroy() — disconnect and destroy the interface

## Component API

All constructors accept an options table.

- Tab:CreateSection({ Name }) — section heading
- Tab:CreateGroupbox({ Name }) — group heading alias
- Tab:CreateLabel({ Text })
- Tab:CreateParagraph({ Title, Content })
- Tab:CreateHero({ Eyebrow, Title, Description, ActionText, Callback })
- Tab:CreateStats(items)
- Tab:CreateButton({ Name, Callback })
- Tab:CreateToggle({ Name, CurrentValue, Callback })
- Tab:CreateSlider({ Name, Range, CurrentValue, Callback })
- Tab:CreateDropdown({ Name, Options, Callback })
- Tab:CreateInput({ Name, PlaceholderText, Callback })
- Tab:CreateKeybind({ Name, CurrentKeybind, Callback })
- Tab:CreateProgress({ Name, CurrentValue, Color })

Note: CreateGroupbox and CreateSection currently add a named heading within the tab content flow. They are not independently-columned containers yet.

## Compatibility

The original positional methods remain available: AsterUI.new, Window:Tab, and tab methods Button, Toggle, Slider, Dropdown, Input, Keybind, Label, Paragraph, Hero, and Stats.

## Scope

AsterUI supplies presentation and generic UI interactions only. Callbacks are provided by the integrating project. No executor APIs, exploit functions, gameplay automation, or bypasses are bundled.
