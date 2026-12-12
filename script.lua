-- CoderScripts Hub | Prison RP (Place ID: 81223687051453)
-- UI Style: Material 3 / Material You (Dark AMOLED) with Fluid M3 Animations & Full Unload

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- Configuration & State
local Config = {
    KillAura = { Enabled = false, Range = 18, Delay = 0.15, Key = nil },
    Esp = {
        Enabled = false,
        Dealers = true,
        Guards = true,
        Prisoners = true,
        Key = nil
    },
    Movement = {
        SpeedEnabled = false,
        WalkSpeed = 32,
        SpeedKey = nil,
        JumpEnabled = false,
        JumpPower = 85,
        JumpKey = nil
    }
}

-- Material 3 Dark Theme Palette
local Theme = {
    Background = Color3.fromRGB(10, 10, 12),
    SurfaceContainer = Color3.fromRGB(22, 22, 26),
    SurfaceHigh = Color3.fromRGB(34, 34, 40),
    Primary = Color3.fromRGB(208, 188, 255),
    OnPrimary = Color3.fromRGB(56, 30, 114),
    SecondaryContainer = Color3.fromRGB(74, 68, 88),
    CloseBg = Color3.fromRGB(58, 24, 28),
    CloseHover = Color3.fromRGB(92, 32, 38),
    CloseText = Color3.fromRGB(255, 180, 171),
    TextPrimary = Color3.fromRGB(230, 225, 229),
    TextSecondary = Color3.fromRGB(147, 143, 153),
    Outline = Color3.fromRGB(73, 69, 79),
    Colors = {
        Dealer = Color3.fromRGB(255, 193, 7),
        Guard = Color3.fromRGB(66, 165, 245),
        Prisoner = Color3.fromRGB(239, 83, 80)
    }
}

-- Material 3 Motion Curves
local Motion = {
    Expressive = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    Decelerate = TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
    Accelerate = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
    Snap = TweenInfo.new(0.14, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
    TabSlide = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
}

local function PlayTween(obj, info, props)
    if not obj or not obj.Parent then return nil end
    local tween = TweenService:Create(obj, info, props)
    tween:Play()
    return tween
end

-- Cleanup existing instance
local GuiParent = (gethui and gethui()) or CoreGui
if GuiParent:FindFirstChild("CoderScripts_M3") then
    GuiParent:FindFirstChild("CoderScripts_M3"):Destroy()
end
if GuiParent:FindFirstChild("CoderScripts_ESP") then
    GuiParent:FindFirstChild("CoderScripts_ESP"):Destroy()
end

-- Create ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CoderScripts_M3"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

-- Lifecycle & Cleanup Registry
local Connections = {}
local ScriptClosed = false
local ActiveEspObjects = {}

local function TrackConnection(conn)
    table.insert(Connections, conn)
    return conn
end

local function DestroyEspEntry(model)
    local entry = ActiveEspObjects[model]
    if not entry then return end
    if entry.Highlight then entry.Highlight:Destroy() end
    if entry.Billboard then entry.Billboard:Destroy() end
    ActiveEspObjects[model] = nil
end

local function ClearAllEsp()
    for model in pairs(ActiveEspObjects) do
        DestroyEspEntry(model)
    end
end

local function RestoreMovement()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function()
            hum.WalkSpeed = 16
            hum.JumpPower = 50
        end)
    end
end

-- Keybind System State
local HoveredFeature = nil
local BindingTarget = nil
local KeybindCallbacks = {}

-- Main Window (Material 3 Card)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 520, 0, 360)
MainFrame.Position = UDim2.new(0.5, -260, 0.5, -180)
MainFrame.BackgroundColor3 = Theme.Background
MainFrame.BackgroundTransparency = 0
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainScale = Instance.new("UIScale")
MainScale.Scale = 0.92
MainScale.Parent = MainFrame

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 24)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Theme.Outline
MainStroke.Thickness = 1
MainStroke.Transparency = 0.5
MainStroke.Parent = MainFrame

-- Full Unload Function (Close Button)
local function CloseScriptCompletely()
    if ScriptClosed then return end
    ScriptClosed = true

    Config.KillAura.Enabled = false
    Config.Esp.Enabled = false
    Config.Movement.SpeedEnabled = false
    Config.Movement.JumpEnabled = false
    HoveredFeature = nil
    BindingTarget = nil
    table.clear(KeybindCallbacks)

    for _, conn in ipairs(Connections) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    table.clear(Connections)

    ClearAllEsp()
    RestoreMovement()

    local espFolder = GuiParent:FindFirstChild("CoderScripts_ESP")
    if espFolder then
        espFolder:Destroy()
    end

    PlayTween(MainScale, Motion.Accelerate, { Scale = 0.88 })
    PlayTween(MainStroke, Motion.Accelerate, { Transparency = 1 })
    local closeTween = PlayTween(MainFrame, Motion.Accelerate, {
        Position = UDim2.new(0.5, -260, 0.5, -158),
        BackgroundTransparency = 1
    })

    if closeTween then
        closeTween.Completed:Connect(function()
            if ScreenGui and ScreenGui.Parent then
                ScreenGui:Destroy()
            end
        end)
    elseif ScreenGui and ScreenGui.Parent then
        ScreenGui:Destroy()
    end
