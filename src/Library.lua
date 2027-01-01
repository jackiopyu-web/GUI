-- AsterUI v2 - modern Roblox Studio UI library
-- Run from a LocalScript. Built only with native Roblox UI instances.

local AsterUI = {}
AsterUI.__index = AsterUI

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer

local BASE = {
    Background = Color3.fromRGB(13, 15, 23),
    Panel = Color3.fromRGB(19, 22, 32),
    Surface = Color3.fromRGB(27, 31, 44),
    Surface2 = Color3.fromRGB(35, 40, 56),
    Text = Color3.fromRGB(245, 246, 255),
    Muted = Color3.fromRGB(151, 159, 181),
    Accent = Color3.fromRGB(139, 92, 246),
    Accent2 = Color3.fromRGB(92, 111, 255),
    Stroke = Color3.fromRGB(54, 61, 82),
}

local function make(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do object[key] = value end
    object.Parent = parent
    return object
end

local function round(parent, radius)
    make("UICorner", { CornerRadius = UDim.new(0, radius or 10) }, parent)
end

local function outline(parent, color, transparency)
    make("UIStroke", {
        Color = color or BASE.Stroke,
        Transparency = transparency == nil and 0.35 or transparency,
        Thickness = 1,
    }, parent)
end

local function animate(object, duration, properties)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        properties
    )
    animation:Play()
    return animation
end

local function textLabel(parent, value, size, color, font)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = value or "",
        TextColor3 = color or BASE.Text,
        TextSize = size or 14,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.new(1, 0, 0, 22),
    }, parent)
end

