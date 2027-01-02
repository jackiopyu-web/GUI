-- AsterUI v12 - Options-table API showcase
-- UI-only examples with harmless callbacks.
local AsterUI = require(script.Parent:WaitForChild("Library"))
local Window = AsterUI.CreateWindow({
    Title = "AsterUI", Subtitle = "VOID ISLAND / COMPONENT API",
    Name = "AsterUIShowcase", Icon = "A",
})
local Overview = Window:CreateTab({ Name = "Overview" })
Overview:CreateHero({
    Eyebrow = "ASTERUI / V12",
    Title = "A cleaner way to build interfaces.",
    Description = "A compact component API with polished controls, reusable sections, and a minimal floating island.",
    ActionText = "Show notification",
    Callback = function()
        Window:CreateNotification({ Title = "AsterUI", Content = "Your interface is ready.", Duration = 3, Type = "success" })
    end,
})
Overview:CreateStats({
    { Name = "Components", Value = "10+" },
    { Name = "Theme", Value = "Void" },
    { Name = "Build", Value = "12.0" },
})
local Controls = Window:CreateTab({ Name = "Controls" })
local Preferences = Controls:CreateGroupbox({ Name = "Preferences" })
Preferences:CreateToggle({ Name = "Enable demo state", CurrentValue = true, Callback = function(value) print("Demo state:", value) end })
Preferences:CreateSlider({ Name = "Intensity", Range = { 0, 100 }, CurrentValue = 65, Callback = function(value) print("Intensity:", value) end })
Preferences:CreateDropdown({ Name = "Display mode", Options = { "Compact", "Balanced", "Comfortable" }, Callback = function(value) print("Display mode:", value) end })
Preferences:CreateInput({ Name = "Label", PlaceholderText = "Type a label...", Callback = function(value) print("Label:", value) end })
Preferences:CreateKeybind({ Name = "Demo shortcut", CurrentKeybind = "K", Callback = function(key) print("Pressed:", key.Name) end })
local About = Window:CreateTab({ Name = "About" })
About:CreateSection({ Name = "Library" })
About:CreateParagraph({ Title = "GUI-only by design", Content = "AsterUI provides reusable interface components. Application behavior belongs in your own callbacks." })
About:CreateProgress({ Name = "Example progress", CurrentValue = 72 })
Window:CreateNotification({ Title = "Welcome", Content = "AsterUI v12 component API loaded.", Duration = 4, Type = "success" })