end

-- Window Open / Close Animation Controller (RightShift)
local isGuiOpen = true
local isAnimatingGui = false

local function SetGuiVisible(visible)
    if ScriptClosed or isAnimatingGui or isGuiOpen == visible then return end
    isAnimatingGui = true
    isGuiOpen = visible

    if visible then
        MainFrame.Visible = true
        MainFrame.Position = UDim2.new(0.5, -260, 0.5, -156)
        MainScale.Scale = 0.90
        MainStroke.Transparency = 1
        PlayTween(MainScale, Motion.Expressive, { Scale = 1 })
        PlayTween(MainFrame, Motion.Expressive, { Position = UDim2.new(0.5, -260, 0.5, -180) })
        local t = PlayTween(MainStroke, Motion.Decelerate, { Transparency = 0.5 })
        if t then
            t.Completed:Connect(function()
                isAnimatingGui = false
            end)
        else
            isAnimatingGui = false
        end
    else
        PlayTween(MainScale, Motion.Accelerate, { Scale = 0.92 })
        PlayTween(MainStroke, Motion.Accelerate, { Transparency = 1 })
        local t = PlayTween(MainFrame, Motion.Accelerate, { Position = UDim2.new(0.5, -260, 0.5, -162) })
        if t then
            t.Completed:Connect(function()
                if not isGuiOpen and not ScriptClosed then
                    MainFrame.Visible = false
                end
                isAnimatingGui = false
            end)
        else
            MainFrame.Visible = false
            isAnimatingGui = false
        end
    end
end

-- Initial Entrance Animation
task.defer(function()
    if ScriptClosed then return end
    MainFrame.Position = UDim2.new(0.5, -260, 0.5, -154)
    PlayTween(MainScale, Motion.Expressive, { Scale = 1 })
    PlayTween(MainFrame, Motion.Expressive, { Position = UDim2.new(0.5, -260, 0.5, -180) })
end)

-- Top App Bar
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 52)
TopBar.BackgroundTransparency = 1
TopBar.Parent = MainFrame

-- Top-Left Close Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "CloseButton"
CloseBtn.Size = UDim2.new(0, 74, 0, 30)
CloseBtn.Position = UDim2.new(0, 18, 0.5, -15)
CloseBtn.BackgroundColor3 = Theme.CloseBg
CloseBtn.Text = "Close"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.TextColor3 = Theme.CloseText
CloseBtn.AutoButtonColor = false
CloseBtn.Parent = TopBar

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(1, 0)
CloseCorner.Parent = CloseBtn

local CloseScale = Instance.new("UIScale")
CloseScale.Scale = 1
CloseScale.Parent = CloseBtn

CloseBtn.MouseEnter:Connect(function()
    PlayTween(CloseBtn, Motion.Snap, { BackgroundColor3 = Theme.CloseHover })
    PlayTween(CloseScale, Motion.Snap, { Scale = 1.04 })
end)

CloseBtn.MouseLeave:Connect(function()
    PlayTween(CloseBtn, Motion.Snap, { BackgroundColor3 = Theme.CloseBg })
    PlayTween(CloseScale, Motion.Snap, { Scale = 1.0 })
end)

