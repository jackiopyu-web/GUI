-- AsterUI v8 - GUI-only showcase
-- This example demonstrates interface components with harmless local callbacks.
-- Supply a client-side ScreenGui parent through config.Parent if your host manages the UI container.

local AsterUI = require(script.Parent:WaitForChild("Library"))

local window = AsterUI.new({
    Title = "AsterUI",
    Subtitle = "PREMIUM INTERFACE EXPERIENCE",
    Name = "AsterUIShowcase",
    Icon = "A",
    Accent = Color3.fromRGB(124, 92, 255),
})

local home = window:Tab("Overview")
home:Label("WELCOME")
home:Paragraph("AsterUI v8", "A refreshed script-GUI interface with a premium dark surface, animated navigation, responsive sizing, and polished controls.")
home:Button("Preview success notification", function()
    window:Notify("Interface ready", "Your AsterUI notification preview is working.", 4, "success")
end)
home:Button("Switch accent to cyan", function()
    window:SetAccent(Color3.fromRGB(58, 183, 255))
    window:Notify("Theme updated", "The accent color has been changed.", 3, "info")
end)
local progress = home:Progress("Example progress", 68)
home:Button("Advance progress", function()
    progress:Set(math.min(progress:Get() + 8, 100))
end)

local controls = window:Tab("Components")
controls:Label("INTERACTIVE ELEMENTS")
controls:Toggle("Demo toggle", true, function(enabled)
    print("Demo toggle:", enabled)
end)
controls:Slider("Demo intensity", 0, 100, 45, function(value)
    print("Demo slider:", value)
end)
controls:Dropdown("Choose a visual preset", {"Violet", "Ocean", "Graphite"}, function(option)
    print("Selected preset:", option)
end)
controls:Input("Custom note", "Type a short note...", function(value, submitted)
    if submitted and value ~= "" then
        window:Notify("Input received", value, 3, "info")
    end
end)
controls:Keybind("Demo keybind", "K", function(key)
    window:Notify("Key detected", key.Name .. " was pressed.", 2, "success")
end)
controls:Separator()
controls:Paragraph("Searchable controls", "Use the search field above to filter component rows across every tab.")

local about = window:Tab("About")
about:Label("PROJECT DETAILS")
about:Paragraph("Designed as a GUI layer", "AsterUI provides interface construction and user interaction components. Add your own permitted callbacks from the script that uses the library.")
about:Button("Show library status", function()
    window:SetStatus("ONLINE", Color3.fromRGB(65, 218, 155))
    window:Notify("AsterUI v8", "The showcase is active.", 3, "success")
end)

window:SetStatus("READY", Color3.fromRGB(65, 218, 155))
window:Notify("Welcome to AsterUI", "Explore the redesigned interface and component gallery.", 4, "success")
