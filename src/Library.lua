-- AsterUI - original Roblox UI library
-- Use from a LocalScript in Roblox Studio. No executor APIs or external dependencies.

local AsterUI = {}
AsterUI.__index = AsterUI

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local COLORS = {
    Background = Color3.fromRGB(17, 18, 25),
    Panel = Color3.fromRGB(23, 24, 33),
    Surface = Color3.fromRGB(31, 33, 44),
    Hover = Color3.fromRGB(42, 44, 58),
    Text = Color3.fromRGB(239, 240, 248),
    Muted = Color3.fromRGB(151, 154, 171),
    Accent = Color3.fromRGB(151, 105, 255),
    Stroke = Color3.fromRGB(54, 56, 72),
}

local function create(className, props, parent)
    local obj = Instance.new(className)
    for key, value in pairs(props or {}) do obj[key] = value end
    obj.Parent = parent
    return obj
end

local function corner(parent, radius)
    create("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, parent)
end

local function stroke(parent, color, transparency)
    create("UIStroke", { Color = color or COLORS.Stroke, Transparency = transparency or 0.25, Thickness = 1 }, parent)
end

local function tween(object, duration, properties)
    local t = TweenService:Create(object, TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), properties)
    t:Play()
    return t
end

local function label(parent, text, size, color, font)
    return create("TextLabel", {
        BackgroundTransparency = 1, Text = text or "", TextColor3 = color or COLORS.Text,
        TextSize = size or 14, Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.new(1, 0, 0, 22),
    }, parent)
end