CloseBtn.MouseButton1Click:Connect(function()
    PlayTween(CloseScale, Motion.Snap, { Scale = 0.94 })
    CloseScriptCompletely()
end)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Text = "CoderScripts"
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 20
TitleLabel.TextColor3 = Theme.TextPrimary
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Position = UDim2.new(0, 102, 0, 0)
TitleLabel.Size = UDim2.new(0.45, 0, 1, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Parent = TopBar

local SubTitleLabel = Instance.new("TextLabel")
SubTitleLabel.Text = "Prison RP • RightShift to Toggle"
SubTitleLabel.Font = Enum.Font.Gotham
SubTitleLabel.TextSize = 12
SubTitleLabel.TextColor3 = Theme.TextSecondary
SubTitleLabel.TextXAlignment = Enum.TextXAlignment.Right
SubTitleLabel.Position = UDim2.new(0.5, -24, 0, 0)
SubTitleLabel.Size = UDim2.new(0.5, 0, 1, 0)
SubTitleLabel.BackgroundTransparency = 1
SubTitleLabel.Parent = TopBar

-- Content Container
local PagesContainer = Instance.new("Frame")
PagesContainer.Name = "PagesContainer"
PagesContainer.Position = UDim2.new(0, 16, 0, 56)
PagesContainer.Size = UDim2.new(1, -32, 1, -132)
PagesContainer.BackgroundTransparency = 1
PagesContainer.ClipsDescendants = true
PagesContainer.Parent = MainFrame

-- Material 3 Navigation Bar (Bottom)
local NavBar = Instance.new("Frame")
NavBar.Name = "NavBar"
NavBar.Position = UDim2.new(0, 16, 1, -68)
NavBar.Size = UDim2.new(1, -32, 0, 56)
NavBar.BackgroundColor3 = Theme.SurfaceContainer
NavBar.BorderSizePixel = 0
NavBar.Parent = MainFrame

local NavCorner = Instance.new("UICorner")
NavCorner.CornerRadius = UDim.new(0, 28)
NavCorner.Parent = NavBar

local NavLayout = Instance.new("UIListLayout")
NavLayout.FillDirection = Enum.FillDirection.Horizontal
NavLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
NavLayout.VerticalAlignment = Enum.VerticalAlignment.Center
NavLayout.Padding = UDim.new(0, 12)
NavLayout.Parent = NavBar

-- UI Helper Functions
local Pages = {}
local NavButtons = {}
local NavScales = {}
local ActiveTabName = nil
local TabOrder = { "Combat", "Visuals", "Player" }

local function GetTabIndex(name)
    for idx, tab in ipairs(TabOrder) do
        if tab == name then return idx end
    end
    return 1
end

local function CreatePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name .. "Page"
    page.Size = UDim2.new(1, 0, 1, 0)
    page.Position = UDim2.new(0, 0, 0, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Theme.Primary
    page.Visible = false
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Parent = PagesContainer

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 10)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page

    Pages[name] = page
    return page
end

local function AnimateCardsEntrance(page)
    local index = 0
    for _, child in ipairs(page:GetChildren()) do
        if child:IsA("Frame") then
            index += 1
            local scale = child:FindFirstChildOfClass("UIScale")
            local targetPos = child:GetAttribute("BasePos")
            if scale and targetPos then
                scale.Scale = 0.96
                child.Position = UDim2.new(targetPos.X.Scale, targetPos.X.Offset, targetPos.Y.Scale, targetPos.Y.Offset + 8)
                task.delay((index - 1) * 0.035, function()
                    if not ScriptClosed and page.Visible and child.Parent then
                        PlayTween(scale, Motion.Decelerate, { Scale = 1 })
                        PlayTween(child, Motion.Decelerate, { Position = targetPos })
                    end
                end)
            end
        end
    end
end

local function SwitchTab(targetName)
    if ScriptClosed or ActiveTabName == targetName then return end
    local prevName = ActiveTabName
    local direction = (GetTabIndex(targetName) >= GetTabIndex(prevName or "Combat")) and 1 or -1
    ActiveTabName = targetName

    for tabName, btn in pairs(NavButtons) do
        local isSelected = (tabName == targetName)
        PlayTween(btn, Motion.Decelerate, {
            BackgroundColor3 = isSelected and Theme.SecondaryContainer or Theme.SurfaceContainer,
            TextColor3 = isSelected and Theme.Primary or Theme.TextSecondary
        })
        if NavScales[tabName] then
            PlayTween(NavScales[tabName], Motion.Snap, { Scale = isSelected and 1.03 or 1.0 })
        end
    end

    local nextPage = Pages[targetName]
    local prevPage = prevName and Pages[prevName]

    if prevPage and prevPage ~= nextPage then
        PlayTween(prevPage, Motion.Accelerate, { Position = UDim2.new(-direction * 0.14, 0, 0, 0) })
        task.delay(0.16, function()
            if not ScriptClosed and ActiveTabName ~= prevName and prevPage.Parent then
                prevPage.Visible = false
                prevPage.Position = UDim2.new(0, 0, 0, 0)
            end
        end)
    end

    if nextPage then
        nextPage.Position = UDim2.new(direction * 0.18, 0, 0, 0)
        nextPage.Visible = true
        PlayTween(nextPage, Motion.TabSlide, { Position = UDim2.new(0, 0, 0, 0) })
        AnimateCardsEntrance(nextPage)
    end
end

local function CreateNavTab(name, isDefault)
    local btn = Instance.new("TextButton")
    btn.Name = name .. "Tab"
    btn.Size = UDim2.new(0, 145, 0, 38)
    btn.BackgroundColor3 = isDefault and Theme.SecondaryContainer or Theme.SurfaceContainer
    btn.Text = name
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 14
    btn.TextColor3 = isDefault and Theme.Primary or Theme.TextSecondary
    btn.AutoButtonColor = false
    btn.Parent = NavBar

    local btnScale = Instance.new("UIScale")
    btnScale.Scale = isDefault and 1.03 or 1.0
    btnScale.Parent = btn
    NavScales[name] = btnScale

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = btn

    NavButtons[name] = btn

    btn.MouseEnter:Connect(function()
        if ScriptClosed or ActiveTabName == name then return end
        PlayTween(btn, Motion.Snap, { BackgroundColor3 = Theme.SurfaceHigh })
        PlayTween(btnScale, Motion.Snap, { Scale = 1.02 })
    end)

    btn.MouseLeave:Connect(function()
        if ScriptClosed then return end
        local isSelected = (ActiveTabName == name)
        PlayTween(btn, Motion.Snap, {
            BackgroundColor3 = isSelected and Theme.SecondaryContainer or Theme.SurfaceContainer
        })
        PlayTween(btnScale, Motion.Snap, { Scale = isSelected and 1.03 or 1.0 })
    end)

    btn.MouseButton1Click:Connect(function()
        if ScriptClosed then return end
        PlayTween(btnScale, Motion.Snap, { Scale = 0.96 })
        task.delay(0.08, function()
            if ScriptClosed then return end
            local isSelected = (ActiveTabName == name)
            PlayTween(btnScale, Motion.Snap, { Scale = isSelected and 1.03 or 1.0 })
        end)
        SwitchTab(name)
    end)

    if isDefault then
        ActiveTabName = name
        Pages[name].Visible = true
    end
end

-- Component: Material 3 Toggle Card with Middle-Click Keybind & Spring Switch
local function AddToggle(page, id, title, desc, defaultState, callback)
    local card = Instance.new("Frame")
    card.Name = id
    card.Size = UDim2.new(1, 0, 0, 62)
    card.Position = UDim2.new(0, 0, 0, 0)
    card:SetAttribute("BasePos", card.Position)
    card.BackgroundColor3 = Theme.SurfaceContainer
    card.BorderSizePixel = 0
    card.Parent = page

    local cardScale = Instance.new("UIScale")
    cardScale.Scale = 1
    cardScale.Parent = card

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 16)
    corner.Parent = card

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Text = title
    titleLbl.Font = Enum.Font.GothamSemibold
    titleLbl.TextSize = 15
    titleLbl.TextColor3 = Theme.TextPrimary
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Position = UDim2.new(0, 16, 0, 10)
    titleLbl.Size = UDim2.new(0.65, 0, 0, 20)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Parent = card

    local descLbl = Instance.new("TextLabel")
    descLbl.Text = desc
    descLbl.Font = Enum.Font.Gotham
    descLbl.TextSize = 12
    descLbl.TextColor3 = Theme.TextSecondary
    descLbl.TextXAlignment = Enum.TextXAlignment.Left
    descLbl.Position = UDim2.new(0, 16, 0, 32)
    descLbl.Size = UDim2.new(0.65, 0, 0, 18)
    descLbl.BackgroundTransparency = 1
    descLbl.Parent = card

    local bindBadge = Instance.new("TextLabel")
    bindBadge.Name = "BindBadge"
    bindBadge.Text = "[MMB to Bind]"
    bindBadge.Font = Enum.Font.GothamMedium
    bindBadge.TextSize = 11
    bindBadge.TextColor3 = Theme.TextSecondary
    bindBadge.TextXAlignment = Enum.TextXAlignment.Right
    bindBadge.Position = UDim2.new(1, -175, 0.5, -10)
    bindBadge.Size = UDim2.new(0, 100, 0, 20)
    bindBadge.BackgroundTransparency = 1
    bindBadge.Parent = card

    local switchBg = Instance.new("TextButton")
    switchBg.Text = ""
    switchBg.AutoButtonColor = false
    switchBg.Size = UDim2.new(0, 50, 0, 28)
    switchBg.Position = UDim2.new(1, -66, 0.5, -14)
    switchBg.BackgroundColor3 = defaultState and Theme.Primary or Theme.SurfaceHigh
    switchBg.Parent = card

    local switchScale = Instance.new("UIScale")
    switchScale.Scale = 1
    switchScale.Parent = switchBg

    local switchCorner = Instance.new("UICorner")
    switchCorner.CornerRadius = UDim.new(1, 0)
    switchCorner.Parent = switchBg

    local switchStroke = Instance.new("UIStroke")
    switchStroke.Color = Theme.Outline
    switchStroke.Thickness = defaultState and 0 or 1.5
    switchStroke.Parent = switchBg

    local knob = Instance.new("Frame")
    knob.Size = defaultState and UDim2.new(0, 20, 0, 20) or UDim2.new(0, 14, 0, 14)
    knob.Position = defaultState and UDim2.new(1, -24, 0.5, -10) or UDim2.new(0, 6, 0.5, -7)
    knob.BackgroundColor3 = defaultState and Theme.OnPrimary or Theme.TextSecondary
    knob.Parent = switchBg

    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob

    local state = defaultState

    local function SetState(newState)
        if ScriptClosed then return end
        state = newState
        PlayTween(switchBg, Motion.Decelerate, {
            BackgroundColor3 = state and Theme.Primary or Theme.SurfaceHigh
        })
        PlayTween(knob, Motion.Expressive, {
            Size = state and UDim2.new(0, 20, 0, 20) or UDim2.new(0, 14, 0, 14),
            Position = state and UDim2.new(1, -24, 0.5, -10) or UDim2.new(0, 6, 0.5, -7),
            BackgroundColor3 = state and Theme.OnPrimary or Theme.TextSecondary
        })
        PlayTween(switchScale, Motion.Snap, { Scale = 1.08 })
        task.delay(0.1, function()
            if not ScriptClosed then
                PlayTween(switchScale, Motion.Snap, { Scale = 1.0 })
            end
        end)
        switchStroke.Thickness = state and 0 or 1.5
        callback(state)
    end

    switchBg.MouseButton1Click:Connect(function()
        SetState(not state)
    end)

    card.MouseEnter:Connect(function()
        if ScriptClosed then return end
        HoveredFeature = {
            Id = id,
            Badge = bindBadge,
            Toggle = function() SetState(not state) end
        }
        PlayTween(card, Motion.Snap, { BackgroundColor3 = Theme.SurfaceHigh })
        PlayTween(cardScale, Motion.Snap, { Scale = 1.01 })
    end)

    card.MouseLeave:Connect(function()
        if ScriptClosed then return end
        if HoveredFeature and HoveredFeature.Id == id then
            HoveredFeature = nil
        end
        PlayTween(card, Motion.Snap, { BackgroundColor3 = Theme.SurfaceContainer })
        PlayTween(cardScale, Motion.Snap, { Scale = 1.0 })
    end)

    return SetState
