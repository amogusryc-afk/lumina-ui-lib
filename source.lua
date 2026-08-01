--!strict
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")

-- =======================================================
-- 1. ДИНАМИЧЕСКАЯ ЗАГРУЗКА ИКОНОК LUCIDE (RAW GITHUB)
-- =======================================================
local LucideIcons = {}
local fetchedSuccess, iconTable = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/StyearX/Icons/refs/heads/main/lucide/dist/Icons.lua"))()
end)

if fetchedSuccess and type(iconTable) == "table" then
    LucideIcons = iconTable
end

local MainCheatIcon = "crosshair"

local function GetIcon(iconInput: string?): string
    if not iconInput or iconInput == "" then iconInput = MainCheatIcon end
    if iconInput:sub(1, 13) == "rbxassetid://" then return iconInput end
    if iconInput:match("^%d+$") then return "rbxassetid://" .. iconInput end

    local cleanKey = iconInput:lower():gsub("^lucide%-", "")
    if LucideIcons[cleanKey] then return LucideIcons[cleanKey] end
    if LucideIcons[iconInput] then return LucideIcons[iconInput] end

    return "rbxassetid://6031097225"
end

-- =======================================================
-- 2. НАСТРОЙКИ, ТЕМЫ И ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ
-- =======================================================
local MenuName = "LUMINA.CC"

local Library = {
    Font = Enum.Font.RobotoMono,
    Accent = Color3.fromRGB(0, 185, 255),
    BGColor = Color3.fromRGB(8, 10, 14),
    SidebarColor = Color3.fromRGB(5, 7, 10),
    CardColor = Color3.fromRGB(13, 17, 24),
    CardBorder = Color3.fromRGB(24, 32, 45),
    TextColor = Color3.fromRGB(240, 245, 255),
    SubTextColor = Color3.fromRGB(110, 125, 145),
    ThemeObjects = {},
    
    Themes = {
        ["Lumina Cyan"] = Color3.fromRGB(0, 185, 255),
        ["Neon Crimson"] = Color3.fromRGB(255, 45, 85),
        ["Cyber Violet"] = Color3.fromRGB(170, 0, 255),
        ["Emerald Toxic"] = Color3.fromRGB(0, 230, 118),
        ["Sunset Gold"] = Color3.fromRGB(255, 170, 0),
        ["Midnight Silver"] = Color3.fromRGB(220, 220, 225)
    }
}

local function GetSafeParent()
    if gethui then return gethui() end
    local success, coreGui = pcall(function() return game:GetService("CoreGui") end)
    if success and coreGui then return coreGui end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function Tween(object, time, properties, style, direction)
    local info = TweenInfo.new(
        time or 0.15, 
        style or Enum.EasingStyle.Quad, 
        direction or Enum.EasingDirection.Out
    )
    local tween = TweenService:Create(object, info, properties)
    tween:Play()
    return tween
end

local function CreateGlow(parent, color, transparency, sizeOffset)
    local offset = sizeOffset or 24
    local glow = Instance.new("ImageLabel")
    glow.Name = "NeonGlow"
    glow.Size = UDim2.new(1, offset, 1, offset)
    glow.Position = UDim2.new(0, -offset/2, 0, -offset/2)
    glow.BackgroundTransparency = 1
    glow.Image = "rbxassetid://6015897869"
    glow.ImageColor3 = color or Library.Accent
    glow.ImageTransparency = transparency or 0.4
    glow.ScaleType = Enum.ScaleType.Slice
    glow.SliceCenter = Rect.new(49, 49, 151, 151)
    glow.ZIndex = (parent.ZIndex > 1) and (parent.ZIndex - 1) or 1
    glow.Parent = parent
    
    table.insert(Library.ThemeObjects, {Object = glow, Property = "ImageColor3"})
    return glow
end

local function MakeDraggable(gui, handle)
    local dragging, dragInput, dragStart, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = gui.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            Tween(gui, 0.05, {Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)})
        end
    end)
end

function Library:SetTheme(themeName: string)
    if Library.Themes[themeName] then
        Library.Accent = Library.Themes[themeName]
        for _, item in ipairs(Library.ThemeObjects) do
            if item.Object and item.Object.Parent then
                item.Object[item.Property] = Library.Accent
            end
        end
    end
end

-- =======================================================
-- 3. МЕНЕДЖЕР КОНФИГУРАЦИЙ (FS STORAGE)
-- =======================================================
Library.ConfigFolder = "LuminaConfigs"

local function InitFS()
    if makefolder and not isfolder(Library.ConfigFolder) then
        makefolder(Library.ConfigFolder)
    end
end

function Library:GetConfigs(): {string}
    InitFS()
    local configs = {}
    if listfiles then
        for _, file in ipairs(listfiles(Library.ConfigFolder)) do
            local name = file:gsub(Library.ConfigFolder .. "\\", ""):gsub(Library.ConfigFolder .. "/", ""):gsub("%.json$", "")
            table.insert(configs, name)
        end
    end
    return configs
end

function Library:SaveConfig(name: string, data: table)
    InitFS()
    if writefile then
        local path = Library.ConfigFolder .. "/" .. name .. ".json"
        writefile(path, HttpService:JSONEncode(data))
    end
end

function Library:LoadConfig(name: string): table?
    InitFS()
    if readfile and isfile then
        local path = Library.ConfigFolder .. "/" .. name .. ".json"
        if isfile(path) then
            return HttpService:JSONDecode(readfile(path))
        end
    end
    return nil
end