function AsterUI.new(config)
    config = config or {}
    local self = setmetatable({}, AsterUI)
    self.Theme = table.clone(BASE)
    if typeof(config.Accent) == "Color3" then
        self.Theme.Accent = config.Accent
    end
    self.Tabs = {}
    self.Destroyed = false
    self._connections = {}
    local function trackConnection(connection)
        table.insert(self._connections, connection)
        return connection
    end

    local theme = self.Theme
    local gui = make("ScreenGui", {
        Name = config.Name or "AsterUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 20,
    }, player:WaitForChild("PlayerGui"))
    self.Gui = gui

    local main = make("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(720, 470),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    self.Main = main
    round(main, 16)
    outline(main, theme.Stroke, 0.12)

    local scale = make("UIScale", { Scale = 1 }, main)
    local function updateScale()
        local camera = workspace.CurrentCamera
        if not camera then return end
        local viewport = camera.ViewportSize
        scale.Scale = math.clamp(math.min((viewport.X - 24) / 720, (viewport.Y - 70) / 470), 0.48, 1)
    end
    updateScale()
    local cameraConnection
    if workspace.CurrentCamera then
        cameraConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
    end

    -- Header
    local header = make("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundColor3 = theme.Panel,
        BorderSizePixel = 0,
    }, main)
    local headerGradient = make("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, theme.Panel),
            ColorSequenceKeypoint.new(1, theme.Surface),
        }),
        Rotation = 0,
    }, header)
    local accentLine = make("Frame", {
        Size = UDim2.new(1, 0, 0, 3),
        BackgroundColor3 = theme.Accent,
        BorderSizePixel = 0,
    }, header)
    local accentGradient = make("UIGradient", {
        Color = ColorSequence.new(theme.Accent, theme.Accent2),
        Rotation = 0,
    }, accentLine)
    local brandIcon = make("Frame", {
        Position = UDim2.fromOffset(17, 13),
        Size = UDim2.fromOffset(36, 36),
        BackgroundColor3 = theme.Accent,
        BorderSizePixel = 0,
    }, header)
    round(brandIcon, 11)
    local iconText = textLabel(brandIcon, "A", 19, Color3.new(1, 1, 1), Enum.Font.GothamBlack)
    iconText.TextXAlignment = Enum.TextXAlignment.Center
    iconText.Size = UDim2.fromScale(1, 1)

    local title = textLabel(header, config.Title or "AsterUI", 16, theme.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(63, 10)
    title.Size = UDim2.new(1, -150, 0, 23)
    local subtitle = textLabel(header, config.Subtitle or "INTERFACE FRAMEWORK", 9, theme.Muted, Enum.Font.GothamBold)
    subtitle.Position = UDim2.fromOffset(64, 33)
    subtitle.Size = UDim2.new(1, -150, 0, 15)

    local close = make("TextButton", {
        Name = "Minimize",
        Text = "—",
        TextSize = 19,
        Font = Enum.Font.GothamBold,
        TextColor3 = theme.Muted,
        BackgroundColor3 = theme.Surface,
        AutoButtonColor = false,
        Size = UDim2.fromOffset(34, 34),
        Position = UDim2.new(1, -48, 0, 14),
    }, header)
    round(close, 10)
    close.Activated:Connect(function() self:Minimize() end)

    -- Navigation and page area
    local sidebar = make("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, 62),
        Size = UDim2.new(0, 174, 1, -62),
        BackgroundColor3 = theme.Panel,
        BorderSizePixel = 0,
    }, main)
    self.Sidebar = sidebar
    local navTitle = textLabel(sidebar, "NAVIGATION", 9, theme.Muted, Enum.Font.GothamBold)
    navTitle.Position = UDim2.fromOffset(17, 14)
    navTitle.Size = UDim2.new(1, -30, 0, 18)

    local statusDot = make("Frame", {
        Name = "StatusDot",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 17, 1, -22),
        Size = UDim2.fromOffset(7, 7),
        BackgroundColor3 = Color3.fromRGB(66, 220, 150),
        BorderSizePixel = 0,
    }, sidebar)
    round(statusDot, 5)
    local statusText = textLabel(sidebar, "READY  •  ASTERUI", 9, theme.Muted, Enum.Font.GothamBold)
    statusText.Position = UDim2.new(0, 31, 1, -33)
    statusText.Size = UDim2.new(1, -42, 0, 22)

    local tabList = make("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(10, 40),
        Size = UDim2.new(1, -20, 1, -92),
    }, sidebar)
    make("UIListLayout", {
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, tabList)

    local content = make("Frame", {
        Name = "Pages",
        Position = UDim2.new(0, 174, 0, 62),
        Size = UDim2.new(1, -174, 1, -62),
        BackgroundColor3 = theme.Background,
        BorderSizePixel = 0,
    }, main)
    self.Content = content

    -- Global search scans visible UI rows across every tab.
    local searchFrame = make("Frame", {
        Name = "GlobalSearch",
        Position = UDim2.fromOffset(14, 10),
        Size = UDim2.new(1, -28, 0, 38),
        BackgroundColor3 = theme.Panel,
        BorderSizePixel = 0,
        ZIndex = 20,
    }, content)
    round(searchFrame, 10)
    outline(searchFrame, theme.Accent, 0.72)
    local searchIcon = textLabel(searchFrame, "⌕", 20, theme.Muted, Enum.Font.GothamBold)
    searchIcon.Position = UDim2.fromOffset(11, 0)
    searchIcon.Size = UDim2.fromOffset(24, 38)
    searchIcon.ZIndex = 21
    local globalSearchBox = make("TextBox", {
        Name = "SearchInput",
        Text = "",
        PlaceholderText = "Search all tabs and controls...",
        ClearTextOnFocus = false,
        Position = UDim2.fromOffset(39, 0),
        Size = UDim2.new(1, -50, 1, 0),
        BackgroundTransparency = 1,
        TextColor3 = theme.Text,
        PlaceholderColor3 = theme.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 21,
    }, searchFrame)
    self.SearchBox = globalSearchBox
    self.SearchResults = 0
    local function applyGlobalSearch()
        local query = string.lower(string.gsub(globalSearchBox.Text, "^%s*(.-)%s*$", "%1"))
        local firstMatchTab = nil
        local totalMatches = 0
        for _, tab in ipairs(self.Tabs) do
            local tabMatches = 0
            for _, child in ipairs(tab.Page:GetChildren()) do
                if child:IsA("Frame") and child.Name ~= "AsterSearch" then
                    local terms = {}
                    for _, descendant in ipairs(child:GetDescendants()) do
                        if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
                            table.insert(terms, descendant.Text)
                        end
                    end
                    local haystack = string.lower(table.concat(terms, " "))
                    local matches = query == "" or string.find(haystack, query, 1, true) ~= nil
                    child.Visible = matches
                    if matches and query ~= "" then
                        tabMatches += 1
                        totalMatches += 1
                    end
                end
            end
            if tabMatches > 0 and not firstMatchTab then
                firstMatchTab = tab
            end
        end
        self.SearchResults = totalMatches
        if query ~= "" and firstMatchTab then
            for _, tab in ipairs(self.Tabs) do
                tab.Page.Visible = tab == firstMatchTab
                tab.Button.BackgroundColor3 = tab == firstMatchTab and theme.Accent or theme.Panel
                tab.Button.TextColor3 = tab == firstMatchTab and Color3.new(1, 1, 1) or theme.Muted
            end
        elseif query == "" then
            for _, tab in ipairs(self.Tabs) do
                for _, child in ipairs(tab.Page:GetChildren()) do
                    if child:IsA("Frame") then child.Visible = true end
                end
            end
        end
    end
    globalSearchBox:GetPropertyChangedSignal("Text"):Connect(applyGlobalSearch)

    -- Dragging works with mouse and touch.
    local dragging, dragStart, startPosition
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = main.Position
        end
    end)
    trackConnection(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(
                startPosition.X.Scale, startPosition.X.Offset + delta.X,
                startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
            )
        end
    end))
    trackConnection(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    -- Floating restore button
    local restore = make("TextButton", {
        Name = "Restore",
        Text = "A",
        Visible = false,
        Size = UDim2.fromOffset(50, 50),
        Position = UDim2.new(0, 18, 0.5, -25),
        BackgroundColor3 = theme.Accent,
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 20,
        Font = Enum.Font.GothamBlack,
        AutoButtonColor = false,
    }, gui)
    round(restore, 16)
    outline(restore, theme.Accent, 0.1)
    restore.Activated:Connect(function() self:Show() end)
    self.RestoreButton = restore

    local function safeCallback(callback, ...)
        if type(callback) ~= "function" then return end
        local args = table.pack(...)
        task.spawn(function()
            local ok, err = pcall(function()
                callback(table.unpack(args, 1, args.n))
            end)
            if not ok then warn("[AsterUI callback] " .. tostring(err)) end
        end)
    end

    self._makeTab = function(tabName)
        local page = make("ScrollingFrame", {
            Name = tostring(tabName),
            Visible = false,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.fromOffset(0, 54),
            Size = UDim2.new(1, 0, 1, -54),
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = theme.Accent,
        }, content)
        make("UIPadding", {
            PaddingTop = UDim.new(0, 18),
            PaddingBottom = UDim.new(0, 18),
            PaddingLeft = UDim.new(0, 18),
            PaddingRight = UDim.new(0, 18),
        }, page)
        make("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, page)

        local tabButton = make("TextButton", {
            Text = "  " .. tostring(tabName),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextSize = 12,
            Font = Enum.Font.GothamSemibold,
            TextColor3 = theme.Muted,
            Size = UDim2.new(1, 0, 0, 39),
            BackgroundColor3 = theme.Panel,
            AutoButtonColor = false,
        }, tabList)
        round(tabButton, 9)

        local tab = { Page = page, Button = tabButton }
        table.insert(self.Tabs, tab)
        local function selectTab()
            for _, item in ipairs(self.Tabs) do
                item.Page.Visible = false
                item.Button.BackgroundColor3 = theme.Panel
                item.Button.TextColor3 = theme.Muted
            end
            page.Visible = true
            page.Position = UDim2.fromOffset(10, 0)
            animate(page, 0.2, { Position = UDim2.fromOffset(0, 0) })
            tabButton.BackgroundColor3 = theme.Accent
            tabButton.TextColor3 = Color3.new(1, 1, 1)
        end
        tabButton.Activated:Connect(selectTab)
        if #self.Tabs == 1 then selectTab() end

        local section = {}
        local function makeRow(height)
            local frame = make("Frame", {
                Size = UDim2.new(1, 0, 0, height),
                BackgroundColor3 = theme.Panel,
                BorderSizePixel = 0,
            }, page)
            round(frame, 10)
            outline(frame, theme.Stroke, 0.42)
            return frame
        end

        function section:Label(value)
            local frame = makeRow(30)
            local label = textLabel(frame, string.upper(tostring(value)), 10, theme.Muted, Enum.Font.GothamBold)
            label.Position = UDim2.fromOffset(10, 0)
            label.Size = UDim2.new(1, -20, 1, 0)
            return label
        end

        function section:Paragraph(heading, body)
            local frame = makeRow(76)
            local headingLabel = textLabel(frame, heading, 14, theme.Text, Enum.Font.GothamBold)
            headingLabel.Position = UDim2.fromOffset(13, 9)
            headingLabel.Size = UDim2.new(1, -26, 0, 22)
            local bodyLabel = textLabel(frame, body, 12, theme.Muted)
            bodyLabel.Position = UDim2.fromOffset(13, 34)
            bodyLabel.Size = UDim2.new(1, -26, 0, 32)
            bodyLabel.TextWrapped = true
            bodyLabel.TextYAlignment = Enum.TextYAlignment.Top
            return frame
        end

        function section:Button(value, callback)
            local frame = makeRow(48)
            local button = make("TextButton", {
                Text = tostring(value) .. "     ›",
                TextSize = 12,
                Font = Enum.Font.GothamSemibold,
                TextColor3 = theme.Text,
                BackgroundColor3 = theme.Surface,
                AutoButtonColor = false,
                Position = UDim2.fromOffset(7, 6),
                Size = UDim2.new(1, -14, 1, -12),
            }, frame)
            round(button, 8)
            button.MouseEnter:Connect(function() animate(button, 0.14, { BackgroundColor3 = theme.Surface2 }) end)
            button.MouseLeave:Connect(function() animate(button, 0.14, { BackgroundColor3 = theme.Surface }) end)
            button.Activated:Connect(function()
                animate(button, 0.08, { BackgroundColor3 = theme.Accent })
                safeCallback(callback)
                task.delay(0.12, function()
                    if button.Parent then animate(button, 0.16, { BackgroundColor3 = theme.Surface }) end
                end)
            end)
            return button
        end

        function section:Toggle(value, default, callback)
            local state = default == true
            local frame = makeRow(48)
            local caption = textLabel(frame, value, 12, theme.Text, Enum.Font.GothamMedium)
            caption.Position = UDim2.fromOffset(13, 0)
            caption.Size = UDim2.new(1, -82, 1, 0)
            local switch = make("TextButton", {
                Text = "",
                Size = UDim2.fromOffset(42, 23),
                Position = UDim2.new(1, -55, 0.5, -11),
                BackgroundColor3 = state and theme.Accent or theme.Surface2,
                AutoButtonColor = false,
            }, frame)
            round(switch, 12)
            local knob = make("Frame", {
                Size = UDim2.fromOffset(17, 17),
                Position = state and UDim2.new(1, -20, 0.5, -8) or UDim2.fromOffset(3, 3),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
            }, switch)
            round(knob, 9)
            local function set(nextValue)
                state = nextValue == true
                animate(switch, 0.16, { BackgroundColor3 = state and theme.Accent or theme.Surface2 })
                animate(knob, 0.16, { Position = state and UDim2.new(1, -20, 0.5, -8) or UDim2.fromOffset(3, 3) })
                safeCallback(callback, state)
            end
            switch.Activated:Connect(function() set(not state) end)
            return { Get = function() return state end, Set = function(_, nextValue) set(nextValue) end }
        end

        function section:Slider(value, minimum, maximum, default, callback)
            minimum, maximum = minimum or 0, maximum or 100
            assert(maximum > minimum, "Slider maximum must be greater than minimum")
            local current = math.clamp(default or minimum, minimum, maximum)
            local frame = makeRow(66)
            local caption = textLabel(frame, tostring(value), 12, theme.Text, Enum.Font.GothamMedium)
            caption.Position = UDim2.fromOffset(13, 5)
            caption.Size = UDim2.new(1, -85, 0, 20)
            local number = textLabel(frame, tostring(current), 11, theme.Accent, Enum.Font.GothamBold)
            number.TextXAlignment = Enum.TextXAlignment.Right
            number.Position = UDim2.new(1, -60, 0, 5)
            number.Size = UDim2.fromOffset(45, 20)
            local bar = make("TextButton", {
                Text = "",
                Position = UDim2.fromOffset(13, 39),
                Size = UDim2.new(1, -26, 0, 7),
                BackgroundColor3 = theme.Surface2,
                AutoButtonColor = false,
            }, frame)
            round(bar, 5)
            local fill = make("Frame", {
                Size = UDim2.new((current - minimum) / (maximum - minimum), 0, 1, 0),
                BackgroundColor3 = theme.Accent,
                BorderSizePixel = 0,
            }, bar)
            round(fill, 5)
            local knob = make("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new((current - minimum) / (maximum - minimum), 0, 0.5, 0),
                Size = UDim2.fromOffset(15, 15),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
            }, bar)
            round(knob, 8)
            local sliding = false
            local function setAt(x)
                local pct = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
                current = math.floor(minimum + (maximum - minimum) * pct + 0.5)
                fill.Size = UDim2.new(pct, 0, 1, 0)
                knob.Position = UDim2.new(pct, 0, 0.5, 0)
                number.Text = tostring(current)
                safeCallback(callback, current)
            end
            bar.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    sliding = true
                    setAt(input.Position.X)
                end
            end)
            trackConnection(UserInputService.InputChanged:Connect(function(input)
                if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    setAt(input.Position.X)
                end
            end))
            trackConnection(UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    sliding = false
                end
            end))
            return { Get = function() return current end }
        end

        function section:Search(placeholder)
            local frame = makeRow(48)
            frame.Name = "AsterSearch"
            local box = make("TextBox", {
                Text = "", PlaceholderText = placeholder or "Search this tab...",
                ClearTextOnFocus = false, Position = UDim2.fromOffset(9, 7),
                Size = UDim2.new(1, -18, 1, -14), BackgroundColor3 = theme.Surface,
                TextColor3 = theme.Text, PlaceholderColor3 = theme.Muted,
                Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
            }, frame)
            round(box, 8)
            make("UIPadding", { PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11) }, box)
            box:GetPropertyChangedSignal("Text"):Connect(function()
                local query = string.lower(box.Text)
                for _, child in ipairs(page:GetChildren()) do
                    if child:IsA("Frame") and child ~= frame then
                        local searchable = {}
                        for _, descendant in ipairs(child:GetDescendants()) do
                            if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
                                table.insert(searchable, descendant.Text)
                            end
                        end
                        local haystack = string.lower(table.concat(searchable, " "))
                        child.Visible = query == "" or string.find(haystack, query, 1, true) ~= nil
                    end
                end
            end)
            return box
        end
        function section:Separator()
            local holder = makeRow(12)
            holder.BackgroundTransparency = 1
            local line = make("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 2, 0.5, 0),
                Size = UDim2.new(1, -4, 0, 1),
                BackgroundColor3 = theme.Stroke,
                BorderSizePixel = 0,
            }, holder)
            return holder
        end

        function section:Progress(value, default, color)
            local current = math.clamp(tonumber(default) or 0, 0, 100)
            local frame = makeRow(58)
            local caption = textLabel(frame, tostring(value), 12, theme.Text, Enum.Font.GothamMedium)
            caption.Position = UDim2.fromOffset(13, 5)
            caption.Size = UDim2.new(1, -70, 0, 20)
            local amount = textLabel(frame, tostring(current) .. "%", 11, color or theme.Accent, Enum.Font.GothamBold)
            amount.TextXAlignment = Enum.TextXAlignment.Right
            amount.Position = UDim2.new(1, -55, 0, 5)
            amount.Size = UDim2.fromOffset(42, 20)
            local track = make("Frame", {
                Position = UDim2.fromOffset(13, 34),
                Size = UDim2.new(1, -26, 0, 8),
                BackgroundColor3 = theme.Surface2,
                BorderSizePixel = 0,
            }, frame)
            round(track, 5)
            local fill = make("Frame", {
                Size = UDim2.new(current / 100, 0, 1, 0),
                BackgroundColor3 = color or theme.Accent,
                BorderSizePixel = 0,
            }, track)
            round(fill, 5)
            return {
                Get = function() return current end,
                Set = function(_, nextValue)
                    current = math.clamp(tonumber(nextValue) or 0, 0, 100)
                    amount.Text = tostring(current) .. "%"
                    animate(fill, 0.2, { Size = UDim2.new(current / 100, 0, 1, 0) })
                end,
            }
        end

        function section:Keybind(value, defaultKey, callback)
            local currentKey = typeof(defaultKey) == "EnumItem" and defaultKey or Enum.KeyCode[ tostring(defaultKey or "RightShift") ] or Enum.KeyCode.RightShift
            local listening = false
            local frame = makeRow(48)
            local caption = textLabel(frame, tostring(value), 12, theme.Text, Enum.Font.GothamMedium)
            caption.Position = UDim2.fromOffset(13, 0)
            caption.Size = UDim2.new(1, -112, 1, 0)
            local keyButton = make("TextButton", {
                Text = currentKey.Name,
                TextSize = 10,
                Font = Enum.Font.GothamBold,
                TextColor3 = theme.Text,
                BackgroundColor3 = theme.Surface2,
                Position = UDim2.new(1, -91, 0.5, -14),
                Size = UDim2.fromOffset(78, 28),
                AutoButtonColor = false,
            }, frame)
            round(keyButton, 7)
            keyButton.Activated:Connect(function()
                listening = true
                keyButton.Text = "PRESS KEY"
                animate(keyButton, 0.12, { BackgroundColor3 = theme.Accent })
            end)
            local connection
            connection = trackConnection(UserInputService.InputBegan:Connect(function(input, processed)
                if listening then
                    if input.UserInputType == Enum.UserInputType.Keyboard then
                        currentKey = input.KeyCode
                        keyButton.Text = currentKey.Name
                        listening = false
                        animate(keyButton, 0.12, { BackgroundColor3 = theme.Surface2 })
                    end
                    return
                end
                if not processed and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == currentKey then
                    safeCallback(callback, currentKey)
                end
            end))
            return {
                Get = function() return currentKey end,
                Set = function(_, key)
                    if typeof(key) == "EnumItem" and key.EnumType == Enum.KeyCode then
                        currentKey = key
                        keyButton.Text = key.Name
                    end
                end,
                Destroy = function() if connection then connection:Disconnect() end end,
            }
        end

        function section:Input(value, placeholder, callback)
            local frame = makeRow(66)
            local caption = textLabel(frame, value, 11, theme.Muted, Enum.Font.GothamMedium)
            caption.Position = UDim2.fromOffset(13, 4)
            caption.Size = UDim2.new(1, -26, 0, 18)
            local box = make("TextBox", {
                Text = "",
                PlaceholderText = placeholder or "Enter text...",
                ClearTextOnFocus = false,
                Position = UDim2.fromOffset(10, 27),
                Size = UDim2.new(1, -20, 0, 29),
                BackgroundColor3 = theme.Surface,
                TextColor3 = theme.Text,
                PlaceholderColor3 = theme.Muted,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
            }, frame)
            round(box, 7)
            make("UIPadding", { PaddingLeft = UDim.new(0, 9), PaddingRight = UDim.new(0, 9) }, box)
            box.FocusLost:Connect(function(enterPressed)
                safeCallback(callback, box.Text, enterPressed)
            end)
            return box
        end

        function section:Dropdown(value, options, callback)
            local frame = makeRow(46)
            local button = make("TextButton", {
                Text = tostring(value) .. "     ▾",
                TextXAlignment = Enum.TextXAlignment.Left,
                TextSize = 12,
                Font = Enum.Font.GothamMedium,
                TextColor3 = theme.Text,
                BackgroundColor3 = theme.Surface,
                Position = UDim2.fromOffset(7, 6),
                Size = UDim2.new(1, -14, 0, 34),
                AutoButtonColor = false,
            }, frame)
            round(button, 7)
            local menuOpen = false
            local optionButtons = {}
            local function closeMenu()
                menuOpen = false
                frame.Size = UDim2.new(1, 0, 0, 46)
                for _, item in ipairs(optionButtons) do item:Destroy() end
                table.clear(optionButtons)
                button.Text = tostring(value) .. "     ▾"
            end
            button.Activated:Connect(function()
                if menuOpen then closeMenu(); return end
                menuOpen = true
                local list = options or {}
                frame.Size = UDim2.new(1, 0, 0, 46 + math.min(#list, 5) * 30)
                button.Text = tostring(value) .. "     ▴"
                for index, option in ipairs(list) do
                    if index <= 5 then
                        local optionButton = make("TextButton", {
                            Text = tostring(option),
                            TextSize = 11,
                            Font = Enum.Font.Gotham,
                            TextColor3 = theme.Text,
                            BackgroundColor3 = theme.Surface2,
                            Position = UDim2.fromOffset(8, 44 + (index - 1) * 30),
                            Size = UDim2.new(1, -16, 0, 26),
                            AutoButtonColor = false,
                        }, frame)
                        round(optionButton, 6)
                        optionButton.Activated:Connect(function()
                            safeCallback(callback, option)
                            closeMenu()
                        end)
                        table.insert(optionButtons, optionButton)
                    end
                end
            end)
            return button
        end

        return section
    end

    function self:Tab(name)
        return self._makeTab(name)
    end

    local activeToasts = {}
    function self:Notify(heading, message, duration, notificationType)
        duration = duration or 4
        notificationType = notificationType or "info"
        local accent = theme.Accent
        local symbols = { success = "✓", error = "×", warning = "!", info = "✦" }
        local colors = {
            success = Color3.fromRGB(58, 210, 145),
            error = Color3.fromRGB(255, 82, 112),
            warning = Color3.fromRGB(255, 181, 72),
            info = accent,
        }
        local tint = colors[notificationType] or accent
        local toast = make("Frame", {
            Name = "AsterNotification",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 360, 0, 20),
            Size = UDim2.fromOffset(320, 86),
            BackgroundColor3 = Color3.fromRGB(18, 21, 32),
            BorderSizePixel = 0,
            ClipsDescendants = true,
            ZIndex = 40,
        }, gui)
        round(toast, 13)
        outline(toast, tint, 0.08)

        local glow = make("Frame", {
            BackgroundColor3 = tint, BackgroundTransparency = 0.9,
            BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 40,
        }, toast)
        round(glow, 13)

        local icon = make("Frame", {
            Position = UDim2.fromOffset(13, 14), Size = UDim2.fromOffset(38, 38),
            BackgroundColor3 = tint, BackgroundTransparency = 0.12,
            BorderSizePixel = 0, ZIndex = 42,
        }, toast)
        round(icon, 12)
        local symbol = textLabel(icon, symbols[notificationType] or "✦", 20, Color3.new(1,1,1), Enum.Font.GothamBlack)
        symbol.TextXAlignment = Enum.TextXAlignment.Center
        symbol.Size = UDim2.fromScale(1, 1)
        symbol.ZIndex = 43

        local head = textLabel(toast, tostring(heading or "Notification"), 13, theme.Text, Enum.Font.GothamBold)
        head.Position = UDim2.fromOffset(62, 12)
        head.Size = UDim2.new(1, -76, 0, 22)
        head.ZIndex = 42
        local body = textLabel(toast, tostring(message or ""), 11, theme.Muted)
        body.Position = UDim2.fromOffset(62, 36)
        body.Size = UDim2.new(1, -76, 0, 32)
        body.TextWrapped = true
        body.TextYAlignment = Enum.TextYAlignment.Top
        body.ZIndex = 42

        local track = make("Frame", {
            Position = UDim2.new(0, 13, 1, -9), Size = UDim2.new(1, -26, 0, 3),
            BackgroundColor3 = theme.Surface2, BorderSizePixel = 0, ZIndex = 42,
        }, toast)
        round(track, 3)
        local bar = make("Frame", {
            Size = UDim2.fromScale(1, 1), BackgroundColor3 = tint,
            BorderSizePixel = 0, ZIndex = 43,
        }, track)
        round(bar, 3)

        table.insert(activeToasts, toast)
        for i, item in ipairs(activeToasts) do
            if item.Parent then animate(item, 0.22, { Position = UDim2.new(1, -18, 0, 20 + (i - 1) * 96) }) end
        end
        local scaleFx = make("UIScale", { Scale = 0.88 }, toast)
        animate(scaleFx, 0.22, { Scale = 1 })
        animate(bar, duration, { Size = UDim2.new(0, 0, 1, 0) })

        local closed = false
        local function dismiss()
            if closed then return end
            closed = true
            animate(toast, 0.18, { Position = UDim2.new(1, 360, 0, toast.Position.Y.Offset) })
            animate(scaleFx, 0.18, { Scale = 0.88 })
            task.wait(0.2)
            local index = table.find(activeToasts, toast)
            if index then table.remove(activeToasts, index) end
            if toast.Parent then toast:Destroy() end
            for i, item in ipairs(activeToasts) do
                if item.Parent then animate(item, 0.2, { Position = UDim2.new(1, -18, 0, 20 + (i - 1) * 96) }) end
            end
        end
        task.delay(duration, dismiss)
        return { Close = dismiss, Instance = toast }
    end

    function self:LoadingScreen(heading, message, duration)
        if self.Destroyed then return nil end
        duration = math.max(tonumber(duration) or 1.8, 0.3)
        local overlay = make("Frame", {
            Name = "AsterLoadingScreen", Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = theme.Background, BackgroundTransparency = 0.04,
            BorderSizePixel = 0, ZIndex = 100,
        }, gui)
        local card = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(300, 132), BackgroundColor3 = theme.Panel,
            BorderSizePixel = 0, ZIndex = 101,
        }, overlay)
        round(card, 16)
        outline(card, theme.Accent, 0.12)
        local mark = textLabel(card, "✦", 25, theme.Accent, Enum.Font.GothamBlack)
        mark.Position = UDim2.fromOffset(16, 13)
        mark.Size = UDim2.fromOffset(30, 30)
        mark.TextXAlignment = Enum.TextXAlignment.Center
        mark.ZIndex = 102
        local titleLabel = textLabel(card, tostring(heading or "Loading interface"), 15, theme.Text, Enum.Font.GothamBold)
        titleLabel.Position = UDim2.fromOffset(54, 12)
        titleLabel.Size = UDim2.new(1, -68, 0, 25)
        titleLabel.ZIndex = 102
        local detail = textLabel(card, tostring(message or "Preparing your experience..."), 11, theme.Muted)
        detail.Position = UDim2.fromOffset(18, 54)
        detail.Size = UDim2.new(1, -36, 0, 20)
        detail.ZIndex = 102
        local track = make("Frame", {
            Position = UDim2.fromOffset(18, 94), Size = UDim2.new(1, -36, 0, 6),
            BackgroundColor3 = theme.Surface2, BorderSizePixel = 0, ZIndex = 102,
        }, card)
        round(track, 4)
        local fill = make("Frame", {
            Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = theme.Accent,
            BorderSizePixel = 0, ZIndex = 103,
        }, track)
        round(fill, 4)
        local closed = false
        local function close()
            if closed then return end
            closed = true
            if overlay.Parent then
                animate(overlay, 0.22, { BackgroundTransparency = 1 })
                animate(card, 0.2, { Position = UDim2.fromScale(0.5, 0.46) })
                task.delay(0.24, function() if overlay.Parent then overlay:Destroy() end end)
            end
        end
        animate(fill, duration, { Size = UDim2.new(1, 0, 1, 0) })
        task.delay(duration, close)
        return { Close = close, Instance = overlay }
    end
    self._windowState = "visible"
    function self:Minimize()
        if self.Destroyed or self._windowState ~= "visible" then return end
        self._windowState = "minimizing"
        local targetSize = main.Size
        animate(main, 0.18, { Size = UDim2.fromOffset(0, 0) }).Completed:Once(function()
            if main.Parent and not self.Destroyed and self._windowState == "minimizing" then
                main.Visible = false
                main.Size = targetSize
                restore.Visible = true
                restore.Size = UDim2.fromOffset(0, 0)
                self._windowState = "minimized"
                animate(restore, 0.2, { Size = UDim2.fromOffset(50, 50) })
            end
        end)
    end

    function self:Show()
        if self.Destroyed or self._windowState == "visible" or self._windowState == "showing" then return end
        self._windowState = "showing"
        restore.Visible = false
        main.Visible = true
        local targetSize = main.Size
        main.Size = UDim2.fromOffset(0, 0)
        animate(main, 0.22, { Size = targetSize }).Completed:Once(function()
            if not self.Destroyed and self._windowState == "showing" then
                self._windowState = "visible"
            end
        end)
    end

    function self:Toggle()
        if main.Visible then self:Minimize() else self:Show() end
    end

    function self:SetTitle(value)
        title.Text = tostring(value or "")
    end

    function self:SetSubtitle(value)
        subtitle.Text = tostring(value or "")
    end

    function self:SetStatus(value, color)
        statusText.Text = string.upper(tostring(value or "READY"))
        if typeof(color) == "Color3" then
            statusDot.BackgroundColor3 = color
        end
    end

    function self:SetVisible(value)
        if value then self:Show() else self:Minimize() end
    end

    function self:SetAccent(color)
        if typeof(color) ~= "Color3" then return end
        theme.Accent = color
        accentLine.BackgroundColor3 = color
        accentGradient.Color = ColorSequence.new(color, theme.Accent2)
        brandIcon.BackgroundColor3 = color
        restore.BackgroundColor3 = color
        for _, tab in ipairs(self.Tabs) do
            tab.Page.ScrollBarImageColor3 = color
        end
    end

    function self:Destroy()
        if self.Destroyed then return end
        self.Destroyed = true
        if cameraConnection then cameraConnection:Disconnect() end
        for _, connection in ipairs(self._connections) do
            if connection.Connected then connection:Disconnect() end
        end
        table.clear(self._connections)
        if gui then gui:Destroy() end
    end

    return self
end

return AsterUI