end

-- Component: Material 3 Slider Card with Smooth Track & Thumb Animation
local function AddSlider(page, title, minVal, maxVal, defaultVal, callback)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 66)
    card.Position = UDim2.new(0, 0, 0, 0)
    card:SetAttribute("BasePos", card.Position)
    card.BackgroundColor3 = Theme.SurfaceContainer
    card.BorderSizePixel = 0
    card.Parent = page

    local cardScale = Instance.new("UIScale")
    cardScale.Scale = 1
    cardScale.Parent = card

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 16)
    corner.Parent = card

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Text = title
    titleLbl.Font = Enum.Font.GothamSemibold
    titleLbl.TextSize = 14
    titleLbl.TextColor3 = Theme.TextPrimary
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.Position = UDim2.new(0, 16, 0, 10)
    titleLbl.Size = UDim2.new(0.6, 0, 0, 20)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Parent = card

    local valLbl = Instance.new("TextLabel")
    valLbl.Text = tostring(defaultVal)
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextSize = 14
    valLbl.TextColor3 = Theme.Primary
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Position = UDim2.new(1, -76, 0, 10)
    valLbl.Size = UDim2.new(0, 60, 0, 20)
    valLbl.BackgroundTransparency = 1
    valLbl.Parent = card

    local track = Instance.new("TextButton")
    track.Text = ""
    track.AutoButtonColor = false
    track.Position = UDim2.new(0, 16, 0, 42)
    track.Size = UDim2.new(1, -32, 0, 8)
    track.BackgroundColor3 = Theme.SurfaceHigh
    track.Parent = card

    local trackCorner = Instance.new("UICorner")
    trackCorner.CornerRadius = UDim.new(1, 0)
    trackCorner.Parent = track

    local initPct = (defaultVal - minVal) / (maxVal - minVal)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(initPct, 0, 1, 0)
    fill.BackgroundColor3 = Theme.Primary
    fill.Parent = track

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill

    local thumb = Instance.new("Frame")
    thumb.Size = UDim2.new(0, 14, 0, 14)
    thumb.AnchorPoint = Vector2.new(0.5, 0.5)
    thumb.Position = UDim2.new(initPct, 0, 0.5, 0)
    thumb.BackgroundColor3 = Theme.Primary
    thumb.Parent = track

    local thumbCorner = Instance.new("UICorner")
    thumbCorner.CornerRadius = UDim.new(1, 0)
    thumbCorner.Parent = thumb

    local dragging = false

    local function UpdateSlider(input)
        if ScriptClosed then return end
        local relX = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local value = math.floor(minVal + (maxVal - minVal) * relX)
        PlayTween(fill, Motion.Snap, { Size = UDim2.new(relX, 0, 1, 0) })
        PlayTween(thumb, Motion.Snap, { Position = UDim2.new(relX, 0, 0.5, 0) })
        valLbl.Text = tostring(value)
        callback(value)
    end

    card.MouseEnter:Connect(function()
        if not ScriptClosed then
            PlayTween(card, Motion.Snap, { BackgroundColor3 = Theme.SurfaceHigh })
        end
    end)

    card.MouseLeave:Connect(function()
        if not ScriptClosed and not dragging then
            PlayTween(card, Motion.Snap, { BackgroundColor3 = Theme.SurfaceContainer })
        end
    end)

    track.InputBegan:Connect(function(input)
        if not ScriptClosed and input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            PlayTween(thumb, Motion.Snap, { Size = UDim2.new(0, 18, 0, 18) })
            UpdateSlider(input)
        end
    end)

    TrackConnection(UserInputService.InputChanged:Connect(function(input)
        if not ScriptClosed and dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            UpdateSlider(input)
        end
    end))

    TrackConnection(UserInputService.InputEnded:Connect(function(input)
        if not ScriptClosed and input.UserInputType == Enum.UserInputType.MouseButton1 and dragging then
            dragging = false
            PlayTween(thumb, Motion.Snap, { Size = UDim2.new(0, 14, 0, 14) })
            PlayTween(card, Motion.Snap, { BackgroundColor3 = Theme.SurfaceContainer })
        end
    end))
