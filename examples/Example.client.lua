-- AsterUI v10 - Crimson Atelier showcase
-- GUI-only components and harmless demonstration callbacks.

local AsterUI = require(script.Parent:WaitForChild("Library"))

local window = AsterUI.new({
    Title = "AsterUI",
    Subtitle = "CRIMSON ATELIER  /  INTERFACE SYSTEM",
    Name = "AsterUIShowcase",
    Icon = "A",
    Accent = Color3.fromRGB(238, 75, 83),
})

local overview = window:Tab("Overview")
overview:Hero(
    "A more considered interface.",
    "AsterUI brings a refined dashboard layout, expressive cards, and a compact navigation system into one reusable GUI layer.",
    "Explore components",
    function() window:Notify("AsterUI", "The component gallery is ready.", 3, "success") end,
    "ASTERUI  /  DESIGN SYSTEM"
)
overview:Stats({
    {Label = "Components", Value = "09", Detail = "Reusable controls"},
    {Label = "Interface", Value = "V10", Detail = "Crimson Atelier"},
    {Label = "Status", Value = "READY", Detail = "UI layer active"},
})
overview:Label("QUICK ACTIONS")
overview:Button("Preview notification", function()
    window:Notify("Everything is ready", "The AsterUI notification system is working.", 4, "success")
end)
overview:Paragraph("Built for clarity", "A focused interface foundation with clear hierarchy, generous spacing, and subtle motion.")

local components = window:Tab("Components")
components:Label("INTERACTIVE ELEMENTS")
components:Toggle("Demo toggle", true, function(enabled)
    print("Demo toggle:", enabled)
end)
components:Slider("Demo intensity", 0, 100, 45, function(value)
    print("Demo slider:", value)
end)
components:Dropdown("Choose a visual preset", {"Crimson", "Graphite", "Rose"}, function(option)
    print("Selected preset:", option)
end)
components:Input("Custom note", "Type a short note...", function(value, submitted)
    if submitted and value ~= "" then
        window:Notify("Input received", value, 3, "info")
    end
end)
components:Keybind("Demo keybind", "K", function(key)
    window:Notify("Key detected", key.Name .. " was pressed.", 2, "success")
end)
components:Progress("Example progress", 68)
components:Separator()
components:Paragraph("Searchable controls", "Use the global search field to filter component rows across tabs.")

local about = window:Tab("About")
about:Hero("Designed as a GUI layer", "AsterUI provides reusable interface construction and interaction components. Supply your own permitted callbacks.", "Show status", function()
    window:SetStatus("ONLINE", Color3.fromRGB(110, 231, 160))
    window:Notify("AsterUI v10", "The showcase is active.", 3, "success")
end, "PROJECT NOTES")
about:Stats({
    {Label = "Architecture", Value = "Modular"},
    {Label = "Runtime", Value = "Client UI"},
    {Label = "License", Value = "MIT"},
})

window:SetStatus("READY", Color3.fromRGB(110, 231, 160))
window:Notify("Welcome to AsterUI", "Explore the Crimson Atelier interface.", 4, "success")