-- =======================================================
-- 4. WATERMARK
-- =======================================================
function Library:CreateWatermark(name)
    name = name or MenuName
    local parent = GetSafeParent()
    if parent:FindFirstChild("LuminaWatermark") then parent:FindFirstChild("LuminaWatermark"):Destroy() end

    local WatermarkGui = Instance.new("ScreenGui")
    WatermarkGui.Name = "LuminaWatermark"
    WatermarkGui.ResetOnSpawn = false
    WatermarkGui.Parent = parent

    local MainBar = Instance.new("Frame")
    MainBar.Size = UDim2.new(0, 240, 0, 28)
    MainBar.Position = UDim2.new(1, -250, 0, 15)
    MainBar.BackgroundColor3 = Library.CardColor
    MainBar.BorderSizePixel = 0
    MainBar.Parent = WatermarkGui

    Instance.new("UICorner", MainBar).CornerRadius = UDim.new(0, 6)
    local Stroke = Instance.new("UIStroke", MainBar)
    Stroke.Color = Library.CardBorder

    CreateGlow(MainBar, Library.Accent, 0.6, 20)

    local AccentLine = Instance.new("Frame")
    AccentLine.Size = UDim2.new(0, 3, 1, -8)
    AccentLine.Position = UDim2.new(0, 4, 0, 4)
    AccentLine.BackgroundColor3 = Library.Accent
    AccentLine.BorderSizePixel = 0
    AccentLine.Parent = MainBar
    table.insert(Library.ThemeObjects, {Object = AccentLine, Property = "BackgroundColor3"})

    local WmText = Instance.new("TextLabel")
    WmText.Size = UDim2.new(1, -15, 1, 0)
    WmText.Position = UDim2.new(0, 12, 0, 0)
    WmText.BackgroundTransparency = 1
    WmText.Font = Library.Font
    WmText.Text = name .. " | fps: -- | ping: --ms"
    WmText.TextColor3 = Library.TextColor
    WmText.TextSize = 11
    WmText.TextXAlignment = Enum.TextXAlignment.Left
    WmText.Parent = MainBar

    local frameCount, lastTime = 0, tick()
    RunService.RenderStepped:Connect(function()
        frameCount = frameCount + 1
        local currentTime = tick()
        if currentTime - lastTime >= 1 then
            local ping = 0
            pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
            WmText.Text = string.format("%s  |  fps: %d  |  ping: %dms", name, frameCount, ping)
            frameCount = 0
            lastTime = currentTime
        end
    end)
end