end

-- Build Pages & Bottom Navigation
local CombatPage = CreatePage("Combat")
local VisualsPage = CreatePage("Visuals")
local PlayerPage = CreatePage("Player")

CreateNavTab("Combat", true)
CreateNavTab("Visuals", false)
CreateNavTab("Player", false)

-- Populate Combat Tab
AddToggle(CombatPage, "KillAura", "KillAura", "Автоматически атакует ближайшие цели", false, function(v)
    Config.KillAura.Enabled = v
end)

AddSlider(CombatPage, "Радиус KillAura (Studs)", 5, 35, 18, function(v)
    Config.KillAura.Range = v
end)

-- Populate Visuals Tab
AddToggle(VisualsPage, "MasterESP", "Включить ESP", "Подсветка дилеров, охраны и заключённых", false, function(v)
    Config.Esp.Enabled = v
end)

AddToggle(VisualsPage, "DealerESP", "Дилеры (Чёрный рынок)", "Подсветка NPC/игроков с оружием", true, function(v)
    Config.Esp.Dealers = v
end)

AddToggle(VisualsPage, "GuardESP", "Охранники (Guards)", "Синяя подсветка сотрудников тюрьмы", true, function(v)
    Config.Esp.Guards = v
end)

AddToggle(VisualsPage, "PrisonerESP", "Заключённые (Prisoners)", "Красная подсветка заключённых", true, function(v)
    Config.Esp.Prisoners = v
end)

