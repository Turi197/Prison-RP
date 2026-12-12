-- CoderScripts | PRISON RP (PlaceId: 81223687051453)
-- Safe Executor Launch + Material 3 Dark Click GUI + PC/Phone Mode + Middle-Click Keybind

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local PLACE_ID = 81223687051453
local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local function safeGetGuiParent()
    local gethuiFn = (typeof(getgenv) == "function" and getgenv().gethui) or rawget(_G, "gethui") or gethui
    if typeof(gethuiFn) == "function" then
        local ok, res = pcall(gethuiFn)
        if ok and res then
            return res
        end
    end

    local okCore, coreGui = pcall(function()
        return game:GetService("CoreGui")
    end)
    if okCore and coreGui then
        local okTest = pcall(function()
            local probe = Instance.new("Folder")
            probe.Name = "CS_Probe"
            probe.Parent = coreGui
            probe:Destroy()
        end)
        if okTest then
            return coreGui
        end
    end

    local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
    return playerGui
end

local GuiParent = safeGetGuiParent()
if not GuiParent then
    warn("[CoderScripts] Не удалось найти контейнер для GUI")
    return
end

local existingGui = GuiParent:FindFirstChild("CoderScripts_PrisonRP")
if existingGui then
    pcall(function() existingGui:Destroy() end)
end

local M3 = {
    Background = Color3.fromRGB(14, 14, 18),
    Surface = Color3.fromRGB(20, 20, 26),
    SurfaceContainerLow = Color3.fromRGB(26, 26, 34),
    SurfaceContainer = Color3.fromRGB(32, 32, 42),
    SurfaceContainerHigh = Color3.fromRGB(40, 40, 52),
    SurfaceContainerHighest = Color3.fromRGB(48, 48, 62),
    Primary = Color3.fromRGB(208, 188, 255),
    OnPrimary = Color3.fromRGB(56, 30, 114),
    PrimaryContainer = Color3.fromRGB(79, 55, 139),
    OnPrimaryContainer = Color3.fromRGB(234, 221, 255),
    SecondaryContainer = Color3.fromRGB(74, 68, 88),
    OnSecondaryContainer = Color3.fromRGB(232, 222, 248),
    Tertiary = Color3.fromRGB(239, 184, 200),
    OnSurface = Color3.fromRGB(230, 225, 229),
    OnSurfaceVariant = Color3.fromRGB(202, 196, 208),
    Outline = Color3.fromRGB(147, 143, 153),
    OutlineVariant = Color3.fromRGB(73, 69, 79),
}

local function detectInitialDevice()
    if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
        return "Mobile"
    end
    return "PC"
end

local State = {
    DeviceMode = detectInitialDevice(),
    GuiVisible = true,
    ActiveTab = "Combat",
    KillAura = false,
    KillAuraRange = 18,
    KillAuraDelay = 0.14,
    EspDealer = false,
    EspGuards = false,
    EspInmates = false,
    SpeedBoost = false,
    WalkSpeedValue = 32,
    JumpBoost = false,
    JumpPowerValue = 85,
}

local Features = {}
local Binds = {}
local HoveringFeatureKey = nil
local AwaitingKeyForFeature = nil
local LastAttackTime = 0
local EspEntries = {}