function AsterUI.new(config)
    config = config or {}
    local self = setmetatable({}, AsterUI)
    self.Theme = table.clone(COLORS)
    if config.Accent then self.Theme.Accent = config.Accent end
    self.Tabs = {}
    self.Destroyed = false

    local gui = create("ScreenGui", {
        Name = config.Name or "AsterUI", ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, player:WaitForChild("PlayerGui"))
    self.Gui = gui

    local main = create("Frame", {
        Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(690, 440),
        BackgroundColor3 = self.Theme.Background, BorderSizePixel = 0,
    }, gui)
    self.Main = main
    corner(main, 12); stroke(main, self.Theme.Stroke)
    create("UISizeConstraint", { MinSize = Vector2.new(340, 300), MaxSize = Vector2.new(900, 650) }, main)

    local scale = create("UIScale", { Scale = 1 }, main)
    local function updateScale()
        local camera = workspace.CurrentCamera
        if camera then
            local v = camera.ViewportSize
            scale.Scale = math.clamp(math.min(v.X / 820, v.Y / 570), 0.62, 1)
        end
    end
    updateScale()
    if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale) end

    local top = create("Frame", { Name = "Topbar", Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = self.Theme.Panel, BorderSizePixel = 0 }, main)
    corner(top, 12)
    local title = label(top, config.Title or "AsterUI", 16, self.Theme.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(18, 0); title.Size = UDim2.new(1, -100, 1, 0)
    local close = create("TextButton", { Text = "×", Font = Enum.Font.GothamMedium, TextSize = 24, TextColor3 = self.Theme.Muted, BackgroundTransparency = 1, Size = UDim2.fromOffset(42, 42), Position = UDim2.new(1, -48, 0, 6) }, top)
    close.MouseButton1Click:Connect(function() self:Minimize() end)

    local sidebar = create("Frame", { Name = "Sidebar", Position = UDim2.fromOffset(0, 54), Size = UDim2.new(0, 166, 1, -54), BackgroundColor3 = self.Theme.Panel, BorderSizePixel = 0 }, main)
    self.Sidebar = sidebar
    local tabList = create("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 12), Size = UDim2.new(1, -20, 1, -24) }, sidebar)
    create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, tabList)

    local content = create("Frame", { Name = "Content", Position = UDim2.new(0, 166, 0, 54), Size = UDim2.new(1, -166, 1, -54), BackgroundTransparency = 1 }, main)
    self.Content = content

    local dragInput, dragStart, startPos
    top.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragInput, dragStart, startPos = input, input.Position, main.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragInput and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input == dragInput then dragInput = nil end
    end)

    local reopen = create("TextButton", { Name = "Reopen", Text = "A", Visible = false, Size = UDim2.fromOffset(48, 48), Position = UDim2.new(0, 18, 0.5, -24), BackgroundColor3 = self.Theme.Accent, TextColor3 = Color3.new(1,1,1), TextSize = 18, Font = Enum.Font.GothamBold }, gui)
    corner(reopen, 24); stroke(reopen, self.Theme.Accent)
    reopen.MouseButton1Click:Connect(function() self:Show() end)
    self.ReopenButton = reopen

    self._makeTab = function(name)
        local page = create("ScrollingFrame", { Name = name, Visible = false, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1,1), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollBarImageColor3 = self.Theme.Accent }, content)
        local pad = create("UIPadding", { PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16), PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18) }, page)
        local layout = create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }, page)
        local tabButton = create("TextButton", { Text = name, Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = self.Theme.Surface, TextColor3 = self.Theme.Muted, Font = Enum.Font.GothamMedium, TextSize = 13, AutoButtonColor = false }, tabList)
        corner(tabButton, 7)
        local tab = { Page = page, Button = tabButton }
        table.insert(self.Tabs, tab)
        local function select()
            for _, item in ipairs(self.Tabs) do
                item.Page.Visible = false
                item.Button.BackgroundColor3 = self.Theme.Surface
                item.Button.TextColor3 = self.Theme.Muted
            end
            page.Visible = true
            tabButton.BackgroundColor3 = self.Theme.Accent
            tabButton.TextColor3 = Color3.new(1,1,1)
        end
        tabButton.MouseButton1Click:Connect(select)
        if #self.Tabs == 1 then select() end

        local section = {}
        local function row(height)
            local frame = create("Frame", { Size = UDim2.new(1, 0, 0, height), BackgroundColor3 = self.Theme.Panel, BorderSizePixel = 0 }, page)
            corner(frame, 8); stroke(frame)
            return frame
        end
        function section:Label(text)
            local f = row(34); local l = label(f, text, 13, self.Theme.Muted, Enum.Font.GothamBold); l.Position = UDim2.fromOffset(10,0); l.Size = UDim2.new(1,-20,1,0); return l
        end
        function section:Paragraph(titleText, body)
            local f = row(74)
            local t = label(f, titleText, 14, self.Theme.Text, Enum.Font.GothamBold); t.Position = UDim2.fromOffset(12,8); t.Size = UDim2.new(1,-24,0,22)
            local b = label(f, body, 12, self.Theme.Muted); b.Position = UDim2.fromOffset(12,32); b.Size = UDim2.new(1,-24,0,34); b.TextWrapped = true; b.TextYAlignment = Enum.TextYAlignment.Top
            return f
        end
        function section:Button(text, callback)
            local f = row(42)
            local b = create("TextButton", { Text = text, Size = UDim2.new(1,-16,1,-12), Position = UDim2.fromOffset(8,6), BackgroundColor3 = self.Theme.Surface, TextColor3 = self.Theme.Text, Font = Enum.Font.GothamMedium, TextSize = 13, AutoButtonColor = false }, f)
            corner(b, 6)
            b.MouseEnter:Connect(function() tween(b, .12, {BackgroundColor3=self.Theme.Hover}) end)
            b.MouseLeave:Connect(function() tween(b, .12, {BackgroundColor3=self.Theme.Surface}) end)
            b.MouseButton1Click:Connect(function() if callback then task.spawn(function() local ok, err = pcall(callback); if not ok then warn("[AsterUI] "..tostring(err)) end end) end end)
            return b
        end
        function section:Toggle(text, default, callback)
            local state = default == true
            local f = row(44); local l = label(f,text,13,self.Theme.Text); l.Position = UDim2.fromOffset(12,0); l.Size = UDim2.new(1,-76,1,0)
            local b = create("TextButton", { Text = "", Size = UDim2.fromOffset(42,22), Position = UDim2.new(1,-54,.5,-11), BackgroundColor3 = state and self.Theme.Accent or self.Theme.Hover, AutoButtonColor = false }, f); corner(b,11)
            local dot = create("Frame", { Size = UDim2.fromOffset(16,16), Position = state and UDim2.new(1,-19,.5,-8) or UDim2.fromOffset(3,3), BackgroundColor3 = Color3.new(1,1,1), BorderSizePixel = 0 }, b); corner(dot,8)
            b.MouseButton1Click:Connect(function() state = not state; tween(b,.15,{BackgroundColor3=state and self.Theme.Accent or self.Theme.Hover}); tween(dot,.15,{Position=state and UDim2.new(1,-19,.5,-8) or UDim2.fromOffset(3,3)}); if callback then pcall(callback,state) end end)
            return {Get=function() return state end, Set=function(_,v) if state ~= v then b:Activate() end end}
        end
        function section:Slider(text, min, max, default, callback)
            min, max = min or 0, max or 100
            local value = math.clamp(default or min,min,max)
            local f = row(62); local l = label(f,text.."  "..tostring(value),13,self.Theme.Text); l.Position=UDim2.fromOffset(12,4); l.Size=UDim2.new(1,-24,0,22)
            local bar = create("TextButton",{Text="",Position=UDim2.fromOffset(12,37),Size=UDim2.new(1,-24,0,8),BackgroundColor3=self.Theme.Hover,AutoButtonColor=false},f); corner(bar,4)
            local fill = create("Frame",{Size=UDim2.new((value-min)/(max-min),0,1,0),BackgroundColor3=self.Theme.Accent,BorderSizePixel=0},bar); corner(fill,4)
            local function setFromX(x)
                local pct=math.clamp((x-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1); value=math.floor(min+(max-min)*pct+0.5); fill.Size=UDim2.new(pct,0,1,0); l.Text=text.."  "..tostring(value); if callback then pcall(callback,value) end
            end
            bar.MouseButton1Down:Connect(function(x) setFromX(x) end)
            bar.MouseButton1Up:Connect(function(x) setFromX(x) end)
            return {Get=function() return value end}
        end
        function section:Input(text, placeholder, callback)
            local f=row(62); local l=label(f,text,12,self.Theme.Muted); l.Position=UDim2.fromOffset(12,3)
            local box=create("TextBox",{Text="",PlaceholderText=placeholder or "Type here...",ClearTextOnFocus=false,Position=UDim2.fromOffset(12,27),Size=UDim2.new(1,-24,0,26),BackgroundColor3=self.Theme.Surface,TextColor3=self.Theme.Text,PlaceholderColor3=self.Theme.Muted,Font=Enum.Font.Gotham,TextSize=12},f); corner(box,5)
            box.FocusLost:Connect(function(enter) if callback then pcall(callback,box.Text,enter) end end)
            return box
        end
        function section:Dropdown(text, options, callback)
            local f=row(44); local b=create("TextButton",{Text=text.."  ▾",TextXAlignment=Enum.TextXAlignment.Left,Position=UDim2.fromOffset(8,6),Size=UDim2.new(1,-16,0,32),BackgroundColor3=self.Theme.Surface,TextColor3=self.Theme.Text,Font=Enum.Font.Gotham,TextSize=12},f); corner(b,6)
            local index=0
            b.MouseButton1Click:Connect(function() if #options==0 then return end; index=index%#options+1; b.Text=text..": "..tostring(options[index]).."  ▾"; if callback then pcall(callback,options[index]) end end)
            return b
        end
        return section
    end

    function self:Tab(name) return self._makeTab(name) end
    function self:Notify(titleText, message, duration)
        local n=create("Frame",{AnchorPoint=Vector2.new(1,0),Position=UDim2.new(1,320,0,18),Size=UDim2.fromOffset(290,74),BackgroundColor3=self.Theme.Panel,BorderSizePixel=0},gui)
        corner(n,9); stroke(n,self.Theme.Accent)
        local t=label(n,titleText,14,self.Theme.Text,Enum.Font.GothamBold); t.Position=UDim2.fromOffset(12,8); t.Size=UDim2.new(1,-24,0,22)
        local b=label(n,message,12,self.Theme.Muted); b.Position=UDim2.fromOffset(12,32); b.Size=UDim2.new(1,-24,0,32); b.TextWrapped=true
        tween(n,.2,{Position=UDim2.new(1,-18,0,18)})
        task.delay(duration or 3,function() if n.Parent then tween(n,.2,{Position=UDim2.new(1,320,0,18)}); task.wait(.22); n:Destroy() end end)
    end
    function self:Minimize() main.Visible=false; reopen.Visible=true end
    function self:Show() main.Visible=true; reopen.Visible=false end
    function self:SetAccent(color)
        self.Theme.Accent=color
        for _,obj in ipairs(gui:GetDescendants()) do
            if obj:IsA("ScrollingFrame") then obj.ScrollBarImageColor3=color end
        end
        reopen.BackgroundColor3=color
    end
    function self:Destroy() if self.Gui then self.Gui:Destroy() end; self.Destroyed=true end
    return self
end

return AsterUI