-- Populate Player Tab
AddToggle(PlayerPage, "SpeedToggle", "Усиление скорости", "Изменяет скорость передвижения персонажа", false, function(v)
    Config.Movement.SpeedEnabled = v
end)

AddSlider(PlayerPage, "Скорость (WalkSpeed)", 16, 120, 32, function(v)
    Config.Movement.WalkSpeed = v
end)

AddToggle(PlayerPage, "JumpToggle", "Усиление прыжка", "Увеличивает высоту прыжка персонажа", false, function(v)
    Config.Movement.JumpEnabled = v
end)

AddSlider(PlayerPage, "Сила прыжка (JumpPower)", 50, 200, 85, function(v)
    Config.Movement.JumpPower = v
end)

-- Keybind Input Handling (Hover + Middle Mouse Button -> Press Key)
TrackConnection(UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if ScriptClosed then return end

    if input.KeyCode == Enum.KeyCode.RightShift then
        SetGuiVisible(not isGuiOpen)
        return
    end

    if input.UserInputType == Enum.UserInputType.MouseButton3 and HoveredFeature then
        BindingTarget = HoveredFeature
        BindingTarget.Badge.Text = "[Press Key...]"
        PlayTween(BindingTarget.Badge, Motion.Snap, { TextColor3 = Theme.Primary })
        return
    end

    if BindingTarget and input.UserInputType == Enum.UserInputType.Keyboard then
        local key = input.KeyCode
        if key == Enum.KeyCode.Escape or key == Enum.KeyCode.Backspace then
            for k, fn in pairs(KeybindCallbacks) do
                if fn == BindingTarget.Toggle then
                    KeybindCallbacks[k] = nil
                end
            end
            BindingTarget.Badge.Text = "[None]"
        else
            for k, fn in pairs(KeybindCallbacks) do
                if fn == BindingTarget.Toggle then
                    KeybindCallbacks[k] = nil
                end
            end
            KeybindCallbacks[key] = BindingTarget.Toggle
            BindingTarget.Badge.Text = "[" .. key.Name .. "]"
        end
        PlayTween(BindingTarget.Badge, Motion.Snap, { TextColor3 = Theme.TextSecondary })
        BindingTarget = nil
        return
    end

    if not gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard then
        local action = KeybindCallbacks[input.KeyCode]
        if action then
            action()
        end
    end
end))

