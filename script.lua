-- CoderScripts Hub | Prison RP (Place ID: 81223687051453)
-- UI Style: Material 3 / Material You (Dark AMOLED)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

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
    Background = Color3.fromRGB(10, 10, 12),        -- Deep Black / Surface
    SurfaceContainer = Color3.fromRGB(22, 22, 26),  -- Card Surface
    SurfaceHigh = Color3.fromRGB(34, 34, 40),       -- Active / Hover Surface
    Primary = Color3.fromRGB(208, 188, 255),        -- M3 Dynamic Purple
    OnPrimary = Color3.fromRGB(56, 30, 114),
    SecondaryContainer = Color3.fromRGB(74, 68, 88),
    TextPrimary = Color3.fromRGB(230, 225, 229),
    TextSecondary = Color3.fromRGB(147, 143, 153),
    Outline = Color3.fromRGB(73, 69, 79),
    Colors = {
        Dealer = Color3.fromRGB(255, 193, 7),
        Guard = Color3.fromRGB(66, 165, 245),
        Prisoner = Color3.fromRGB(239, 83, 80)
    }
}

-- Cleanup existing instance
local GuiParent = (gethui and gethui()) or CoreGui
if GuiParent:FindFirstChild("CoderScripts_M3") then
    GuiParent:FindFirstChild("CoderScripts_M3"):Destroy()
end

-- Create ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CoderScripts_M3"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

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
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 24)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Theme.Outline
MainStroke.Thickness = 1
MainStroke.Transparency = 0.5
MainStroke.Parent = MainFrame

-- Top App Bar
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 52)
TopBar.BackgroundTransparency = 1
TopBar.Parent = MainFrame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Text = "CoderScripts"
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 20
TitleLabel.TextColor3 = Theme.TextPrimary
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Position = UDim2.new(0, 24, 0, 0)
TitleLabel.Size = UDim2.new(0.5, 0, 1, 0)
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

local function CreatePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name .. "Page"
    page.Size = UDim2.new(1, 0, 1, 0)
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

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = btn

    NavButtons[name] = btn

    btn.MouseButton1Click:Connect(function()
        for tabName, page in pairs(Pages) do
            local active = (tabName == name)
            page.Visible = active
            TweenService:Create(NavButtons[tabName], TweenInfo.new(0.2), {
                BackgroundColor3 = active and Theme.SecondaryContainer or Theme.SurfaceContainer,
                TextColor3 = active and Theme.Primary or Theme.TextSecondary
            }):Play()
        end
    end)

    if isDefault then
        Pages[name].Visible = true
    end
end

-- Component: Material 3 Toggle Card with Middle-Click Keybind
local function AddToggle(page, id, title, desc, defaultState, callback)
    local card = Instance.new("Frame")
    card.Name = id
    card.Size = UDim2.new(1, 0, 0, 62)
    card.BackgroundColor3 = Theme.SurfaceContainer
    card.BorderSizePixel = 0
    card.Parent = page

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

    -- Material 3 Switch
    local switchBg = Instance.new("TextButton")
    switchBg.Text = ""
    switchBg.AutoButtonColor = false
    switchBg.Size = UDim2.new(0, 50, 0, 28)
    switchBg.Position = UDim2.new(1, -66, 0.5, -14)
    switchBg.BackgroundColor3 = defaultState and Theme.Primary or Theme.SurfaceHigh
    switchBg.Parent = card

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
        state = newState
        TweenService:Create(switchBg, TweenInfo.new(0.2), {
            BackgroundColor3 = state and Theme.Primary or Theme.SurfaceHigh
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.2), {
            Size = state and UDim2.new(0, 20, 0, 20) or UDim2.new(0, 14, 0, 14),
            Position = state and UDim2.new(1, -24, 0.5, -10) or UDim2.new(0, 6, 0.5, -7),
            BackgroundColor3 = state and Theme.OnPrimary or Theme.TextSecondary
        }):Play()
        switchStroke.Thickness = state and 0 or 1.5
        callback(state)
    end

    switchBg.MouseButton1Click:Connect(function()
        SetState(not state)
    end)

    -- Hover tracking for Middle-Click Keybind
    card.MouseEnter:Connect(function()
        HoveredFeature = {
            Id = id,
            Badge = bindBadge,
            Toggle = function() SetState(not state) end
        }
        TweenService:Create(card, TweenInfo.new(0.15), { BackgroundColor3 = Theme.SurfaceHigh }):Play()
    end)

    card.MouseLeave:Connect(function()
        if HoveredFeature and HoveredFeature.Id == id then
            HoveredFeature = nil
        end
        TweenService:Create(card, TweenInfo.new(0.15), { BackgroundColor3 = Theme.SurfaceContainer }):Play()
    end)

    return SetState