-- =======================================================
-- 5. ГЛАВНОЕ ОКНО
-- =======================================================
function Library:CreateWindow(config)
    config = config or {}
    local windowTitle = config.Name or MenuName
    local toggleKey = config.ToggleKey or Enum.KeyCode.RightShift
    
    local parent = GetSafeParent()
    if parent:FindFirstChild("LuminaGui") then parent:FindFirstChild("LuminaGui"):Destroy() end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "LuminaGui"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Parent = parent

    -- Замена Frame на CanvasGroup для плавных анимаций
    local MainFrame = Instance.new("CanvasGroup")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, 760, 0, 520)
    MainFrame.Position = UDim2.new(0.5, -380, 0.5, -260)
    MainFrame.BackgroundColor3 = Library.BGColor
    MainFrame.BorderSizePixel = 0
    MainFrame.GroupTransparency = 0
    MainFrame.Parent = ScreenGui

    Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)
    local MainStroke = Instance.new("UIStroke", MainFrame)
    MainStroke.Color = Library.CardBorder
    MainStroke.Thickness = 1.5

    CreateGlow(MainFrame, Library.Accent, 0.75, 30)

    -- Левый Сайдбар
    local Sidebar = Instance.new("Frame")
    Sidebar.Name = "Sidebar"
    Sidebar.Size = UDim2.new(0, 85, 1, 0)
    Sidebar.BackgroundColor3 = Library.SidebarColor
    Sidebar.BorderSizePixel = 0
    Sidebar.Parent = MainFrame

    Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 8)

    -- Логотип
    local LogoHolder = Instance.new("Frame")
    LogoHolder.Size = UDim2.new(0, 42, 0, 42)
    LogoHolder.Position = UDim2.new(0.5, -21, 0, 12)
    LogoHolder.BackgroundColor3 = Library.CardColor
    LogoHolder.Parent = Sidebar

    Instance.new("UICorner", LogoHolder).CornerRadius = UDim.new(0, 8)
    local LogoStroke = Instance.new("UIStroke", LogoHolder)
    LogoStroke.Color = Library.Accent
    table.insert(Library.ThemeObjects, {Object = LogoStroke, Property = "Color"})

    CreateGlow(LogoHolder, Library.Accent, 0.2, 24)

    local Logo = Instance.new("ImageLabel")
    Logo.Size = UDim2.new(0, 24, 0, 24)
    Logo.Position = UDim2.new(0.5, -12, 0.5, -12)
    Logo.BackgroundTransparency = 1
    Logo.Image = GetIcon(MainCheatIcon)
    Logo.ImageColor3 = Library.Accent
    Logo.Parent = LogoHolder
    table.insert(Library.ThemeObjects, {Object = Logo, Property = "ImageColor3"})

    local SidebarList = Instance.new("Frame")
    SidebarList.Size = UDim2.new(1, 0, 1, -75)
    SidebarList.Position = UDim2.new(0, 0, 0, 75)
    SidebarList.BackgroundTransparency = 1
    SidebarList.Parent = Sidebar

    local SidebarLayout = Instance.new("UIListLayout", SidebarList)
    SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
    SidebarLayout.Padding = UDim.new(0, 10)
    SidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

    -- TopBar
    local TopBar = Instance.new("Frame")
    TopBar.Size = UDim2.new(1, -85, 0, 55)
    TopBar.Position = UDim2.new(0, 85, 0, 0)
    TopBar.BackgroundTransparency = 1
    TopBar.Parent = MainFrame
    MakeDraggable(MainFrame, TopBar)

    local SubTabContainer = Instance.new("Frame")
    SubTabContainer.Size = UDim2.new(0, 380, 1, 0)
    SubTabContainer.Position = UDim2.new(0, 20, 0, 0)
    SubTabContainer.BackgroundTransparency = 1
    SubTabContainer.Parent = TopBar

    local TopRightFrame = Instance.new("Frame")
    TopRightFrame.Size = UDim2.new(0, 220, 1, 0)
    TopRightFrame.Position = UDim2.new(1, -230, 0, 0)
    TopRightFrame.BackgroundTransparency = 1
    TopRightFrame.Parent = TopBar

    local TitleGlow = Instance.new("TextLabel")
    TitleGlow.Size = UDim2.new(1, -80, 1, 0)
    TitleGlow.Position = UDim2.new(0, 0, 0, 0)
    TitleGlow.BackgroundTransparency = 1
    TitleGlow.Font = Library.Font
    TitleGlow.Text = windowTitle
    TitleGlow.TextColor3 = Library.Accent
    TitleGlow.TextTransparency = 0.2
    TitleGlow.TextSize = 14
    TitleGlow.TextXAlignment = Enum.TextXAlignment.Right
    TitleGlow.Parent = TopRightFrame
    table.insert(Library.ThemeObjects, {Object = TitleGlow, Property = "TextColor3"})

    local TitleText = Instance.new("TextLabel")
    TitleText.Size = UDim2.new(1, -80, 1, 0)
    TitleText.Position = UDim2.new(0, 0, 0, 0)
    TitleText.BackgroundTransparency = 1
    TitleText.Font = Library.Font
    TitleText.Text = windowTitle
    TitleText.TextColor3 = Library.TextColor
    TitleText.TextSize = 14
    TitleText.TextXAlignment = Enum.TextXAlignment.Right
    TitleText.Parent = TopRightFrame

    -- Поисковая строка
    local SearchBarFrame = Instance.new("Frame")
    SearchBarFrame.Size = UDim2.new(1, -110, 0, 34)
    SearchBarFrame.Position = UDim2.new(0, 100, 0, 58)
    SearchBarFrame.BackgroundColor3 = Library.CardColor
    SearchBarFrame.Parent = MainFrame
    Instance.new("UICorner", SearchBarFrame).CornerRadius = UDim.new(0, 6)
    local SearchStroke = Instance.new("UIStroke", SearchBarFrame)
    SearchStroke.Color = Library.CardBorder

    local SearchIcon = Instance.new("ImageLabel")
    SearchIcon.Size = UDim2.new(0, 14, 0, 14)
    SearchIcon.Position = UDim2.new(0, 12, 0.5, -7)
    SearchIcon.BackgroundTransparency = 1
    SearchIcon.Image = GetIcon("search")
    SearchIcon.ImageColor3 = Library.SubTextColor
    SearchIcon.Parent = SearchBarFrame

    local SearchInput = Instance.new("TextBox")
    SearchInput.Size = UDim2.new(1, -40, 1, 0)
    SearchInput.Position = UDim2.new(0, 34, 0, 0)
    SearchInput.BackgroundTransparency = 1
    SearchInput.Font = Library.Font
    SearchInput.PlaceholderText = "Search features..."
    SearchInput.PlaceholderColor3 = Library.SubTextColor
    SearchInput.Text = ""
    SearchInput.TextColor3 = Library.TextColor
    SearchInput.TextSize = 11
    SearchInput.TextXAlignment = Enum.TextXAlignment.Left
    SearchInput.Parent = SearchBarFrame

    local PageContainer = Instance.new("Frame")
    PageContainer.Name = "PageContainer"
    PageContainer.Size = UDim2.new(1, -120, 1, -110)
    PageContainer.Position = UDim2.new(0, 100, 0, 100)
    PageContainer.BackgroundTransparency = 1
    PageContainer.Parent = MainFrame

    local SearchRegistry = {}
    
    SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
        local query = SearchInput.Text:lower():gsub("^%s*(.-)%s*$", "%1")
        Tween(SearchStroke, 0.15, {Color = query ~= "" and Library.Accent or Library.CardBorder})

        if query == "" then
            for _, item in ipairs(SearchRegistry) do
                item.Element.Visible = true
                item.Section.Visible = true
            end
        else
            local matchedSections = {}
            for _, item in ipairs(SearchRegistry) do
                local match = item.Name:lower():find(query, 1, true) ~= nil or item.SectionName:lower():find(query, 1, true) ~= nil
                item.Element.Visible = match
                if match then
                    matchedSections[item.Section] = true
                end
            end
            for _, item in ipairs(SearchRegistry) do
                item.Section.Visible = (matchedSections[item.Section] == true)
            end
        end
    end)

    -- =======================================================
    -- АНИМАЦИИ И КЛАВИША ОТКРЫТИЯ/ЗАКРЫТИЯ
    -- =======================================================
    local WindowObj = { 
        Tabs = {}, 
        ActiveTab = nil, 
        IsOpen = true, 
        ToggleKey = toggleKey,
        IsAnimating = false 
    }

    function WindowObj:Toggle()
        if WindowObj.IsAnimating then return end
        WindowObj.IsAnimating = true
        WindowObj.IsOpen = not WindowObj.IsOpen

        if WindowObj.IsOpen then
            MainFrame.Visible = true
            MainFrame.Position = UDim2.new(0.5, -380, 0.5, -240)
            Tween(MainFrame, 0.3, {
                GroupTransparency = 0,
                Position = UDim2.new(0.5, -380, 0.5, -260)
            }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
            task.wait(0.3)
        else
            Tween(MainFrame, 0.25, {
                GroupTransparency = 1,
                Position = UDim2.new(0.5, -380, 0.5, -240)
            }, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
            task.wait(0.25)
            MainFrame.Visible = false
        end
        WindowObj.IsAnimating = false
    end

    function WindowObj:SetToggleKey(newKey: Enum.KeyCode)
        WindowObj.ToggleKey = newKey
    end

    UserInputService.InputBegan:Connect(function(input, gpe)
        if not gpe and input.KeyCode == WindowObj.ToggleKey then
            WindowObj:Toggle()
        end
    end)

    function WindowObj:CreateTab(tabConfig)
        tabConfig = typeof(tabConfig) == "table" and tabConfig or { Name = tabConfig }
        local tabName = tabConfig.Name or "Tab"
        local iconId = GetIcon(tabConfig.Icon)

        local SideBtn = Instance.new("TextButton")
        SideBtn.Size = UDim2.new(1, 0, 0, 52)
        SideBtn.BackgroundTransparency = 1
        SideBtn.Text = ""
        SideBtn.Parent = SidebarList

        local ActiveIndicator = Instance.new("Frame")
        ActiveIndicator.Size = UDim2.new(0, 3, 0, 24)
        ActiveIndicator.Position = UDim2.new(0, 0, 0.5, -12)
        ActiveIndicator.BackgroundColor3 = Library.Accent
        ActiveIndicator.BackgroundTransparency = 1
        ActiveIndicator.Parent = SideBtn
        table.insert(Library.ThemeObjects, {Object = ActiveIndicator, Property = "BackgroundColor3"})

        local IndGlow = CreateGlow(ActiveIndicator, Library.Accent, 0.1, 16)
        IndGlow.ImageTransparency = 1

        local Icon = Instance.new("ImageLabel")
        Icon.Size = UDim2.new(0, 20, 0, 20)
        Icon.Position = UDim2.new(0.5, -10, 0, 8)
        Icon.BackgroundTransparency = 1
        Icon.Image = iconId
        Icon.ImageColor3 = Library.SubTextColor
        Icon.Parent = SideBtn

        local Title = Instance.new("TextLabel")
        Title.Size = UDim2.new(1, 0, 0, 14)
        Title.Position = UDim2.new(0, 0, 0, 32)
        Title.BackgroundTransparency = 1
        Title.Font = Library.Font
        Title.Text = tabName
        Title.TextColor3 = Library.SubTextColor
        Title.TextSize = 10
        Title.Parent = SideBtn

        local SubTabNavHolder = Instance.new("Frame")
        SubTabNavHolder.Size = UDim2.new(1, 0, 1, 0)
        SubTabNavHolder.BackgroundTransparency = 1
        SubTabNavHolder.Visible = false
        SubTabNavHolder.Parent = SubTabContainer

        local SubNavLayout = Instance.new("UIListLayout", SubTabNavHolder)
        SubNavLayout.FillDirection = Enum.FillDirection.Horizontal
        SubNavLayout.SortOrder = Enum.SortOrder.LayoutOrder
        SubNavLayout.Padding = UDim.new(0, 20)
        SubNavLayout.VerticalAlignment = Enum.VerticalAlignment.Center

        local TabObj = { SubTabs = {}, SubNav = SubTabNavHolder, ActiveSubTab = nil }

        local function SelectTab()
            if WindowObj.ActiveTab == TabObj then return end

            for _, t in pairs(WindowObj.Tabs) do
                t.SubNav.Visible = false
                Tween(t.SideBtn.Icon, 0.15, {ImageColor3 = Library.SubTextColor})
                Tween(t.SideBtn.Title, 0.15, {TextColor3 = Library.SubTextColor})
                Tween(t.SideBtn.Indicator, 0.15, {BackgroundTransparency = 1})
                Tween(t.SideBtn.IndGlow, 0.15, {ImageTransparency = 1})
                for _, st in pairs(t.SubTabs) do
                    st.Page.Visible = false
                end
            end

            WindowObj.ActiveTab = TabObj
            SubTabNavHolder.Visible = true

            Tween(Icon, 0.15, {ImageColor3 = Library.Accent})
            Tween(Title, 0.15, {TextColor3 = Library.TextColor})
            Tween(ActiveIndicator, 0.15, {BackgroundTransparency = 0})
            Tween(IndGlow, 0.15, {ImageTransparency = 0.2})

            if TabObj.ActiveSubTab then
                TabObj.ActiveSubTab.Select()
            elseif #TabObj.SubTabs > 0 then
                TabObj.SubTabs[1].Select()
            end
        end

        SideBtn.MouseButton1Click:Connect(SelectTab)
        TabObj.SideBtn = {Icon = Icon, Title = Title, Indicator = ActiveIndicator, IndGlow = IndGlow}
        table.insert(WindowObj.Tabs, TabObj)

        function TabObj:CreateSubTab(subName)
            local SubBtn = Instance.new("TextButton")
            SubBtn.Size = UDim2.new(0, 0, 1, 0)
            SubBtn.AutomaticSize = Enum.AutomaticSize.X
            SubBtn.BackgroundTransparency = 1
            SubBtn.Font = Library.Font
            SubBtn.Text = subName
            SubBtn.TextColor3 = Library.SubTextColor
            SubBtn.TextSize = 13
            SubBtn.Parent = SubTabNavHolder

            local SubIndicator = Instance.new("Frame")
            SubIndicator.Size = UDim2.new(1, 0, 0, 2)
            SubIndicator.Position = UDim2.new(0, 0, 1, -2)
            SubIndicator.BackgroundColor3 = Library.Accent
            SubIndicator.BackgroundTransparency = 1
            SubIndicator.Parent = SubBtn
            table.insert(Library.ThemeObjects, {Object = SubIndicator, Property = "BackgroundColor3"})

            local SubGlow = CreateGlow(SubIndicator, Library.Accent, 0.1, 12)
            SubGlow.ImageTransparency = 1

            local SubPage = Instance.new("CanvasGroup")
            SubPage.Name = subName .. "_Page"
            SubPage.Size = UDim2.new(1, 0, 1, 0)
            SubPage.BackgroundTransparency = 1
            SubPage.GroupTransparency = 1
            SubPage.Visible = false
            SubPage.Parent = PageContainer

            local LeftColumn = Instance.new("ScrollingFrame")
            LeftColumn.Size = UDim2.new(0.49, 0, 1, 0)
            LeftColumn.BackgroundTransparency = 1
            LeftColumn.ScrollBarThickness = 0
            LeftColumn.Parent = SubPage
            Instance.new("UIListLayout", LeftColumn).Padding = UDim.new(0, 10)

            local RightColumn = Instance.new("ScrollingFrame")
            RightColumn.Size = UDim2.new(0.49, 0, 1, 0)
            RightColumn.Position = UDim2.new(0.51, 0, 0, 0)
            RightColumn.BackgroundTransparency = 1
            RightColumn.ScrollBarThickness = 0
            RightColumn.Parent = SubPage
            Instance.new("UIListLayout", RightColumn).Padding = UDim.new(0, 10)

            local SubTabObj = { Page = SubPage, Left = LeftColumn, Right = RightColumn }

            function SubTabObj.Select()
                for _, st in pairs(TabObj.SubTabs) do
                    Tween(st.Btn, 0.15, {TextColor3 = Library.SubTextColor})
                    Tween(st.Indicator, 0.15, {BackgroundTransparency = 1})
                    Tween(st.SubGlow, 0.15, {ImageTransparency = 1})
                    st.Page.Visible = false
                    st.Page.GroupTransparency = 1
                end

                SubPage.Position = UDim2.new(0, 0, 0, 12)
                SubPage.Visible = true
                TabObj.ActiveSubTab = SubTabObj

                Tween(SubBtn, 0.15, {TextColor3 = Library.TextColor})
                Tween(SubIndicator, 0.15, {BackgroundTransparency = 0})
                Tween(SubGlow, 0.15, {ImageTransparency = 0.2})
                
                Tween(SubPage, 0.25, {GroupTransparency = 0, Position = UDim2.new(0, 0, 0, 0)}, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
            end

            SubBtn.MouseButton1Click:Connect(SubTabObj.Select)
            SubTabObj.Btn = SubBtn
            SubTabObj.Indicator = SubIndicator
            SubTabObj.SubGlow = SubGlow

            table.insert(TabObj.SubTabs, SubTabObj)

            if #WindowObj.Tabs == 1 and #TabObj.SubTabs == 1 then
                SelectTab()
                SubTabObj.Select()
            end

            function SubTabObj:CreateSection(secName, side)
                local targetCol = (side and side:lower() == "right") and RightColumn or LeftColumn

                local SectionCard = Instance.new("Frame")
                SectionCard.Name = secName .. "_Section"
                SectionCard.Size = UDim2.new(1, 0, 0, 40)
                SectionCard.BackgroundColor3 = Library.CardColor
                SectionCard.Parent = targetCol

                Instance.new("UICorner", SectionCard).CornerRadius = UDim.new(0, 6)
                local CardStroke = Instance.new("UIStroke", SectionCard)
                CardStroke.Color = Library.CardBorder

                local SecTitle = Instance.new("TextLabel")
                SecTitle.Size = UDim2.new(1, -20, 0, 22)
                SecTitle.Position = UDim2.new(0, 12, 0, 5)
                SecTitle.BackgroundTransparency = 1
                SecTitle.Font = Library.Font
                SecTitle.Text = secName
                SecTitle.TextColor3 = Library.TextColor
                SecTitle.TextSize = 12
                SecTitle.TextXAlignment = Enum.TextXAlignment.Left
                SecTitle.Parent = SectionCard

                local HeaderLine = Instance.new("Frame")
                HeaderLine.Size = UDim2.new(1, -24, 0, 2)
                HeaderLine.Position = UDim2.new(0, 12, 0, 28)
                HeaderLine.BackgroundColor3 = Library.Accent
                HeaderLine.BorderSizePixel = 0
                HeaderLine.Parent = SectionCard
                table.insert(Library.ThemeObjects, {Object = HeaderLine, Property = "BackgroundColor3"})
                CreateGlow(HeaderLine, Library.Accent, 0.4, 10)

                local Container = Instance.new("Frame")
                Container.Size = UDim2.new(1, -24, 0, 0)
                Container.Position = UDim2.new(0, 12, 0, 38)
                Container.BackgroundTransparency = 1
                Container.Parent = SectionCard

                local ContainerLayout = Instance.new("UIListLayout", Container)
                ContainerLayout.SortOrder = Enum.SortOrder.LayoutOrder
                ContainerLayout.Padding = UDim.new(0, 10)

                ContainerLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    SectionCard.Size = UDim2.new(1, 0, 0, ContainerLayout.AbsoluteContentSize.Y + 48)
                end)

                local SecObj = {}

                -- TOGGLE
                function SecObj:AddToggle(togConfig)
                    togConfig = togConfig or {}
                    local name = togConfig.Name or "Toggle"
                    local state = togConfig.Default or false
                    local callback = togConfig.Callback or function() end

                    local TogFrame = Instance.new("Frame")
                    TogFrame.Size = UDim2.new(1, 0, 0, 22)
                    TogFrame.BackgroundTransparency = 1
                    TogFrame.Parent = Container

                    local TogText = Instance.new("TextLabel")
                    TogText.Size = UDim2.new(1, -30, 1, 0)
                    TogText.BackgroundTransparency = 1
                    TogText.Font = Library.Font
                    TogText.Text = name
                    TogText.TextColor3 = Library.SubTextColor
                    TogText.TextSize = 11
                    TogText.TextXAlignment = Enum.TextXAlignment.Left
                    TogText.Parent = TogFrame

                    local CheckBox = Instance.new("Frame")
                    CheckBox.Size = UDim2.new(0, 16, 0, 16)
                    CheckBox.Position = UDim2.new(1, -16, 0.5, -8)
                    CheckBox.BackgroundColor3 = state and Library.Accent or Library.CardColor
                    CheckBox.Parent = TogFrame

                    Instance.new("UICorner", CheckBox).CornerRadius = UDim.new(0, 4)
                    local CheckStroke = Instance.new("UIStroke", CheckBox)
                    CheckStroke.Color = state and Library.Accent or Library.CardBorder

                    local ToggleGlow = CreateGlow(CheckBox, Library.Accent, 0.3, 14)
                    ToggleGlow.ImageTransparency = state and 0.3 or 1

                    local Clickable = Instance.new("TextButton")
                    Clickable.Size = UDim2.new(1, 0, 1, 0)
                    Clickable.BackgroundTransparency = 1
                    Clickable.Text = ""
                    Clickable.Parent = TogFrame

                    local function UpdateToggle()
                        if state then
                            Tween(CheckBox, 0.15, {BackgroundColor3 = Library.Accent})
                            Tween(CheckStroke, 0.15, {Color = Library.Accent})
                            Tween(TogText, 0.15, {TextColor3 = Library.TextColor})
                            Tween(ToggleGlow, 0.15, {ImageTransparency = 0.3})
                        else
                            Tween(CheckBox, 0.15, {BackgroundColor3 = Library.CardColor})
                            Tween(CheckStroke, 0.15, {Color = Library.CardBorder})
                            Tween(TogText, 0.15, {TextColor3 = Library.SubTextColor})
                            Tween(ToggleGlow, 0.15, {ImageTransparency = 1})
                        end
                    end

                    Clickable.MouseButton1Click:Connect(function()
                        state = not state
                        UpdateToggle()
                        callback(state)
                    end)
                    UpdateToggle()

                    table.insert(SearchRegistry, { Element = TogFrame, Section = SectionCard, Name = name, SectionName = secName })
                end

                -- SLIDER
                function SecObj:AddSlider(slidConfig)
                    slidConfig = slidConfig or {}
                    local name = slidConfig.Name or "Slider"
                    local min = slidConfig.Min or 0
                    local max = slidConfig.Max or 100
                    local default = math.clamp(slidConfig.Default or min, min, max)
                    local suffix = slidConfig.Suffix or ""
                    local callback = slidConfig.Callback or function() end

                    local SlidFrame = Instance.new("Frame")
                    SlidFrame.Size = UDim2.new(1, 0, 0, 40)
                    SlidFrame.BackgroundTransparency = 1
                    SlidFrame.Parent = Container

                    local SlidText = Instance.new("TextLabel")
                    SlidText.Size = UDim2.new(0.6, 0, 0, 18)
                    SlidText.BackgroundTransparency = 1
                    SlidText.Font = Library.Font
                    SlidText.Text = name
                    SlidText.TextColor3 = Library.SubTextColor
                    SlidText.TextSize = 11
                    SlidText.TextXAlignment = Enum.TextXAlignment.Left
                    SlidText.Parent = SlidFrame

                    local ValBadge = Instance.new("Frame")
                    ValBadge.Size = UDim2.new(0, 60, 0, 18)
                    ValBadge.Position = UDim2.new(1, -60, 0, 0)
                    ValBadge.BackgroundColor3 = Color3.fromRGB(10, 13, 18)
                    ValBadge.Parent = SlidFrame

                    Instance.new("UICorner", ValBadge).CornerRadius = UDim.new(0, 4)
                    local BadgeStroke = Instance.new("UIStroke", ValBadge)
                    BadgeStroke.Color = Library.CardBorder

                    local ValText = Instance.new("TextLabel")
                    ValText.Size = UDim2.new(1, 0, 1, 0)
                    ValText.BackgroundTransparency = 1
                    ValText.Font = Library.Font
                    ValText.Text = tostring(default) .. (suffix ~= "" and (" " .. suffix) or "")
                    ValText.TextColor3 = Library.TextColor
                    ValText.TextSize = 10
                    ValText.Parent = ValBadge

                    local BarBG = Instance.new("Frame")
                    BarBG.Size = UDim2.new(1, 0, 0, 6)
                    BarBG.Position = UDim2.new(0, 0, 1, -8)
                    BarBG.BackgroundColor3 = Color3.fromRGB(16, 21, 28)
                    BarBG.BorderSizePixel = 0
                    BarBG.Parent = SlidFrame

                    Instance.new("UICorner", BarBG).CornerRadius = UDim.new(0, 3)

                    local Fill = Instance.new("Frame")
                    Fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
                    Fill.BackgroundColor3 = Library.Accent
                    Fill.BorderSizePixel = 0
                    Fill.Parent = BarBG
                    table.insert(Library.ThemeObjects, {Object = Fill, Property = "BackgroundColor3"})

                    Instance.new("UICorner", Fill).CornerRadius = UDim.new(0, 3)
                    CreateGlow(Fill, Library.Accent, 0.3, 12)

                    local Knob = Instance.new("Frame")
                    Knob.Size = UDim2.new(0, 12, 0, 12)
                    Knob.AnchorPoint = Vector2.new(0.5, 0.5)
                    Knob.Position = UDim2.new(1, 0, 0.5, 0)
                    Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    Knob.Parent = Fill

                    Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)
                    local KnobStroke = Instance.new("UIStroke", Knob)
                    KnobStroke.Color = Library.Accent
                    KnobStroke.Thickness = 2
                    table.insert(Library.ThemeObjects, {Object = KnobStroke, Property = "Color"})
                    CreateGlow(Knob, Library.Accent, 0.2, 14)

                    local dragging = false

                    local function UpdateSlider(input)
                        local pos = math.clamp((input.Position.X - BarBG.AbsolutePosition.X) / BarBG.AbsoluteSize.X, 0, 1)
                        local val = math.floor(min + (max - min) * pos)
                        ValText.Text = tostring(val) .. (suffix ~= "" and (" " .. suffix) or "")
                        Tween(Fill, 0.05, {Size = UDim2.new(pos, 0, 1, 0)})
                        callback(val)
                    end

                    BarBG.InputBegan:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 then
                            dragging = true
                            Tween(SlidText, 0.15, {TextColor3 = Library.TextColor})
                            Tween(BadgeStroke, 0.15, {Color = Library.Accent})
                            UpdateSlider(input)
                        end
                    end)

                    UserInputService.InputEnded:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 then
                            dragging = false
                            Tween(SlidText, 0.15, {TextColor3 = Library.SubTextColor})
                            Tween(BadgeStroke, 0.15, {Color = Library.CardBorder})
                        end
                    end)

                    UserInputService.InputChanged:Connect(function(input)
                        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                            UpdateSlider(input)
                        end
                    end)

                    table.insert(SearchRegistry, { Element = SlidFrame, Section = SectionCard, Name = name, SectionName = secName })
                end

                -- KEYBIND
                function SecObj:AddKeybind(bindConfig)
                    bindConfig = bindConfig or {}
                    local name = bindConfig.Name or "Keybind"
                    local default = bindConfig.Default or Enum.KeyCode.E
                    local callback = bindConfig.Callback or function() end

                    local BindFrame = Instance.new("Frame")
                    BindFrame.Size = UDim2.new(1, 0, 0, 22)
                    BindFrame.BackgroundTransparency = 1
                    BindFrame.Parent = Container

                    local BindText = Instance.new("TextLabel")
                    BindText.Size = UDim2.new(1, -70, 1, 0)
                    BindText.BackgroundTransparency = 1
                    BindText.Font = Library.Font
                    BindText.Text = name
                    BindText.TextColor3 = Library.SubTextColor
                    BindText.TextSize = 11
                    BindText.TextXAlignment = Enum.TextXAlignment.Left
                    BindText.Parent = BindFrame

                    local KeyBadge = Instance.new("TextButton")
                    KeyBadge.Size = UDim2.new(0, 60, 0, 20)
                    KeyBadge.Position = UDim2.new(1, -60, 0.5, -10)
                    KeyBadge.BackgroundColor3 = Color3.fromRGB(10, 13, 18)
                    KeyBadge.Font = Library.Font
                    KeyBadge.Text = default.Name or "None"
                    KeyBadge.TextColor3 = Library.TextColor
                    KeyBadge.TextSize = 10
                    KeyBadge.Parent = BindFrame

                    Instance.new("UICorner", KeyBadge).CornerRadius = UDim.new(0, 4)
                    local BadgeStroke = Instance.new("UIStroke", KeyBadge)
                    BadgeStroke.Color = Library.CardBorder

                    local isBinding = false
                    local currentKey = default

                    local function FormatKey(key)
                        if typeof(key) == "EnumItem" then return key.Name end
                        return "None"
                    end

                    KeyBadge.Text = FormatKey(currentKey)

                    KeyBadge.MouseButton1Click:Connect(function()
                        if isBinding then return end
                        isBinding = true
                        KeyBadge.Text = "[ ... ]"
                        Tween(BadgeStroke, 0.15, {Color = Library.Accent})
                        Tween(BindText, 0.15, {TextColor3 = Library.TextColor})

                        local connection
                        connection = UserInputService.InputBegan:Connect(function(input)
                            if input.UserInputType == Enum.UserInputType.Keyboard then
                                if input.KeyCode ~= Enum.KeyCode.Escape then
                                    currentKey = input.KeyCode
                                end
                                KeyBadge.Text = FormatKey(currentKey)
                                Tween(BadgeStroke, 0.15, {Color = Library.CardBorder})
                                Tween(BindText, 0.15, {TextColor3 = Library.SubTextColor})
                                isBinding = false
                                connection:Disconnect()
                                callback(currentKey)
                            end
                        end)
                    end)

                    table.insert(SearchRegistry, { Element = BindFrame, Section = SectionCard, Name = name, SectionName = secName })
                end

                -- DROPDOWN (ВЫПАДАЮЩИЙ СПИСОК)
                function SecObj:AddDropdown(dropConfig)
                    dropConfig = dropConfig or {}
                    local name = dropConfig.Name or "Dropdown"
                    local options = dropConfig.Options or {}
                    local selected = dropConfig.Default or options[1] or "None"
                    local callback = dropConfig.Callback or function() end

                    local DropFrame = Instance.new("Frame")
                    DropFrame.Size = UDim2.new(1, 0, 0, 44)
                    DropFrame.BackgroundTransparency = 1
                    DropFrame.Parent = Container

                    local DropLabel = Instance.new("TextLabel")
                    DropLabel.Size = UDim2.new(1, 0, 0, 16)
                    DropLabel.BackgroundTransparency = 1
                    DropLabel.Font = Library.Font
                    DropLabel.Text = name
                    DropLabel.TextColor3 = Library.SubTextColor
                    DropLabel.TextSize = 11
                    DropLabel.TextXAlignment = Enum.TextXAlignment.Left
                    DropLabel.Parent = DropFrame

                    local DropBox = Instance.new("TextButton")
                    DropBox.Size = UDim2.new(1, 0, 0, 24)
                    DropBox.Position = UDim2.new(0, 0, 0, 20)
                    DropBox.BackgroundColor3 = Color3.fromRGB(10, 13, 18)
                    DropBox.Text = ""
                    DropBox.Parent = DropFrame

                    Instance.new("UICorner", DropBox).CornerRadius = UDim.new(0, 4)
                    local BoxStroke = Instance.new("UIStroke", DropBox)
                    BoxStroke.Color = Library.CardBorder

                    local SelectedLabel = Instance.new("TextLabel")
                    SelectedLabel.Size = UDim2.new(1, -24, 1, 0)
                    SelectedLabel.Position = UDim2.new(0, 8, 0, 0)
                    SelectedLabel.BackgroundTransparency = 1
                    SelectedLabel.Font = Library.Font
                    SelectedLabel.Text = selected
                    SelectedLabel.TextColor3 = Library.TextColor
                    SelectedLabel.TextSize = 11
                    SelectedLabel.TextXAlignment = Enum.TextXAlignment.Left
                    SelectedLabel.Parent = DropBox

                    local ArrowIcon = Instance.new("ImageLabel")
                    ArrowIcon.Size = UDim2.new(0, 12, 0, 12)
                    ArrowIcon.Position = UDim2.new(1, -18, 0.5, -6)
                    ArrowIcon.BackgroundTransparency = 1
                    ArrowIcon.Image = GetIcon("chevron-down")
                    ArrowIcon.ImageColor3 = Library.SubTextColor
                    ArrowIcon.Parent = DropBox

                    local DropContainer = Instance.new("Frame")
                    DropContainer.Size = UDim2.new(1, 0, 0, 0)
                    DropContainer.Position = UDim2.new(0, 0, 1, 4)
                    DropContainer.BackgroundColor3 = Library.CardColor
                    DropContainer.ClipsDescendants = true
                    DropContainer.Visible = false
                    DropContainer.ZIndex = 10
                    DropContainer.Parent = DropBox

                    Instance.new("UICorner", DropContainer).CornerRadius = UDim.new(0, 4)
                    local ContStroke = Instance.new("UIStroke", DropContainer)
                    ContStroke.Color = Library.CardBorder

                    local ListLayout = Instance.new("UIListLayout", DropContainer)
                    ListLayout.SortOrder = Enum.SortOrder.LayoutOrder

                    local isOpen = false
                    local DropObj = { Value = selected }

                    local function RefreshOptions(newOpts)
                        for _, c in ipairs(DropContainer:GetChildren()) do
                            if c:IsA("TextButton") then c:Destroy() end
                        end
                        options = newOpts or options
                        for _, opt in ipairs(options) do
                            local OptBtn = Instance.new("TextButton")
                            OptBtn.Size = UDim2.new(1, 0, 0, 22)
                            OptBtn.BackgroundTransparency = 1
                            OptBtn.Font = Library.Font
                            OptBtn.Text = "  " .. opt
                            OptBtn.TextColor3 = (opt == DropObj.Value) and Library.Accent or Library.SubTextColor
                            OptBtn.TextSize = 10
                            OptBtn.TextXAlignment = Enum.TextXAlignment.Left
                            OptBtn.ZIndex = 11
                            OptBtn.Parent = DropContainer

                            OptBtn.MouseButton1Click:Connect(function()
                                DropObj.Value = opt
                                SelectedLabel.Text = opt
                                isOpen = false
                                Tween(ArrowIcon, 0.15, {Rotation = 0})
                                Tween(DropContainer, 0.15, {Size = UDim2.new(1, 0, 0, 0)})
                                task.wait(0.15)
                                DropContainer.Visible = false
                                DropFrame.Size = UDim2.new(1, 0, 0, 44)
                                callback(opt)
                            end)
                        end
                    end

                    DropBox.MouseButton1Click:Connect(function()
                        isOpen = not isOpen
                        if isOpen then
                            DropContainer.Visible = true
                            local targetH = math.min(#options * 22, 110)
                            DropFrame.Size = UDim2.new(1, 0, 0, 44 + targetH + 4)
                            Tween(DropContainer, 0.15, {Size = UDim2.new(1, 0, 0, targetH)})
                            Tween(ArrowIcon, 0.15, {Rotation = 180})
                        else
                            Tween(ArrowIcon, 0.15, {Rotation = 0})
                            Tween(DropContainer, 0.15, {Size = UDim2.new(1, 0, 0, 0)})
                            task.wait(0.15)
                            DropContainer.Visible = false
                            DropFrame.Size = UDim2.new(1, 0, 0, 44)
                        end
                    end)

                    RefreshOptions(options)

                    function DropObj:Set(val)
                        DropObj.Value = val
                        SelectedLabel.Text = val
                        RefreshOptions(options)
                        callback(val)
                    end

                    function DropObj:Refresh(newOpts)
                        RefreshOptions(newOpts)
                    end

                    table.insert(SearchRegistry, { Element = DropFrame, Section = SectionCard, Name = name, SectionName = secName })
                    return DropObj
                end

                -- INPUT (ТЕКСТОВОЕ ПОЛЕ)
                function SecObj:AddInput(inputConfig)
                    inputConfig = inputConfig or {}
                    local name = inputConfig.Name or "Input"
                    local placeholder = inputConfig.Placeholder or "Type here..."
                    local callback = inputConfig.Callback or function() end

                    local InputFrame = Instance.new("Frame")
                    InputFrame.Size = UDim2.new(1, 0, 0, 44)
                    InputFrame.BackgroundTransparency = 1
                    InputFrame.Parent = Container

                    local InputLabel = Instance.new("TextLabel")
                    InputLabel.Size = UDim2.new(1, 0, 0, 16)
                    InputLabel.BackgroundTransparency = 1
                    InputLabel.Font = Library.Font
                    InputLabel.Text = name
                    InputLabel.TextColor3 = Library.SubTextColor
                    InputLabel.TextSize = 11
                    InputLabel.TextXAlignment = Enum.TextXAlignment.Left
                    InputLabel.Parent = InputFrame

                    local InputBoxFrame = Instance.new("Frame")
                    InputBoxFrame.Size = UDim2.new(1, 0, 0, 24)
                    InputBoxFrame.Position = UDim2.new(0, 0, 0, 20)
                    InputBoxFrame.BackgroundColor3 = Color3.fromRGB(10, 13, 18)
                    InputBoxFrame.Parent = InputFrame

                    Instance.new("UICorner", InputBoxFrame).CornerRadius = UDim.new(0, 4)
                    local BoxStroke = Instance.new("UIStroke", InputBoxFrame)
                    BoxStroke.Color = Library.CardBorder

                    local TextBox = Instance.new("TextBox")
                    TextBox.Size = UDim2.new(1, -12, 1, 0)
                    TextBox.Position = UDim2.new(0, 6, 0, 0)
                    TextBox.BackgroundTransparency = 1
                    TextBox.Font = Library.Font
                    TextBox.Text = ""
                    TextBox.PlaceholderText = placeholder
                    TextBox.PlaceholderColor3 = Library.SubTextColor
                    TextBox.TextColor3 = Library.TextColor
                    TextBox.TextSize = 11
                    TextBox.TextXAlignment = Enum.TextXAlignment.Left
                    TextBox.Parent = InputBoxFrame

                    local InputObj = { Value = "" }

                    TextBox.FocusLost:Connect(function()
                        InputObj.Value = TextBox.Text
                        Tween(BoxStroke, 0.15, {Color = Library.CardBorder})
                        callback(TextBox.Text)
                    end)

                    TextBox.Focused:Connect(function()
                        Tween(BoxStroke, 0.15, {Color = Library.Accent})
                    end)

                    function InputObj:Set(val)
                        TextBox.Text = val
                        InputObj.Value = val
                        callback(val)
                    end

                    table.insert(SearchRegistry, { Element = InputFrame, Section = SectionCard, Name = name, SectionName = secName })
                    return InputObj
                end

                -- BUTTON (КНОПКА)
                function SecObj:AddButton(btnConfig)
                    btnConfig = btnConfig or {}
                    local name = btnConfig.Name or "Button"
                    local callback = btnConfig.Callback or function() end

                    local BtnFrame = Instance.new("Frame")
                    BtnFrame.Size = UDim2.new(1, 0, 0, 28)
                    BtnFrame.BackgroundTransparency = 1
                    BtnFrame.Parent = Container

                    local Button = Instance.new("TextButton")
                    Button.Size = UDim2.new(1, 0, 1, 0)
                    Button.BackgroundColor3 = Color3.fromRGB(16, 21, 28)
                    Button.Font = Library.Font
                    Button.Text = name
                    Button.TextColor3 = Library.TextColor
                    Button.TextSize = 11
                    Button.Parent = BtnFrame

                    Instance.new("UICorner", Button).CornerRadius = UDim.new(0, 5)
                    local BtnStroke = Instance.new("UIStroke", Button)
                    BtnStroke.Color = Library.CardBorder

                    Button.MouseButton1Click:Connect(function()
                        Tween(BtnStroke, 0.08, {Color = Library.Accent})
                        task.wait(0.08)
                        Tween(BtnStroke, 0.15, {Color = Library.CardBorder})
                        callback()
                    end)

                    table.insert(SearchRegistry, { Element = BtnFrame, Section = SectionCard, Name = name, SectionName = secName })
                end

                return SecObj
            end

            return SubTabObj
        end

        return TabObj
    end

    return WindowObj
end

return Library
