-- AsterUI v12 standalone showcase bundle
local AsterUI = (function()
-- AsterUI v12 - Void Island component API (GUI-only)
-- GUI-only interface layer. Callbacks are supplied by the script author.

local AsterUI = {}
AsterUI.__index = AsterUI

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local DEFAULTS = {
    Background = Color3.fromRGB(9, 5, 7),
    Panel = Color3.fromRGB(20, 7, 11),
    Surface = Color3.fromRGB(30, 10, 15),
    SurfaceHover = Color3.fromRGB(48, 15, 23),
    Text = Color3.fromRGB(255, 247, 244),
    Muted = Color3.fromRGB(181, 132, 140),
    Accent = Color3.fromRGB(238, 75, 83),
    AccentAlt = Color3.fromRGB(255, 133, 125),
    Stroke = Color3.fromRGB(65, 25, 33),
    Good = Color3.fromRGB(110, 231, 160),
    Bad = Color3.fromRGB(251, 113, 133),
    Warn = Color3.fromRGB(253, 186, 116),
}

local function create(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do object[key] = value end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    create("UICorner", { CornerRadius = UDim.new(0, radius or 10) }, parent)
end

local function stroke(parent, color, transparency, thickness)
    return create("UIStroke", {
        Color = color or DEFAULTS.Stroke,
        Transparency = transparency == nil and 0.35 or transparency,
        Thickness = thickness or 1,
    }, parent)
end

local function tween(object, duration, properties)
    local animation = TweenService:Create(object,
        TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        properties)
    animation:Play()
    return animation
end

local function label(parent, value, size, color, font)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(value or ""),
        TextColor3 = color or DEFAULTS.Text,
        TextSize = size or 13,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.new(1, 0, 0, 22),
    }, parent)
end

local function safeCall(callback, ...)
    if type(callback) ~= "function" then return end
    local args = table.pack(...)
    task.spawn(function()
        local ok, err = pcall(callback, table.unpack(args, 1, args.n))
        if not ok then warn("[AsterUI] Callback error: " .. tostring(err)) end
    end)
end


local function installComponentAPI(tab)
    function tab:CreateSection(options)
        options = type(options) == "table" and options or { Name = tostring(options or "Section") }
        if options.Name and options.Name ~= "" then self:Label(options.Name) end
        return self
    end
    tab.CreateGroup = tab.CreateSection
    tab.CreateGroupbox = tab.CreateSection
    function tab:CreateLabel(options)
        options = type(options) == "table" and options or { Text = tostring(options or "") }
        return self:Label(options.Text or options.Name or "")
    end
    function tab:CreateParagraph(options)
        options = options or {}
        return self:Paragraph(options.Title or options.Name or "Information", options.Content or options.Description or "")
    end
    function tab:CreateButton(options)
        options = options or {}
        return self:Button(options.Name or options.Text or "Button", options.Callback)
    end
    function tab:CreateToggle(options)
        options = options or {}
        return self:Toggle(options.Name or options.Text or "Toggle", options.CurrentValue == true, options.Callback)
    end
    function tab:CreateSlider(options)
        options = options or {}
        local range = options.Range or { options.Min or 0, options.Max or 100 }
        return self:Slider(options.Name or options.Text or "Slider", range[1] or 0, range[2] or 100,
            options.CurrentValue or options.Default or range[1] or 0, options.Callback)
    end
    function tab:CreateDropdown(options)
        options = options or {}
        return self:Dropdown(options.Name or options.Text or "Dropdown", options.Options or {}, options.Callback)
    end
    function tab:CreateInput(options)
        options = options or {}
        return self:Input(options.Name or options.Text or "Input", options.PlaceholderText or options.Placeholder, options.Callback)
    end
    function tab:CreateKeybind(options)
        options = options or {}
        return self:Keybind(options.Name or options.Text or "Keybind", options.CurrentKeybind or options.Default or "K", options.Callback)
    end
    function tab:CreateProgress(options)
        options = options or {}
        return self:Progress(options.Name or options.Text or "Progress", options.CurrentValue or options.Value or 0, options.Color)
    end
    function tab:CreateHero(options)
        options = options or {}
        return self:Hero(options.Title or options.Name or "Featured", options.Description or options.Content or "",
            options.ActionText or "Open", options.Callback, options.Eyebrow)
    end
    function tab:CreateStats(options)
        return self:Stats(options or {})
    end
    return tab
end

function AsterUI.CreateWindow(options)
    return AsterUI.new(options or {})
end