-- ==========================================
-- CORE LOGIC: KillAura, ESP, Movement
-- ==========================================

-- 1. Movement Loop (Speed & Jump)
TrackConnection(RunService.Heartbeat:Connect(function()
    if ScriptClosed then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        if Config.Movement.SpeedEnabled then
            hum.WalkSpeed = Config.Movement.WalkSpeed
        end
        if Config.Movement.JumpEnabled then
            hum.UseJumpPower = true
            hum.JumpPower = Config.Movement.JumpPower
        end
    end
end))

-- 2. KillAura Loop
task.spawn(function()
    while not ScriptClosed and task.wait(Config.KillAura.Delay) do
        if ScriptClosed then break end
        if not Config.KillAura.Enabled then continue end

        local myChar = LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not myRoot then continue end

        local tool = myChar:FindFirstChildOfClass("Tool")

        for _, plr in ipairs(Players:GetPlayers()) do
            if ScriptClosed then break end
            if plr ~= LocalPlayer and plr.Character then
                local targetRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                local targetHum = plr.Character:FindFirstChildOfClass("Humanoid")

                if targetRoot and targetHum and targetHum.Health > 0 then
                    local dist = (myRoot.Position - targetRoot.Position).Magnitude
                    if dist <= Config.KillAura.Range then
                        if tool then
                            tool:Activate()
                        end

                        local handle = tool and tool:FindFirstChild("Handle")
                        if handle and firetouchinterest then
                            firetouchinterest(handle, targetRoot, 0)
                            firetouchinterest(handle, targetRoot, 1)
                        end

                        local hitRemote = (tool and tool:FindFirstChildWhichIsA("RemoteEvent", true))
                            or game:GetService("ReplicatedStorage"):FindFirstChild("MeleeEvent", true)
                            or game:GetService("ReplicatedStorage"):FindFirstChild("DamageEvent", true)

                        if hitRemote and hitRemote:IsA("RemoteEvent") then
                            pcall(function()
                                hitRemote:FireServer(targetHum, targetRoot)
                            end)
                        end
                    end
                end
            end
        end
    end
end)

-- 3. Optimized ESP System (No Workspace:GetDescendants() stutter, safe Highlight budget)
local EspFolder = Instance.new("Folder")
EspFolder.Name = "CoderScripts_ESP"
EspFolder.Parent = GuiParent

local MAX_HIGHLIGHTS = 24
local MAX_ESP_DISTANCE = 450
local NpcCandidates = {}

local function IsDealerName(nameLower)
    return nameLower:find("dealer") ~= nil
        or nameLower:find("black") ~= nil
        or nameLower:find("market") ~= nil
        or nameLower:find("дилер") ~= nil
        or nameLower:find("торговец") ~= nil
end

local function ClassifyTarget(model)
    if not model or not model.Parent then return nil, nil end
    local nameLower = model.Name:lower()

    if IsDealerName(nameLower) then
        return "Dealer", "Черный рынок"
    end

    local plr = Players:GetPlayerFromCharacter(model)
    if plr then
        local teamName = (plr.Team and plr.Team.Name:lower()) or ""
        if teamName:find("guard") or teamName:find("police") or teamName:find("cop") or teamName:find("warden") or teamName:find("охран") then
            return "Guard", plr.Name .. " [Охрана]"
        elseif teamName:find("prisoner") or teamName:find("inmate") or teamName:find("criminal") or teamName:find("заключ") then
            return "Prisoner", plr.Name .. " [Заключённый]"
        else
            local bp = plr:FindFirstChild("Backpack")
            local hasTaserOrCuffs = (bp and (bp:FindFirstChild("Handcuffs") or bp:FindFirstChild("Taser")))
                or model:FindFirstChild("Handcuffs")
                or model:FindFirstChild("Taser")
            if hasTaserOrCuffs then
                return "Guard", plr.Name .. " [Охрана]"
            end
            return "Prisoner", plr.Name
        end
    end

    return nil, nil
end

local function RefreshNpcCandidates()
    table.clear(NpcCandidates)
    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj:IsA("Model") and not Players:GetPlayerFromCharacter(obj) then
            if IsDealerName(obj.Name:lower()) or obj:FindFirstChildOfClass("Humanoid") then
                table.insert(NpcCandidates, obj)
            end
        elseif obj:IsA("Folder") then
            local fName = obj.Name:lower()
            if fName:find("npc") or fName:find("dealer") or fName:find("market") or fName:find("bot") then
                for _, child in ipairs(obj:GetDescendants()) do
                    if child:IsA("Model") and not Players:GetPlayerFromCharacter(child) then
                        if IsDealerName(child.Name:lower()) or child:FindFirstChildOfClass("Humanoid") then
                            table.insert(NpcCandidates, child)
                        end
                    end
                end
            end
        end
    end
