-- AsterUI v4 demo
-- IMPORTANT:
-- 1. Put src/Library.lua into a ModuleScript named "Library" in ReplicatedStorage.
-- 2. Put this file into a LocalScript in StarterPlayer > StarterPlayerScripts.
-- 3. Press Play in Roblox Studio (the GUI appears while the game is running).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local libraryModule = ReplicatedStorage:WaitForChild("Library", 10)

if not libraryModule then
    warn("[AsterUI Demo] ModuleScript 'Library' was not found in ReplicatedStorage.")
    return
end

local AsterUI = require(libraryModule)
local window = AsterUI.new({
    Title = "AsterUI",
    Subtitle = "MODERN INTERFACE DEMO",
    Name = "AsterUIDemo",
})

local home = window:Tab("Home")
home:Label("OVERVIEW")
home:Paragraph("Welcome to AsterUI", "A clean, responsive Roblox interface. Drag the top bar to move the window, or use the dash button to minimize it.")
home:Button("Test notification", function()
    window:Notify("Everything is ready", "Your AsterUI demo is running correctly.", 4)
end)
home:Progress("Demo progress", 68)
home:Separator()
home:Button("Change accent color", function()
    window:SetAccent(Color3.fromRGB(40, 190, 255))
    window:Notify("Theme updated", "Accent color changed to blue.")
end)

local controls = window:Tab("Controls")
controls:Search("Find a control...")
controls:Label("INTERACTIVE COMPONENTS")
controls:Toggle("Enable example feature", true, function(enabled)
    print("Example feature:", enabled)
end)
controls:Slider("Intensity", 0, 100, 45, function(value)
    print("Intensity:", value)
end)
controls:Dropdown("Select a mode", {"Default", "Performance", "Visual"}, function(option)
    print("Selected mode:", option)
end)
controls:Keybind("Demo action key", "K", function(key)
    window:Notify("Key pressed", key.Name .. " was pressed.")
end)
controls:Input("Custom message", "Type something and press Enter", function(value, enterPressed)
    if enterPressed and value ~= "" then
        window:Notify("Message received", value)
    end
end)

local about = window:Tab("About")
about:Label("ABOUT THIS PROJECT")
about:Paragraph("Built for Roblox Studio", "AsterUI uses native Roblox UI objects and standard LocalScripts. It does not require executor-only functions or external assets.")
about:Button("Show library status", function()
    window:SetSubtitle("CUSTOMIZED INTERFACE")
    window:Notify("AsterUI v3", "Library loaded successfully.")
end)

window:LoadingScreen("AsterUI", "Preparing your interface...", 1.8)
window:Notify("Welcome", "AsterUI is ready. Explore the new controls and animations.", 4, "success")