function AsterUI.new(config)
    config = config or {}
    local self = setmetatable({}, AsterUI)
    self.Theme = table.clone(DEFAULTS)
    if typeof(config.Accent) == "Color3" then self.Theme.Accent = config.Accent end
    self.Tabs = {}
    self.Connections = {}
    self.Destroyed = false
    self.SearchResults = 0
    self._activeTab = nil
    self._windowState = "visible"

    local function connect(signal, callback)
        local connection = signal:Connect(callback)
        table.insert(self.Connections, connection)
        return connection
    end

    local player = Players.LocalPlayer
    local parent = config.Parent
    if not parent then
        assert(player, "AsterUI requires a client UI parent or LocalPlayer")
        parent = player:WaitForChild("PlayerGui")
    end

    local theme = self.Theme
    local gui = create("ScreenGui", {
        Name = config.Name or "AsterUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = config.DisplayOrder or 80,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, parent)
    self.Gui = gui

    local main = create("Frame", {
        Name = "AsterWindow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(1040, 660),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    self.Main = main
    corner(main, 22)
    stroke(main, theme.Stroke, 0.12, 1.2)

    local scale = create("UIScale", { Scale = 1 }, main)
    local function updateScale()
        local camera = workspace.CurrentCamera
        if not camera then return end
        local view = camera.ViewportSize
        scale.Scale = math.clamp(math.min((view.X - 24) / 1040, (view.Y - 40) / 660), 0.34, 1)
    end
    updateScale()
    local cameraConnection
    if workspace.CurrentCamera then
        cameraConnection = connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), updateScale)
    end

    local topGlow = create("Frame", {
        Name = "TopGlow",
        Size = UDim2.new(1, 0, 0, 3),
        BackgroundColor3 = theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 5,
    }, main)
    create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(136, 19, 43)),
            ColorSequenceKeypoint.new(0.52, theme.AccentAlt),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(136, 19, 43)),
        }),
    }, topGlow)

    local header = create("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, 76),
        BackgroundColor3 = theme.Panel,
        BorderSizePixel = 0,
    }, main)
    create("UIGradient", {
        Color = ColorSequence.new(theme.Panel, theme.Surface),
        Rotation = 0,
    }, header)

    local emblem = create("Frame", {
        Position = UDim2.fromOffset(18, 18),
        Size = UDim2.fromOffset(40, 40),
        BackgroundColor3 = theme.Accent,
        BorderSizePixel = 0,
    }, header)
    corner(emblem, 12)
    create("UIGradient", { Color = ColorSequence.new(theme.Accent, theme.AccentAlt), Rotation = 35 }, emblem)
    local emblemText = label(emblem, config.Icon or "A", 20, Color3.new(1, 1, 1), Enum.Font.GothamBlack)
    emblemText.Size = UDim2.fromScale(1, 1)
    emblemText.TextXAlignment = Enum.TextXAlignment.Center

    local title = label(header, config.Title or "AsterUI", 16, theme.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(70, 12)
    title.Size = UDim2.new(1, -190, 0, 27)
    local subtitle = label(header, string.upper(config.Subtitle or "SCRIPT INTERFACE"), 9, theme.Muted, Enum.Font.GothamBold)
    subtitle.Position = UDim2.fromOffset(71, 41)
    subtitle.Size = UDim2.new(1, -190, 0, 16)
    self._titleLabel, self._subtitleLabel = title, subtitle

    local livePill = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -70, 0.5, 0),
        Size = UDim2.fromOffset(58, 23),
        BackgroundColor3 = theme.Surface,
        BorderSizePixel = 0,
    }, header)
    corner(livePill, 8)
    local liveDot = create("Frame", {
        Position = UDim2.fromOffset(9, 9),
        Size = UDim2.fromOffset(5, 5),
        BackgroundColor3 = theme.Good,
        BorderSizePixel = 0,
    }, livePill)
    corner(liveDot, 4)
    local liveText = label(livePill, "READY", 8, theme.Muted, Enum.Font.GothamBold)
    liveText.Position = UDim2.fromOffset(19, 0)
    liveText.Size = UDim2.new(1, -21, 1, 0)
    self._statusDot, self._statusText = liveDot, liveText

    local minimize = create("TextButton", {
        Name = "Minimize",
        Text = "–",
        TextSize = 20,
        Font = Enum.Font.GothamBold,
        TextColor3 = theme.Muted,
        BackgroundColor3 = theme.Surface,
        AutoButtonColor = false,
        Size = UDim2.fromOffset(30, 30),
        Position = UDim2.new(1, -48, 0, 22),
    }, header)
    corner(minimize, 10)
    connect(minimize.Activated, function() self:Minimize() end)
    minimize.MouseEnter:Connect(function() tween(minimize, 0.12, {TextColor3 = theme.Text, BackgroundColor3 = theme.SurfaceHover}) end)
    minimize.MouseLeave:Connect(function() tween(minimize, 0.12, {TextColor3 = theme.Muted, BackgroundColor3 = theme.Surface}) end)

    local sidebar = create("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, 76),
        Size = UDim2.new(0, 76, 1, -76),
        BackgroundColor3 = theme.Panel,
        BorderSizePixel = 0,
    }, main)
    self.Sidebar = sidebar
    local navLabel = label(sidebar, "MENU", 8, theme.Muted, Enum.Font.GothamBold)
    navLabel.Position = UDim2.fromOffset(0, 13)
    navLabel.Size = UDim2.new(1, 0, 0, 18)
    navLabel.TextXAlignment = Enum.TextXAlignment.Center

    local tabList = create("ScrollingFrame", {
        Name = "TabList",
        Position = UDim2.fromOffset(10, 38),
        Size = UDim2.new(1, -20, 1, -82),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = theme.Accent,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
    }, sidebar)
    create("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder }, tabList)

    local sideFoot = create("Frame", {
        Position = UDim2.new(0, 9, 1, -40),
        Size = UDim2.new(1, -18, 0, 27),
        BackgroundColor3 = theme.Surface,
        BorderSizePixel = 0,
    }, sidebar)
    corner(sideFoot, 8)
    local footLabel = label(sideFoot, "✦", 12, theme.AccentAlt, Enum.Font.GothamBlack)
    footLabel.Size = UDim2.fromScale(1, 1)

    local content = create("Frame", {
        Name = "Content",
        Position = UDim2.new(0, 76, 0, 76),
        Size = UDim2.new(1, -76, 1, -76),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, main)
    self.Content = content

    local search = create("Frame", {
        Name = "GlobalSearch",
        Position = UDim2.fromOffset(22, 16),
        Size = UDim2.new(1, -44, 0, 42),
        BackgroundColor3 = theme.Panel,
        BorderSizePixel = 0,
        ZIndex = 10,
    }, content)
    corner(search, 12)
    stroke(search, theme.Stroke, 0.55, 1)
    local searchGlyph = label(search, "⌕", 20, theme.Muted, Enum.Font.GothamBold)
    searchGlyph.Position = UDim2.fromOffset(12, 0)
    searchGlyph.Size = UDim2.fromOffset(22, 37)
    local searchBox = create("TextBox", {
        Name = "SearchBox",
        Position = UDim2.fromOffset(44, 0),
        Size = UDim2.new(1, -56, 1, 0),
        BackgroundTransparency = 1,
        ClearTextOnFocus = false,
        Text = "",
        PlaceholderText = "Search tabs and components...",
        PlaceholderColor3 = theme.Muted,
        TextColor3 = theme.Text,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 11,
    }, search)
    self.SearchBox = searchBox

    local function selectTab(tab)
        if self.Destroyed then return end
        self._activeTab = tab
        for _, item in ipairs(self.Tabs) do
            local active = item == tab
            item.Page.Visible = active
            tween(item.Button, 0.16, {
                BackgroundColor3 = active and theme.Accent or theme.Surface,
                TextColor3 = active and Color3.new(1, 1, 1) or theme.Muted,
            })
            item.Indicator.BackgroundTransparency = active and 0 or 1
        end
        tab.Page.Position = UDim2.fromOffset(10, 0)
        tab.Page.Visible = true
        tween(tab.Page, 0.2, {Position = UDim2.fromOffset(0, 0)})
    end
    self._selectTab = selectTab

    local function applySearch()
        local query = string.lower(string.gsub(searchBox.Text, "^%s*(.-)%s*$", "%1"))
        local count, first = 0, nil
        for _, tab in ipairs(self.Tabs) do
            local tabCount = 0
            for _, row in ipairs(tab.Rows) do
                local match = query == "" or string.find(string.lower(row.SearchText or ""), query, 1, true) ~= nil
                row.Frame.Visible = match
                if match and query ~= "" then
                    count += 1
                    tabCount += 1
                end
            end
            if tabCount > 0 and not first then first = tab end
        end
        self.SearchResults = count
        if query ~= "" then
            if first then selectTab(first) end
        elseif self._activeTab then
            selectTab(self._activeTab)
        end
    end
    connect(searchBox:GetPropertyChangedSignal("Text"), applySearch)

    -- Drag the window with mouse or touch from the header.
    local dragging, dragStart, startPosition
    connect(header.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, dragStart, startPosition = true, input.Position, main.Position
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
                startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
        end
    end)
    connect(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    -- Compact Dynamic Island restore surface, inspired by the supplied VoidHub reference.
    local restore = create("TextButton", {
        Name = "RestoreIsland",
        Text = "",
        Visible = false,
        Size = UDim2.fromOffset(196, 48),
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 14),
        BackgroundColor3 = Color3.fromRGB(8, 8, 9),
        BorderSizePixel = 0,
        AutoButtonColor = false,
        ClipsDescendants = true,
        ZIndex = 80,
    }, gui)
    corner(restore, 24)
    stroke(restore, Color3.fromRGB(68, 68, 72), 0.38, 1)
    local islandLogo = create("Frame", {
        Position = UDim2.fromOffset(7, 7),
        Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = Color3.fromRGB(27, 27, 29),
        BorderSizePixel = 0,
        ZIndex = 81,
    }, restore)
    corner(islandLogo, 17)
    local islandGlyph = label(islandLogo, config.Icon or "A", 14, theme.Text, Enum.Font.GothamBlack)
    islandGlyph.Size = UDim2.fromScale(1, 1)
    islandGlyph.TextXAlignment = Enum.TextXAlignment.Center
    islandGlyph.ZIndex = 82
    local islandDot = create("Frame", {
        Position = UDim2.fromOffset(34, 8),
        Size = UDim2.fromOffset(6, 6),
        BackgroundColor3 = theme.Good,
        BorderSizePixel = 0,
        ZIndex = 83,
    }, islandLogo)
    corner(islandDot, 4)
    local islandTitle = label(restore, config.Title or "AsterUI", 11, theme.Text, Enum.Font.GothamBold)
    islandTitle.Position = UDim2.fromOffset(49, 7)
    islandTitle.Size = UDim2.new(1, -83, 0, 17)
    islandTitle.ZIndex = 82
    local islandSubtitle = label(restore, "INTERFACE MINIMIZED", 8, theme.Muted, Enum.Font.GothamMedium)
    islandSubtitle.Position = UDim2.fromOffset(49, 24)
    islandSubtitle.Size = UDim2.new(1, -83, 0, 13)
    islandSubtitle.ZIndex = 82
    local islandBars = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -13, 0.5, 0),
        Size = UDim2.fromOffset(17, 20),
        BackgroundTransparency = 1,
        ZIndex = 82,
    }, restore)
    for n = 1, 3 do
        local bar = create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, (n - 1) * 6, 0.5, 0),
            Size = UDim2.fromOffset(3, 6 + n * 3),
            BackgroundColor3 = theme.Text,
            BorderSizePixel = 0,
            ZIndex = 83,
        }, islandBars)
        corner(bar, 2)
    end
    connect(restore.Activated, function() self:Show() end)
    self.RestoreButton = restore

    function self:Tab(name)
        assert(not self.Destroyed, "AsterUI has been destroyed")
        local page = create("ScrollingFrame", {
            Name = tostring(name),
            Visible = false,
            Position = UDim2.fromOffset(0, 72),
            Size = UDim2.new(1, 0, 1, -72),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = theme.Accent,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(),
        }, content)
        create("UIPadding", {
            PaddingTop = UDim.new(0, 18), PaddingBottom = UDim.new(0, 22),
            PaddingLeft = UDim.new(0, 24), PaddingRight = UDim.new(0, 24),
        }, page)
        create("UIListLayout", { Padding = UDim.new(0, 13), SortOrder = Enum.SortOrder.LayoutOrder }, page)

        local button = create("TextButton", {
            Text = string.upper(string.sub(tostring(name), 1, 1)),
            TextXAlignment = Enum.TextXAlignment.Center,
            TextSize = 15,
            Font = Enum.Font.GothamSemibold,
            TextColor3 = theme.Muted,
            Size = UDim2.new(1, 0, 0, 46),
            BackgroundColor3 = theme.Surface,
            AutoButtonColor = false,
        }, tabList)
        corner(button, 13)
        local indicator = create("Frame", {
            Position = UDim2.new(0, 0, 0.2, 0),
            Size = UDim2.new(0, 3, 0.6, 0),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, button)
        corner(indicator, 3)

        local tab = { Name = tostring(name), Page = page, Button = button, Indicator = indicator, Rows = {} }
        table.insert(self.Tabs, tab)
        connect(button.Activated, function() selectTab(tab) end)
        if #self.Tabs == 1 then selectTab(tab) end

        local section = {}
        local function row(height, searchText)
            local frame = create("Frame", {
                Size = UDim2.new(1, 0, 0, height),
                BackgroundColor3 = theme.Panel,
                BorderSizePixel = 0,
            }, page)
            corner(frame, 12)
            stroke(frame, theme.Stroke, 0.72)
            local entry = { Frame = frame, SearchText = string.lower(tostring(searchText or "")) }
            table.insert(tab.Rows, entry)
            return frame, entry
        end

        function section:Label(text)
            local frame, entry = row(27, text)
            frame.BackgroundTransparency = 1
            local titleLabel = label(frame, string.upper(tostring(text)), 9, theme.Muted, Enum.Font.GothamBold)
            titleLabel.Position = UDim2.fromOffset(3, 0)
            titleLabel.Size = UDim2.new(1, -6, 1, 0)
            entry.SearchText = string.lower(tostring(text))
            return titleLabel
        end

        function section:Paragraph(heading, body)
            local frame, entry = row(82, tostring(heading) .. " " .. tostring(body))
            local headingLabel = label(frame, heading, 13, theme.Text, Enum.Font.GothamBold)
            headingLabel.Position = UDim2.fromOffset(14, 10)
            headingLabel.Size = UDim2.new(1, -28, 0, 22)
            local bodyLabel = label(frame, body, 11, theme.Muted)
            bodyLabel.Position = UDim2.fromOffset(14, 35)
            bodyLabel.Size = UDim2.new(1, -28, 0, 38)
            bodyLabel.TextWrapped = true
            bodyLabel.TextYAlignment = Enum.TextYAlignment.Top
            return frame
        end

        -- Large editorial hero card for dashboard-style layouts.
        function section:Hero(heading, body, actionText, callback, eyebrow)
            local frame, entry = row(158, tostring(heading) .. " " .. tostring(body))
            frame.BackgroundColor3 = Color3.fromRGB(38, 10, 17)
            frame.ClipsDescendants = true
            stroke(frame, theme.Accent, 0.48, 1)
            create("UIGradient", {
                Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(58, 13, 25)),
                    ColorSequenceKeypoint.new(0.58, Color3.fromRGB(31, 9, 15)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 7, 11)),
                }),
                Rotation = 12,
            }, frame)
            local glow = create("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 18, 0.5, 0),
                Size = UDim2.fromOffset(190, 190),
                BackgroundColor3 = theme.Accent,
                BackgroundTransparency = 0.83,
                BorderSizePixel = 0,
            }, frame)
            corner(glow, 100)
            local glowStroke = stroke(glow, theme.AccentAlt, 0.68, 1)
            glowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            local tag = label(frame, string.upper(tostring(eyebrow or "ASTERUI / FEATURED")), 9, theme.AccentAlt, Enum.Font.GothamBold)
            tag.Position = UDim2.fromOffset(20, 15)
            tag.Size = UDim2.new(1, -40, 0, 16)
            local titleLabel = label(frame, heading, 21, theme.Text, Enum.Font.GothamBlack)
            titleLabel.Position = UDim2.fromOffset(20, 38)
            titleLabel.Size = UDim2.new(1, -42, 0, 31)
            local bodyLabel = label(frame, body, 11, theme.Muted)
            bodyLabel.Position = UDim2.fromOffset(21, 73)
            bodyLabel.Size = UDim2.new(1, -48, 0, 32)
            bodyLabel.TextWrapped = true
            bodyLabel.TextYAlignment = Enum.TextYAlignment.Top
            local action = create("TextButton", {
                Text = tostring(actionText or "Explore") .. "   ›",
                Position = UDim2.fromOffset(20, 116),
                Size = UDim2.fromOffset(132, 29),
                BackgroundColor3 = theme.Accent,
                TextColor3 = Color3.new(1, 1, 1),
                TextSize = 10,
                Font = Enum.Font.GothamBold,
                AutoButtonColor = false,
            }, frame)
            corner(action, 8)
            create("UIGradient", {Color = ColorSequence.new(theme.AccentAlt, theme.Accent)}, action)
            connect(action.Activated, function() safeCall(callback) end)
            action.MouseEnter:Connect(function() tween(action, 0.12, {BackgroundColor3 = theme.AccentAlt}) end)
            action.MouseLeave:Connect(function() tween(action, 0.12, {BackgroundColor3 = theme.Accent}) end)
            entry.SearchText = string.lower(tostring(heading) .. " " .. tostring(body) .. " " .. tostring(eyebrow or ""))
            return frame
        end

        -- Compact three-column metric cards, useful for overview dashboards.
        function section:Stats(items)
            items = items or {}
            local frame, entry = row(88, "statistics metrics overview")
            frame.BackgroundTransparency = 1
            for index = 1, math.min(#items, 3) do
                local item = items[index] or {}
                local card = create("Frame", {
                    Position = UDim2.new((index - 1) / 3, index == 1 and 0 or 5, 0, 0),
                    Size = UDim2.new(1 / 3, -7, 1, 0),
                    BackgroundColor3 = theme.Panel,
                    BorderSizePixel = 0,
                }, frame)
                corner(card, 11)
                stroke(card, theme.Stroke, 0.55, 1)
                local metric = label(card, tostring(item.Value or "—"), 19, theme.Text, Enum.Font.GothamBlack)
                metric.Position = UDim2.fromOffset(12, 13)
                metric.Size = UDim2.new(1, -24, 0, 27)
                local caption = label(card, string.upper(tostring(item.Label or "STAT")), 8, theme.Muted, Enum.Font.GothamBold)
                caption.Position = UDim2.fromOffset(12, 43)
                caption.Size = UDim2.new(1, -24, 0, 14)
                if item.Detail then
                    local detail = label(card, tostring(item.Detail), 8, theme.AccentAlt, Enum.Font.GothamMedium)
                    detail.Position = UDim2.fromOffset(12, 61)
                    detail.Size = UDim2.new(1, -24, 0, 13)
                end
                entry.SearchText = entry.SearchText .. " " .. string.lower(tostring(item.Label or "") .. " " .. tostring(item.Value or ""))
            end
            return frame
        end

        function section:Separator()
            local frame = create("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = theme.Stroke, BackgroundTransparency = 0.35, BorderSizePixel = 0 }, page)
            table.insert(tab.Rows, { Frame = frame, SearchText = "" })
            return frame
        end

        function section:Button(text, callback)
            local frame, entry = row(50, text)
            local button = create("TextButton", {
                Text = tostring(text) .. "     ›",
                TextSize = 13, Font = Enum.Font.GothamSemibold,
                TextColor3 = theme.Text, BackgroundColor3 = theme.Accent,
                AutoButtonColor = false, Position = UDim2.fromOffset(7, 7),
                Size = UDim2.new(1, -14, 1, -14),
            }, frame)
            corner(button, 9)
            create("UIGradient", {Color = ColorSequence.new(theme.AccentAlt, theme.Accent), Rotation = 0}, button)
            button.MouseEnter:Connect(function() tween(button, 0.12, {BackgroundColor3 = theme.SurfaceHover}) end)
            button.MouseLeave:Connect(function() tween(button, 0.12, {BackgroundColor3 = theme.Surface}) end)
            connect(button.Activated, function()
                tween(button, 0.08, {BackgroundColor3 = theme.Accent})
                safeCall(callback)
                task.delay(0.14, function()
                    if button.Parent then tween(button, 0.16, {BackgroundColor3 = theme.Surface}) end
                end)
            end)
            entry.SearchText = string.lower(tostring(text))
            return button
        end

        function section:Toggle(text, default, callback)
            local state = default == true
            local frame, entry = row(50, text)
            local caption = label(frame, text, 12, theme.Text, Enum.Font.GothamMedium)
            caption.Position = UDim2.fromOffset(14, 0)
            caption.Size = UDim2.new(1, -90, 1, 0)
            local switch = create("TextButton", {
                Text = "", Size = UDim2.fromOffset(43, 24),
                Position = UDim2.new(1, -58, 0.5, -12),
                BackgroundColor3 = state and theme.Accent or theme.SurfaceHover,
                AutoButtonColor = false,
            }, frame)
            corner(switch, 12)
            local knob = create("Frame", {
                Size = UDim2.fromOffset(18, 18),
                Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.fromOffset(3, 3),
                BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
            }, switch)
            corner(knob, 9)
            local function set(value, fire)
                state = value == true
                tween(switch, 0.15, {BackgroundColor3 = state and theme.Accent or theme.SurfaceHover})
                tween(knob, 0.15, {Position = state and UDim2.new(1, -21, 0.5, -9) or UDim2.fromOffset(3, 3)})
                if fire ~= false then safeCall(callback, state) end
            end
            connect(switch.Activated, function() set(not state) end)
            entry.SearchText = string.lower(tostring(text))
            return { Get = function() return state end, Set = function(_, value) set(value, true) end }
        end

        function section:Slider(text, minimum, maximum, default, callback)
            minimum, maximum = minimum or 0, maximum or 100
            assert(maximum > minimum, "Slider maximum must be greater than minimum")
            local value = math.clamp(tonumber(default) or minimum, minimum, maximum)
            local frame, entry = row(68, text)
            local caption = label(frame, text, 12, theme.Text, Enum.Font.GothamMedium)
            caption.Position = UDim2.fromOffset(14, 6)
            caption.Size = UDim2.new(1, -80, 0, 20)
            local number = label(frame, tostring(value), 11, theme.AccentAlt, Enum.Font.GothamBold)
            number.Position = UDim2.new(1, -62, 0, 6)
            number.Size = UDim2.fromOffset(48, 20)
            number.TextXAlignment = Enum.TextXAlignment.Right
            local bar = create("Frame", {
                Position = UDim2.new(0, 14, 0, 43), Size = UDim2.new(1, -28, 0, 6),
                BackgroundColor3 = theme.SurfaceHover, BorderSizePixel = 0,
            }, frame)
            corner(bar, 4)
            local fill = create("Frame", {
                Size = UDim2.new((value - minimum) / (maximum - minimum), 0, 1, 0),
                BackgroundColor3 = theme.Accent, BorderSizePixel = 0,
            }, bar)
            corner(fill, 4)
            local hit = create("TextButton", {
                Text = "", BackgroundTransparency = 1,
                Position = UDim2.new(0, 0, 0, -10), Size = UDim2.new(1, 0, 0, 26),
            }, bar)
            local function setFromX(x)
                local alpha = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
                value = math.floor((minimum + (maximum - minimum) * alpha) * 100 + 0.5) / 100
                fill.Size = UDim2.new(alpha, 0, 1, 0)
                number.Text = tostring(value)
                safeCall(callback, value)
            end
            connect(hit.InputBegan, function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    setFromX(input.Position.X)
                end
            end)
            connect(UserInputService.InputChanged, function(input)
                if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                    if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then setFromX(input.Position.X) end
                end
            end)
            entry.SearchText = string.lower(tostring(text))
            return { Get = function() return value end, Set = function(_, nextValue)
                value = math.clamp(tonumber(nextValue) or minimum, minimum, maximum)
                local alpha = (value - minimum) / (maximum - minimum)
                fill.Size = UDim2.new(alpha, 0, 1, 0)
                number.Text = tostring(value)
                safeCall(callback, value)
            end }
        end

        function section:Dropdown(text, options, callback)
            local list = options or {}
            local selected = nil
            local frame, entry = row(48, text .. " " .. table.concat(list, " "))
            local button = create("TextButton", {
                Text = tostring(text) .. "     ▾",
                TextXAlignment = Enum.TextXAlignment.Left,
                TextSize = 11, Font = Enum.Font.GothamMedium, TextColor3 = theme.Text,
                BackgroundColor3 = theme.Surface, Position = UDim2.fromOffset(7, 7),
                Size = UDim2.new(1, -14, 0, 34), AutoButtonColor = false,
            }, frame)
            corner(button, 8)
            local open, optionButtons = false, {}
            local function closeMenu()
                open = false
                frame.Size = UDim2.new(1, 0, 0, 48)
                for _, item in ipairs(optionButtons) do item:Destroy() end
                table.clear(optionButtons)
                button.Text = tostring(selected or text) .. "     ▾"
            end
            connect(button.Activated, function()
                if open then closeMenu(); return end
                open = true
                local count = math.min(#list, 6)
                frame.Size = UDim2.new(1, 0, 0, 48 + count * 29)
                button.Text = tostring(selected or text) .. "     ▴"
                for index = 1, count do
                    local option = list[index]
                    local optionButton = create("TextButton", {
                        Text = tostring(option), TextSize = 12, Font = Enum.Font.Gotham,
                        TextColor3 = theme.Text, BackgroundColor3 = theme.SurfaceHover,
                        Position = UDim2.fromOffset(8, 45 + (index - 1) * 29),
                        Size = UDim2.new(1, -16, 0, 25), AutoButtonColor = false,
                    }, frame)
                    corner(optionButton, 6)
                    connect(optionButton.Activated, function()
                        selected = option
                        safeCall(callback, option)
                        closeMenu()
                    end)
                    table.insert(optionButtons, optionButton)
                end
            end)
            entry.SearchText = string.lower(tostring(text) .. " " .. table.concat(list, " "))
            return { Get = function() return selected end, Set = function(_, option)
                selected = option
                button.Text = tostring(selected or text) .. "     ▾"
                safeCall(callback, option)
            end }
        end

        function section:Input(text, placeholder, callback)
            local frame, entry = row(55, text)
            local caption = label(frame, text, 11, theme.Muted, Enum.Font.GothamMedium)
            caption.Position = UDim2.fromOffset(13, 3)
            caption.Size = UDim2.new(1, -26, 0, 17)
            local box = create("TextBox", {
                Text = "", PlaceholderText = placeholder or "Enter text...",
                PlaceholderColor3 = theme.Muted, TextColor3 = theme.Text,
                TextSize = 11, Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                BackgroundColor3 = theme.Surface,
                Position = UDim2.fromOffset(8, 23),
                Size = UDim2.new(1, -16, 0, 25),
                ClearTextOnFocus = false,
            }, frame)
            corner(box, 7)
            create("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) }, box)
            connect(box.FocusLost, function(enterPressed) safeCall(callback, box.Text, enterPressed) end)
            entry.SearchText = string.lower(tostring(text) .. " " .. tostring(placeholder or ""))
            return box
        end

        function section:Keybind(text, defaultKey, callback)
            local key = typeof(defaultKey) == "EnumItem" and defaultKey or Enum.KeyCode[tostring(defaultKey or "K")]
            local frame, entry = row(49, text)
            local caption = label(frame, text, 12, theme.Text, Enum.Font.GothamMedium)
            caption.Position = UDim2.fromOffset(13, 0)
            caption.Size = UDim2.new(1, -100, 1, 0)
            local keyButton = create("TextButton", {
                Text = key and key.Name or "NONE",
                Position = UDim2.new(1, -83, 0.5, -14),
                Size = UDim2.fromOffset(70, 28),
                BackgroundColor3 = theme.SurfaceHover, TextColor3 = theme.AccentAlt,
                TextSize = 10, Font = Enum.Font.GothamBold, AutoButtonColor = false,
            }, frame)
            corner(keyButton, 7)
            local listening = false
            connect(keyButton.Activated, function()
                listening = true
                keyButton.Text = "PRESS KEY"
                tween(keyButton, 0.12, {BackgroundColor3 = theme.Accent})
            end)
            connect(UserInputService.InputBegan, function(input, processed)
                if listening and input.UserInputType == Enum.UserInputType.Keyboard then
                    key, listening = input.KeyCode, false
                    keyButton.Text = key.Name
                    tween(keyButton, 0.12, {BackgroundColor3 = theme.SurfaceHover})
                elseif not processed and key and input.KeyCode == key then
                    safeCall(callback, key)
                end
            end)
            entry.SearchText = string.lower(tostring(text))
            return { Get = function() return key end, Set = function(_, nextKey)
                key = typeof(nextKey) == "EnumItem" and nextKey or Enum.KeyCode[tostring(nextKey)]
                keyButton.Text = key and key.Name or "NONE"
            end }
        end

        function section:Progress(text, initial, color)
            local value = math.clamp(tonumber(initial) or 0, 0, 100)
            local frame, entry = row(55, text)
            local caption = label(frame, text, 11, theme.Text, Enum.Font.GothamMedium)
            caption.Position = UDim2.fromOffset(13, 4)
            caption.Size = UDim2.new(1, -26, 0, 18)
            local track = create("Frame", {
                Position = UDim2.fromOffset(13, 31), Size = UDim2.new(1, -26, 0, 7),
                BackgroundColor3 = theme.SurfaceHover, BorderSizePixel = 0,
            }, frame)
            corner(track, 4)
            local fill = create("Frame", {
                Size = UDim2.new(value / 100, 0, 1, 0),
                BackgroundColor3 = color or theme.Accent, BorderSizePixel = 0,
            }, track)
            corner(fill, 4)
            return { Get = function() return value end, Set = function(_, nextValue)
                value = math.clamp(tonumber(nextValue) or 0, 0, 100)
                tween(fill, 0.18, {Size = UDim2.new(value / 100, 0, 1, 0)})
            end }
        end

        function section:Search(placeholder)
            searchBox.PlaceholderText = placeholder or "Search tabs and components..."
            return searchBox
        end

        return installComponentAPI(section)
    end

    function self:CreateTab(options)
        options = type(options) == "table" and options or { Name = tostring(options or "Tab") }
        return self:Tab(options.Name or options.Title or "Tab")
    end

    local activeToasts = {}
    function self:Notify(heading, message, duration, kind)
        if self.Destroyed then return nil end
        duration = math.max(tonumber(duration) or 4, 0.5)
        kind = kind or "info"
        local tint = ({success = theme.Good, error = theme.Bad, warning = theme.Warn, info = theme.Accent})[kind] or theme.Accent
        local glyph = ({success = "✓", error = "×", warning = "!", info = "✦"})[kind] or "✦"
        local toast = create("Frame", {
            Name = "AsterToast", AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 380, 0, 18),
            Size = UDim2.fromOffset(330, 88),
            BackgroundColor3 = theme.Panel, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 50,
        }, gui)
        corner(toast, 13)
        stroke(toast, tint, 0.12, 1.2)
        local accentBar = create("Frame", {Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = tint, BorderSizePixel = 0, ZIndex = 51}, toast)
        corner(accentBar, 3)
        local icon = create("Frame", {Position = UDim2.fromOffset(14, 17), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = tint, BackgroundTransparency = 0.12, BorderSizePixel = 0, ZIndex = 51}, toast)
        corner(icon, 11)
        local iconLabel = label(icon, glyph, 18, Color3.new(1,1,1), Enum.Font.GothamBlack)
        iconLabel.Size = UDim2.fromScale(1,1)
        iconLabel.TextXAlignment = Enum.TextXAlignment.Center
        iconLabel.ZIndex = 52
        local head = label(toast, heading or "Notification", 12, theme.Text, Enum.Font.GothamBold)
        head.Position = UDim2.fromOffset(62, 13)
        head.Size = UDim2.new(1, -76, 0, 21)
        head.ZIndex = 52
        local body = label(toast, message or "", 10, theme.Muted)
        body.Position = UDim2.fromOffset(62, 36)
        body.Size = UDim2.new(1, -76, 0, 32)
        body.TextWrapped = true
        body.TextYAlignment = Enum.TextYAlignment.Top
        body.ZIndex = 52
        local track = create("Frame", {Position = UDim2.new(0, 14, 1, -8), Size = UDim2.new(1, -28, 0, 2), BackgroundColor3 = theme.SurfaceHover, BorderSizePixel = 0, ZIndex = 52}, toast)
        local fill = create("Frame", {Size = UDim2.fromScale(1,1), BackgroundColor3 = tint, BorderSizePixel = 0, ZIndex = 53}, track)
        table.insert(activeToasts, toast)
        for index, item in ipairs(activeToasts) do
            if item.Parent then tween(item, 0.22, {Position = UDim2.new(1, -18, 0, 18 + (index - 1) * 98)}) end
        end
        local closed = false
        local function dismiss()
            if closed then return end
            closed = true
            tween(toast, 0.16, {Position = UDim2.new(1, 380, 0, toast.Position.Y.Offset)})
            task.delay(0.18, function()
                local index = table.find(activeToasts, toast)
                if index then table.remove(activeToasts, index) end
                if toast.Parent then toast:Destroy() end
                for i, item in ipairs(activeToasts) do
                    if item.Parent then tween(item, 0.18, {Position = UDim2.new(1, -18, 0, 18 + (i - 1) * 98)}) end
                end
            end)
        end
        tween(fill, duration, {Size = UDim2.new(0, 0, 1, 0)})
        task.delay(duration, dismiss)
        return {Close = dismiss, Instance = toast}
    end

    function self:SetTitle(value) title.Text = tostring(value or "") end
    function self:SetSubtitle(value) subtitle.Text = string.upper(tostring(value or "")) end
    function self:SetStatus(value, color)
        liveText.Text = string.upper(tostring(value or "READY"))
        if typeof(color) == "Color3" then liveDot.BackgroundColor3 = color end
    end
    function self:SetAccent(color)
        if typeof(color) ~= "Color3" then return end
        theme.Accent = color
        topGlow.BackgroundColor3 = color
        emblem.BackgroundColor3 = color
        restore.BackgroundColor3 = color
        for _, tab in ipairs(self.Tabs) do tab.Page.ScrollBarImageColor3 = color end
    end

    function self:Minimize()
        if self.Destroyed or self._windowState ~= "visible" then return end
        self._windowState = "minimizing"
        local size = main.Size
        tween(main, 0.18, {Size = UDim2.fromOffset(0, 0)}).Completed:Once(function()
            if self.Destroyed or not main.Parent then return end
            main.Visible = false
            main.Size = size
            restore.Visible = true
            restore.Size = UDim2.fromOffset(0, 0)
            self._windowState = "minimized"
            tween(restore, 0.24, {Size = UDim2.fromOffset(196, 48)})
        end)
    end
    function self:Show()
        if self.Destroyed or self._windowState == "visible" or self._windowState == "showing" then return end
        self._windowState = "showing"
        restore.Visible = false
        main.Visible = true
        local size = main.Size
        main.Size = UDim2.fromOffset(0, 0)
        tween(main, 0.22, {Size = size}).Completed:Once(function()
            if not self.Destroyed then self._windowState = "visible" end
        end)
    end
    function self:Restore() return self:Show() end
    function self:CreateNotification(options)
        options = options or {}
        return self:Notify(options.Title or options.Name or "AsterUI", options.Content or options.Message or "", options.Duration, options.Type or options.Kind)
    end
    function self:Toggle()
        if main.Visible then self:Minimize() else self:Show() end
    end
    function self:SetVisible(value) if value then self:Show() else self:Minimize() end end
    function self:Destroy()
        if self.Destroyed then return end
        self.Destroyed = true
        for _, connection in ipairs(self.Connections) do
            if connection.Connected then connection:Disconnect() end
        end
        table.clear(self.Connections)
        if gui then gui:Destroy() end
    end

    return self
end

return AsterUI
end)()

-- AsterUI v12 - Options-table API showcase
-- UI-only examples with harmless callbacks.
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