end

TrackConnection(Workspace.ChildAdded:Connect(function(obj)
    if ScriptClosed then return end
    if obj:IsA("Model") and not Players:GetPlayerFromCharacter(obj) then
        if IsDealerName(obj.Name:lower()) or obj:FindFirstChildOfClass("Humanoid") then
            table.insert(NpcCandidates, obj)
        end
    end
end))

task.spawn(function()
    local scanTick = 0
    while not ScriptClosed and task.wait(0.25) do
        if ScriptClosed then break end
        if not Config.Esp.Enabled then
            ClearAllEsp()
            continue
        end

        scanTick += 1
        if scanTick % 12 == 1 then
            RefreshNpcCandidates()
        end

        local myChar = LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        local myPos = myRoot and myRoot.Position

        local candidates = {}
        local seen = {}

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and not seen[plr.Character] then
                seen[plr.Character] = true
                table.insert(candidates, plr.Character)
            end
        end

        for i = #NpcCandidates, 1, -1 do
            local npc = NpcCandidates[i]
            if not npc or not npc.Parent then
                table.remove(NpcCandidates, i)
            elseif not seen[npc] then
                seen[npc] = true
                table.insert(candidates, npc)
            end
        end

        for model in pairs(ActiveEspObjects) do
            if not seen[model] or not model.Parent then
                DestroyEspEntry(model)
            end
        end

        local ranked = {}
        for _, model in ipairs(candidates) do
            local root = model:FindFirstChild("HumanoidRootPart")
                or model:FindFirstChild("Head")
                or model.PrimaryPart
                or model:FindFirstChildWhichIsA("BasePart")

            if root then
                local role, baseLabel = ClassifyTarget(model)
                local allowed = role and (
                    (role == "Dealer" and Config.Esp.Dealers)
                    or (role == "Guard" and Config.Esp.Guards)
                    or (role == "Prisoner" and Config.Esp.Prisoners)
                )

                if allowed then
                    local dist = myPos and (myPos - root.Position).Magnitude or 0
                    if dist <= MAX_ESP_DISTANCE then
                        table.insert(ranked, {
                            Model = model,
                            Root = root,
                            Role = role,
                            BaseLabel = baseLabel,
                            Dist = math.floor(dist)
                        })
                    else
                        DestroyEspEntry(model)
                    end
                else
                    DestroyEspEntry(model)
                end
            else
                DestroyEspEntry(model)
            end
        end

        table.sort(ranked, function(a, b)
            return a.Dist < b.Dist
        end)

        local highlightCount = 0
        for _, item in ipairs(ranked) do
            if ScriptClosed then break end
            local model = item.Model
            local color = Theme.Colors[item.Role]
            local labelText = string.format("%s [%dm]", item.BaseLabel, item.Dist)
            local entry = ActiveEspObjects[model]

            if not entry then
                local bb = Instance.new("BillboardGui")
                bb.Name = "EspTag"
                bb.Size = UDim2.new(0, 180, 0, 28)
                bb.StudsOffset = Vector3.new(0, 3.0, 0)
                bb.AlwaysOnTop = true
                bb.MaxDistance = MAX_ESP_DISTANCE
                bb.Adornee = item.Root
                bb.Parent = EspFolder

                local txt = Instance.new("TextLabel")
                txt.Size = UDim2.new(1, 0, 1, 0)
                txt.BackgroundTransparency = 1
                txt.Font = Enum.Font.GothamBold
                txt.TextSize = 13
                txt.TextColor3 = color
                txt.TextStrokeTransparency = 0.25
                txt.Text = labelText
                txt.Parent = bb

                entry = {
                    Highlight = nil,
                    Billboard = bb,
                    Label = txt
                }
                ActiveEspObjects[model] = entry
            else
                entry.Billboard.Adornee = item.Root
                entry.Label.TextColor3 = color
                entry.Label.Text = labelText
            end

            if highlightCount < MAX_HIGHLIGHTS then
                highlightCount += 1
                if not entry.Highlight then
                    local hl = Instance.new("Highlight")
                    hl.Name = "EspHighlight"
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.FillColor = color
                    hl.OutlineColor = Color3.new(1, 1, 1)
                    hl.FillTransparency = 0.55
                    hl.OutlineTransparency = 0.1
                    hl.Adornee = model
                    hl.Parent = EspFolder
                    entry.Highlight = hl
                else
                    entry.Highlight.Adornee = model
                    entry.Highlight.FillColor = color
                end
            elseif entry.Highlight then
                entry.Highlight:Destroy()
                entry.Highlight = nil
            end
        end
    end
end)