local function makeCorner(inst, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = inst
    return c
end

local function makeStroke(inst, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or M3.OutlineVariant
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = inst
    return s
end

local function makePadding(inst, top, bottom, left, right)
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, top or 0)
    p.PaddingBottom = UDim.new(0, bottom or 0)
    p.PaddingLeft = UDim.new(0, left or 0)
    p.PaddingRight = UDim.new(0, right or 0)
    p.Parent = inst
    return p
end

local function tween(inst, time, props)
    local tw = TweenService:Create(inst, TweenInfo.new(time or 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function getCharacter(plr)
    plr = plr or LocalPlayer
    return plr.Character
end

local function getHumanoid(char)
    if not char then return nil end
    return char:FindFirstChildOfClass("Humanoid")
end

local function getRootPart(char)
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CoderScripts_PrisonRP"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999999
ScreenGui.Parent = GuiParent

local MobileFloatBtn = Instance.new("TextButton")
MobileFloatBtn.Name = "MobileToggleBtn"
MobileFloatBtn.Size = UDim2.new(0, 56, 0, 56)
MobileFloatBtn.Position = UDim2.new(0, 16, 0.5, -28)
MobileFloatBtn.BackgroundColor3 = M3.PrimaryContainer
MobileFloatBtn.Font = Enum.Font.GothamBold
MobileFloatBtn.TextSize = 13
MobileFloatBtn.TextColor3 = M3.OnPrimaryContainer
MobileFloatBtn.Text = "CS"
MobileFloatBtn.AutoButtonColor = false
MobileFloatBtn.Visible = false
MobileFloatBtn.ZIndex = 20
MobileFloatBtn.Parent = ScreenGui
makeCorner(MobileFloatBtn, 28)
makeStroke(MobileFloatBtn, M3.Primary, 1.5, 0.2)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainContainer"
MainFrame.Size = UDim2.new(0, 560, 0, 390)
MainFrame.Position = UDim2.new(0.5, -280, 0.5, -195)
MainFrame.BackgroundColor3 = M3.Background
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
makeCorner(MainFrame, 28)
makeStroke(MainFrame, M3.OutlineVariant, 1.2, 0.25)

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 58)
TopBar.BackgroundColor3 = M3.Surface
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

do
    local topCorner = Instance.new("UICorner")
    topCorner.CornerRadius = UDim.new(0, 28)
    topCorner.Parent = TopBar

    local cover = Instance.new("Frame")
    cover.Size = UDim2.new(1, 0, 0, 18)
    cover.Position = UDim2.new(0, 0, 1, -18)
    cover.BackgroundColor3 = M3.Surface
    cover.BorderSizePixel = 0
    cover.Parent = TopBar
end

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -240, 0, 24)
TitleLabel.Position = UDim2.new(0, 20, 0, 8)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 16
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.TextColor3 = M3.OnSurface
TitleLabel.Text = "CoderScripts"
TitleLabel.Parent = TopBar

local SubLabel = Instance.new("TextLabel")
SubLabel.Size = UDim2.new(1, -240, 0, 16)
SubLabel.Position = UDim2.new(0, 20, 0, 32)
SubLabel.BackgroundTransparency = 1
SubLabel.Font = Enum.Font.GothamMedium
SubLabel.TextSize = 11
SubLabel.TextXAlignment = Enum.TextXAlignment.Left
SubLabel.TextColor3 = M3.OnSurfaceVariant
SubLabel.Text = (game.PlaceId == PLACE_ID and "PRISON RP  •  " or "Place " .. tostring(game.PlaceId) .. "  •  ") .. "MMB + Key = Bind"
SubLabel.Parent = TopBar

local DeviceSelector = Instance.new("Frame")
DeviceSelector.Name = "DeviceSelector"
DeviceSelector.Size = UDim2.new(0, 124, 0, 32)
DeviceSelector.Position = UDim2.new(1, -180, 0.5, -16)
DeviceSelector.BackgroundColor3 = M3.SurfaceContainerHigh
DeviceSelector.Parent = TopBar
makeCorner(DeviceSelector, 16)
makeStroke(DeviceSelector, M3.OutlineVariant, 1, 0.35)

local PcBtn = Instance.new("TextButton")
PcBtn.Size = UDim2.new(0.5, -2, 1, -4)
PcBtn.Position = UDim2.new(0, 2, 0, 2)
PcBtn.BackgroundColor3 = M3.PrimaryContainer
PcBtn.Font = Enum.Font.GothamBold
PcBtn.TextSize = 11
PcBtn.TextColor3 = M3.OnPrimaryContainer
PcBtn.Text = "PC"
PcBtn.AutoButtonColor = false
PcBtn.Parent = DeviceSelector
makeCorner(PcBtn, 14)

local MobileBtn = Instance.new("TextButton")
MobileBtn.Size = UDim2.new(0.5, -2, 1, -4)
MobileBtn.Position = UDim2.new(0.5, 0, 0, 2)
MobileBtn.BackgroundTransparency = 1
MobileBtn.Font = Enum.Font.GothamBold
MobileBtn.TextSize = 11
MobileBtn.TextColor3 = M3.OnSurfaceVariant
MobileBtn.Text = "Phone"
MobileBtn.AutoButtonColor = false
MobileBtn.Parent = DeviceSelector
makeCorner(MobileBtn, 14)

local HideButton = Instance.new("TextButton")
HideButton.Size = UDim2.new(0, 40, 0, 32)
HideButton.Position = UDim2.new(1, -48, 0.5, -16)
HideButton.BackgroundColor3 = M3.SurfaceContainerHigh
HideButton.Font = Enum.Font.GothamBold
HideButton.TextSize = 12
HideButton.TextColor3 = M3.Primary
HideButton.Text = "—"
HideButton.AutoButtonColor = false
HideButton.Parent = TopBar
makeCorner(HideButton, 16)
makeStroke(HideButton, M3.OutlineVariant, 1, 0.35)

local function setGuiVisible(visible)
    State.GuiVisible = visible
    MainFrame.Visible = visible
    MobileFloatBtn.Visible = (State.DeviceMode == "Mobile" and not visible)
end

HideButton.MouseButton1Click:Connect(function()
    setGuiVisible(not State.GuiVisible)
end)

MobileFloatBtn.MouseButton1Click:Connect(function()
    setGuiVisible(true)
end)

do
    local dragging = false
    local dragInput, dragStart, startPos

    TopBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    TopBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

local ContentArea = Instance.new("Frame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, -24, 1, -138)
ContentArea.Position = UDim2.new(0, 12, 0, 64)
ContentArea.BackgroundTransparency = 1
ContentArea.Parent = MainFrame

local BottomNav = Instance.new("Frame")
BottomNav.Name = "BottomNav"
BottomNav.Size = UDim2.new(1, 0, 0, 72)
BottomNav.Position = UDim2.new(0, 0, 1, -72)
BottomNav.BackgroundColor3 = M3.SurfaceContainer
BottomNav.BorderSizePixel = 0
BottomNav.Parent = MainFrame

do
    local botCorner = Instance.new("UICorner")
    botCorner.CornerRadius = UDim.new(0, 28)
    botCorner.Parent = BottomNav

    local topCover = Instance.new("Frame")
    topCover.Size = UDim2.new(1, 0, 0, 18)
    topCover.Position = UDim2.new(0, 0, 0, 0)
    topCover.BackgroundColor3 = M3.SurfaceContainer
    topCover.BorderSizePixel = 0
    topCover.Parent = BottomNav

    local divider = Instance.new("Frame")
    divider.Size = UDim2.new(1, 0, 0, 1)
    divider.Position = UDim2.new(0, 0, 0, 0)
    divider.BackgroundColor3 = M3.OutlineVariant
    divider.BackgroundTransparency = 0.45
    divider.BorderSizePixel = 0
    divider.Parent = BottomNav
end

local NavRow = Instance.new("Frame")
NavRow.Size = UDim2.new(1, -20, 1, -12)
NavRow.Position = UDim2.new(0, 10, 0, 6)
NavRow.BackgroundTransparency = 1
NavRow.Parent = BottomNav

local NavLayout = Instance.new("UIListLayout")
NavLayout.FillDirection = Enum.FillDirection.Horizontal
NavLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
NavLayout.VerticalAlignment = Enum.VerticalAlignment.Center
NavLayout.Padding = UDim.new(0, 8)
NavLayout.Parent = NavRow

local Pages = {}
local NavButtons = {}
local FeatureCards = {}

local function createDepartment(id, labelText)
    local page = Instance.new("ScrollingFrame")
    page.Name = id .. "_Page"
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = M3.Primary
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = ContentArea
    makePadding(page, 4, 8, 2, 6)

    local list = Instance.new("UIListLayout")
    list.FillDirection = Enum.FillDirection.Vertical
    list.Padding = UDim.new(0, 10)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = page

    Pages[id] = page

    local navBtn = Instance.new("TextButton")
    navBtn.Name = id .. "_Nav"
    navBtn.Size = UDim2.new(0, 168, 0, 44)
    navBtn.BackgroundColor3 = M3.SurfaceContainerHigh
    navBtn.Font = Enum.Font.GothamBold
    navBtn.TextSize = 13
    navBtn.TextColor3 = M3.OnSurfaceVariant
    navBtn.Text = labelText
    navBtn.AutoButtonColor = false
    navBtn.Parent = NavRow
    makeCorner(navBtn, 22)
    makeStroke(navBtn, M3.OutlineVariant, 1, 0.5)

    NavButtons[id] = navBtn

    navBtn.MouseButton1Click:Connect(function()
        State.ActiveTab = id
        for k, p in pairs(Pages) do
            p.Visible = (k == id)
        end
        for k, b in pairs(NavButtons) do
            local active = (k == id)
            tween(b, 0.18, {
                BackgroundColor3 = active and M3.PrimaryContainer or M3.SurfaceContainerHigh,
                TextColor3 = active and M3.OnPrimaryContainer or M3.OnSurfaceVariant,
            })
        end
    end)

    return page
end

local function selectDepartment(id)
    State.ActiveTab = id
    for k, p in pairs(Pages) do
        p.Visible = (k == id)
    end
    for k, b in pairs(NavButtons) do
        local active = (k == id)
        b.BackgroundColor3 = active and M3.PrimaryContainer or M3.SurfaceContainerHigh
        b.TextColor3 = active and M3.OnPrimaryContainer or M3.OnSurfaceVariant
    end
end

local function createFeatureCard(opts)
    local hasValue = opts.valueConfig ~= nil
    local card = Instance.new("Frame")
    card.Name = "Card_" .. opts.key
    card.Size = UDim2.new(1, 0, 0, hasValue and 98 or 66)
    card.BackgroundColor3 = M3.SurfaceContainerLow
    card.BorderSizePixel = 0
    card.Parent = opts.page
    makeCorner(card, 20)
    local stroke = makeStroke(card, M3.OutlineVariant, 1, 0.35)

    local hitBtn = Instance.new("TextButton")
    hitBtn.Size = UDim2.new(1, -118, 0, 66)
    hitBtn.Position = UDim2.new(0, 0, 0, 0)
    hitBtn.BackgroundTransparency = 1
    hitBtn.Text = ""
    hitBtn.AutoButtonColor = false
    hitBtn.Parent = card

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -16, 0, 22)
    titleLbl.Position = UDim2.new(0, 16, 0, 10)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.TextSize = 14
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.TextColor3 = M3.OnSurface
    titleLbl.Text = opts.title
    titleLbl.Parent = hitBtn

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -16, 0, 18)
    subLbl.Position = UDim2.new(0, 16, 0, 34)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.GothamMedium
    subLbl.TextSize = 11
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.TextColor3 = M3.OnSurfaceVariant
    subLbl.Text = opts.subtitle
    subLbl.Parent = hitBtn

    local bindBadge = Instance.new("TextLabel")
    bindBadge.Size = UDim2.new(0, 46, 0, 24)
    bindBadge.Position = UDim2.new(1, -118, 0, 21)
    bindBadge.BackgroundColor3 = M3.SurfaceContainerHigh
    bindBadge.Font = Enum.Font.GothamBold
    bindBadge.TextSize = 11
    bindBadge.TextColor3 = M3.Primary
    bindBadge.Text = "NONE"
    bindBadge.Parent = card
    makeCorner(bindBadge, 12)
    makeStroke(bindBadge, M3.OutlineVariant, 1, 0.4)

    local isOn = opts.initialState or false

    local switchTrack = Instance.new("Frame")
    switchTrack.Size = UDim2.new(0, 52, 0, 30)
    switchTrack.Position = UDim2.new(1, -66, 0, 18)
    switchTrack.BackgroundColor3 = isOn and M3.Primary or M3.SurfaceContainerHighest
    switchTrack.Parent = card
    makeCorner(switchTrack, 15)
    local trackStroke = makeStroke(switchTrack, isOn and M3.Primary or M3.Outline, 1.5, isOn and 1 or 0)

    local switchThumb = Instance.new("Frame")
    switchThumb.Size = UDim2.new(0, isOn and 22 or 16, 0, isOn and 22 or 16)
    switchThumb.Position = isOn and UDim2.new(1, -26, 0.5, -11) or UDim2.new(0, 6, 0.5, -8)
    switchThumb.BackgroundColor3 = isOn and M3.OnPrimary or M3.Outline
    switchThumb.Parent = switchTrack
    makeCorner(switchThumb, 12)

    local function setVisualState(enabled)
        isOn = enabled
        tween(switchTrack, 0.16, {
            BackgroundColor3 = enabled and M3.Primary or M3.SurfaceContainerHighest,
        })
        trackStroke.Transparency = enabled and 1 or 0
        tween(switchThumb, 0.16, {
            Size = enabled and UDim2.new(0, 22, 0, 22) or UDim2.new(0, 16, 0, 16),
            Position = enabled and UDim2.new(1, -26, 0.5, -11) or UDim2.new(0, 6, 0.5, -8),
            BackgroundColor3 = enabled and M3.OnPrimary or M3.Outline,
        })
        tween(card, 0.16, {
            BackgroundColor3 = enabled and M3.SurfaceContainer or M3.SurfaceContainerLow,
        })
    end

    local function toggleFeature(forceState)
        local nextState = (forceState ~= nil) and forceState or (not isOn)
        setVisualState(nextState)
        if opts.onToggle then
            opts.onToggle(nextState)
        end
    end

    hitBtn.MouseButton1Click:Connect(function()
        toggleFeature()
    end)

    local minusBtn, plusBtn, valLabel
    if opts.valueConfig then
        local vc = opts.valueConfig
        local valRow = Instance.new("Frame")
        valRow.Size = UDim2.new(1, -32, 0, 26)
        valRow.Position = UDim2.new(0, 16, 0, 66)
        valRow.BackgroundTransparency = 1
        valRow.Parent = card

        valLabel = Instance.new("TextLabel")
        valLabel.Size = UDim2.new(1, -138, 1, 0)
        valLabel.Position = UDim2.new(0, 0, 0, 0)
        valLabel.BackgroundTransparency = 1
        valLabel.Font = Enum.Font.GothamMedium
        valLabel.TextSize = 11
        valLabel.TextXAlignment = Enum.TextXAlignment.Left
        valLabel.TextColor3 = M3.OnSurfaceVariant
        valLabel.Text = vc.label .. ": " .. tostring(vc.getValue())
        valLabel.Parent = valRow

        minusBtn = Instance.new("TextButton")
        minusBtn.Size = UDim2.new(0, 62, 0, 24)
        minusBtn.Position = UDim2.new(1, -130, 0.5, -12)
        minusBtn.BackgroundColor3 = M3.SurfaceContainerHigh
        minusBtn.Font = Enum.Font.GothamBold
        minusBtn.TextSize = 13
        minusBtn.TextColor3 = M3.OnSurface
        minusBtn.Text = "-"
        minusBtn.Parent = valRow
        makeCorner(minusBtn, 12)

        plusBtn = Instance.new("TextButton")
        plusBtn.Size = UDim2.new(0, 62, 0, 24)
        plusBtn.Position = UDim2.new(1, -62, 0.5, -12)
        plusBtn.BackgroundColor3 = M3.SurfaceContainerHigh
        plusBtn.Font = Enum.Font.GothamBold
        plusBtn.TextSize = 13
        plusBtn.TextColor3 = M3.OnSurface
        plusBtn.Text = "+"
        plusBtn.Parent = valRow
        makeCorner(plusBtn, 12)

        local function refreshValueText()
            valLabel.Text = vc.label .. ": " .. tostring(vc.getValue())
        end

        minusBtn.MouseButton1Click:Connect(function()
            local nextVal = math.clamp(vc.getValue() - vc.step, vc.min, vc.max)
            vc.setValue(nextVal)
            refreshValueText()
        end)

        plusBtn.MouseButton1Click:Connect(function()
            local nextVal = math.clamp(vc.getValue() + vc.step, vc.min, vc.max)
            vc.setValue(nextVal)
      
