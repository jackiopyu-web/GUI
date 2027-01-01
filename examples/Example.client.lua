-- Place Library.lua in ReplicatedStorage and this script in StarterPlayerScripts.
local AsterUI = require(game:GetService("ReplicatedStorage"):WaitForChild("Library"))

local window = AsterUI.new({
    Title = "AsterUI Demo",
    Name = "AsterUIDemo",
})

local home = window:Tab("Home")
home:Label("GET STARTED")
home:Paragraph("Welcome", "This is an original, lightweight Roblox Studio UI library.")
home:Button("Show notification", function()
    window:Notify("AsterUI", "Your interface is working.")
end)

local settings = window:Tab("Settings")
settings:Toggle("Example toggle", false, function(enabled)
    print("Toggle:", enabled)
end)
settings:Slider("Example value", 0, 100, 35, function(value)
    print("Slider:", value)
end)
settings:Dropdown("Choose an option", {"Alpha", "Beta", "Gamma"}, function(value)
    print("Selected:", value)
end)
settings:Input("Player note", "Enter a note...", function(value)
    print("Input:", value)
end)