end

-- Component: Material 3 Slider Card
local function AddSlider(page, title, minVal, maxVal, defaultVal, callback)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 66)
    card.BackgroundColor3 = Theme.SurfaceContainer
    card.BorderSizePixel = 0
    card.Parent = page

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

    local fill = Instance.new("Frame")
    local initPct = (defaultVal - minVal) / (maxVal - minVal)
    fill.Size = UDim2.new(initPct, 0, 1, 0)
    fill.BackgroundColor3 = Theme.Primary
    fill.Parent = track

    local fillCorner = Instance.new("UICorner")
    fillCorner.CornerRadius = UDim.new(1, 0)
    fillCorner.Parent = fill

    local dragging = false

    local function UpdateSlider(input)
        local relX = math.clamp((input.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local value = math.floor(minVal + (maxVal - minVal) * relX)
        fill.Size = UDim2.new(relX, 0, 1, 0)
        valLbl.Text = tostring(value)
        callback(value)
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            UpdateSlider(input)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            UpdateSlider(input)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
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
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    -- Toggle GUI visibility with RightShift
    if input.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
        return
    end

    -- Start listening for keybind when Middle Mouse Button is clicked while hovering a feature
    if input.UserInputType == Enum.UserInputType.MouseButton3 and HoveredFeature then
        BindingTarget = HoveredFeature
        BindingTarget.Badge.Text = "[Press Key...]"
        BindingTarget.Badge.TextColor3 = Theme.Primary
        return
    end

    -- Capture next keyboard key for binding
    if BindingTarget and input.UserInputType == Enum.UserInputType.Keyboard then
        local key = input.KeyCode
        if key == Enum.KeyCode.Escape or key == Enum.KeyCode.Backspace then
            -- Unbind
            for k, fn in pairs(KeybindCallbacks) do
                if fn == BindingTarget.Toggle then
                    KeybindCallbacks[k] = nil
                end
            end
            BindingTarget.Badge.Text = "[None]"
        else
            -- Remove old key bound to this toggle
            for k, fn in pairs(KeybindCallbacks) do
                if fn == BindingTarget.Toggle then
                    KeybindCallbacks[k] = nil
                end
            end
            KeybindCallbacks[key] = BindingTarget.Toggle
            BindingTarget.Badge.Text = "[" .. key.Name .. "]"
        end
        BindingTarget.Badge.TextColor3 = Theme.TextSecondary
        BindingTarget = nil
        return
    end

    -- Execute bound feature
    if not gameProcessed and input.UserInputType == Enum.UserInputType.Keyboard then
        local action = KeybindCallbacks[input.KeyCode]
        if action then
            action()
        end
    end
end)

-- ==========================================
-- CORE LOGIC: KillAura, ESP, Movement
-- ==========================================

-- 1. Movement Loop (Speed & Jump)
RunService.Heartbeat:Connect(function()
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
end)

-- 2. KillAura Loop
task.spawn(function()
    while task.wait(Config.KillAura.Delay) do
        if not Config.KillAura.Enabled then continue end

        local myChar = LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        if not myRoot then continue end

        local tool = myChar:FindFirstChildOfClass("Tool")

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local targetRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                local targetHum = plr.Character:FindFirstChildOfClass("Humanoid")

                if targetRoot and targetHum and targetHum.Health > 0 then
                    local dist = (myRoot.Position - targetRoot.Position).Magnitude
                    if dist <= Config.KillAura.Range then
                        -- Activate equipped melee/weapon tool
                        if tool then
                            tool:Activate()
                        end

                        -- Fire touch interest on target limbs if tool has a Handle
                        local handle = tool and tool:FindFirstChild("Handle")
                        if handle and firetouchinterest then
                            firetouchinterest(handle, targetRoot, 0)
                            firetouchinterest(handle, targetRoot, 1)
                        end

                        -- Attempt common Prison RP melee remotes if present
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

-- 3. ESP System (Dealers / Black Market, Guards, Prisoners)
local EspFolder = Instance.new("Folder")
EspFolder.Name = "CoderScripts_ESP"
EspFolder.Parent = GuiParent

local function ClassifyTarget(model)
    local nameLower = model.Name:lower()

    -- Check Black Market / Weapon Dealer NPCs
    if nameLower:find("dealer") or nameLower:find("black") or nameLower:find("market") or nameLower:find("дилер") or nameLower:find("торговец") then
        return "Dealer", "Черный рынок"
    end

    -- Check if model belongs to a Player
    local plr = Players:GetPlayerFromCharacter(model)
    if plr then
        local teamName = (plr.Team and plr.Team.Name:lower()) or ""
        if teamName:find("guard") or teamName:find("police") or teamName:find("cop") or teamName:find("warden") or teamName:find("охран") then
            return "Guard", plr.Name .. " [Охрана]"
        elseif teamName:find("prisoner") or teamName:find("inmate") or teamName:find("criminal") or teamName:find("заключ") then
            return "Prisoner", plr.Name .. " [Заключённый]"
        else
            -- Fallback check by backpack/character items
            local hasTaserOrCuffs = plr.Backpack:FindFirstChild("Handcuffs") or plr.Backpack:FindFirstChild("Taser")
                or model:FindFirstChild("Handcuffs") or model:FindFirstChild("Taser")
            if hasTaserOrCuffs then
                return "Guard", plr.Name .. " [Охрана]"
            end
            return "Prisoner", plr.Name
        end
    end

    return nil, nil
end

local ActiveEspObjects = {}

local function ClearEsp()
    for _, obj in pairs(ActiveEspObjects) do
        if obj.Highlight then obj.Highlight:Destroy() end
        if obj.Billboard then obj.Billboard:Destroy() end
    end
    table.clear(ActiveEspObjects)
end

local function UpdateEspForModel(model)
    if model == LocalPlayer.Character then return end
    local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head") or model.PrimaryPart
    if not root then return end

    local role, labelText = ClassifyTarget(model)
    if not role then return end

    local shouldShow = (role == "Dealer" and Config.Esp.Dealers)
        or (role == "Guard" and Config.Esp.Guards)
        or (role == "Prisoner" and Config.Esp.Prisoners)

    if not shouldShow then
        if ActiveEspObjects[model] then
            ActiveEspObjects[model].Highlight:Destroy()
            ActiveEspObjects[model].Billboard:Destroy()
            ActiveEspObjects[model] = nil
        end
        return
    end

    local color = Theme.Colors[role]

    if not ActiveEspObjects[model] then
        local hl = Instance.new("Highlight")
        hl.FillColor = color
        hl.OutlineColor = Color3.new(1, 1, 1)
        hl.FillTransparency = 0.55
        hl.OutlineTransparency = 0.1
        hl.Adornee = model
        hl.Parent = EspFolder

        local bb = Instance.new("BillboardGui")
        bb.Size = UDim2.new(0, 160, 0, 32)
        bb.StudsOffset = Vector3.new(0, 3.2, 0)
        bb.AlwaysOnTop = true
        bb.Adornee = root
        bb.Parent = EspFolder

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, 0, 1, 0)
        txt.BackgroundTransparency = 1
        txt.Font = Enum.Font.GothamBold
        txt.TextSize = 13
        txt.TextColor3 = color
        txt.TextStrokeTransparency = 0.3
        txt.Text = labelText
        txt.Parent = bb

        ActiveEspObjects[model] = { Highlight = hl, Billboard = bb, Label = txt }
    else
        ActiveEspObjects[model].Highlight.FillColor = color
        ActiveEspObjects[model].Label.TextColor3 = color
        ActiveEspObjects[model].Label.Text = labelText
    end
end

task.spawn(function()
    while task.wait(0.75) do
        if not Config.Esp.Enabled then
            ClearEsp()
            continue
        end

        -- Cleanup destroyed models
        for model, objs in pairs(ActiveEspObjects) do
            if not model or not model.Parent then
                objs.Highlight:Destroy()
                objs.Billboard:Destroy()
                ActiveEspObjects[model] = nil
            end
        end

        -- Scan Players
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                UpdateEspForModel(plr.Character)
            end
        end

        -- Scan Workspace NPCs (Black Market / Weapon Dealers)
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(obj) then
                UpdateEspForModel(obj)
            end
        end
    end
end)
