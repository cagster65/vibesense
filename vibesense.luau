-- Vibesense UI
-- Client-side LocalScript / executor script (uses game:HttpGet for avatar thumbnail)
-- Close key: '[' toggles visibility.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Prevent duplicate UIs on re-execution
local existing = PlayerGui:FindFirstChild("VibesenseUI")
if existing then
    existing:Destroy()
end

--------------------------------------------------------------------------------
-- STATE
--------------------------------------------------------------------------------
local state = {
    open = true,
    minimized = false,
    activeTab = "Combat",
    toggles = {},
}

local function toggleFeature(id, value)
    state.toggles[id] = value
    print(("[Vibesense] %s -> %s"):format(id, tostring(value)))
    -- Hook feature execution here.
end

--------------------------------------------------------------------------------
-- ROOT GUI
--------------------------------------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VibesenseUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999
ScreenGui.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.fromScale(0.5, 0.5)
Main.Size = UDim2.fromOffset(560, 420)
Main.BackgroundColor3 = Color3.fromRGB(34, 34, 36)
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 6)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(58, 58, 62)
MainStroke.Thickness = 1
MainStroke.Transparency = 0.2
MainStroke.Parent = Main

-- Subtle dark vignette / background depth
local BgGradient = Instance.new("UIGradient")
BgGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(38, 38, 41)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(26, 26, 28)),
})
BgGradient.Rotation = 135
BgGradient.Parent = Main

--------------------------------------------------------------------------------
-- CORNER DECOR (inspired by the angled dark blocks in the reference)
--------------------------------------------------------------------------------
local function addCornerDecor(parent, side)
    local frame = Instance.new("Frame")
    frame.Name = "CornerDecor_" .. side
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
    frame.BackgroundTransparency = 0.15
    frame.BorderSizePixel = 0
    frame.Size = UDim2.fromOffset(84, 36)
    frame.ZIndex = 2
    frame.Parent = parent

    if side == "left" then
        frame.AnchorPoint = Vector2.new(0, 0)
        frame.Position = UDim2.fromOffset(-14, 28)
        frame.Rotation = -28
    else
        frame.AnchorPoint = Vector2.new(1, 0)
        frame.Position = UDim2.new(1, 14, 0, 28)
        frame.Rotation = 28
    end

    local clip = Instance.new("Frame")
    clip.Name = "Clip"
    clip.BackgroundTransparency = 1
    clip.Size = UDim2.fromScale(1, 1)
    clip.ClipsDescendants = true
    clip.Parent = frame
end

-- Top header strip
local Header = Instance.new("Frame")
Header.Name = "Header"
Header.BackgroundColor3 = Color3.fromRGB(22, 22, 24)
Header.BorderSizePixel = 0
Header.Size = UDim2.new(1, 0, 0, 34)
Header.ZIndex = 4
Header.Parent = Main

local HeaderGrad = Instance.new("UIGradient")
HeaderGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 28, 31)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 18, 20)),
})
HeaderGrad.Parent = Header

addCornerDecor(Main, "left")
addCornerDecor(Main, "right")

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "Title"
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.fromOffset(16, 0)
TitleLabel.Size = UDim2.new(0, 220, 1, 0)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = "Vibesense"
TitleLabel.TextColor3 = Color3.fromRGB(240, 240, 242)
TitleLabel.TextSize = 16
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 5
TitleLabel.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Name = "Close"
CloseBtn.AnchorPoint = Vector2.new(1, 0.5)
CloseBtn.Position = UDim2.new(1, -14, 0.5, 0)
CloseBtn.Size = UDim2.fromOffset(20, 20)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 14
CloseBtn.TextColor3 = Color3.fromRGB(215, 215, 220)
CloseBtn.ZIndex = 5
CloseBtn.Parent = Header

--------------------------------------------------------------------------------
-- WELCOME SPLASH — "Hello, (USER)" + AVATAR IMAGE
--------------------------------------------------------------------------------
local Welcome = Instance.new("Frame")
Welcome.Name = "WelcomeSplash"
Welcome.AnchorPoint = Vector2.new(0.5, 0.5)
Welcome.Position = UDim2.fromScale(0.5, 0.5)
Welcome.Size = UDim2.fromOffset(320, 96)
Welcome.BackgroundColor3 = Color3.fromRGB(24, 24, 27)
Welcome.BorderSizePixel = 0
Welcome.BackgroundTransparency = 1
Welcome.ZIndex = 20
Welcome.Parent = ScreenGui

local WelcomeCorner = Instance.new("UICorner")
WelcomeCorner.CornerRadius = UDim.new(0, 8)
WelcomeCorner.Parent = Welcome

local WelcomeStroke = Instance.new("UIStroke")
WelcomeStroke.Color = Color3.fromRGB(70, 70, 76)
WelcomeStroke.Thickness = 1
WelcomeStroke.Transparency = 1
WelcomeStroke.Parent = Welcome

local AvatarFrame = Instance.new("Frame")
AvatarFrame.Name = "AvatarFrame"
AvatarFrame.Position = UDim2.fromOffset(14, 14)
AvatarFrame.Size = UDim2.fromOffset(68, 68)
AvatarFrame.BackgroundColor3 = Color3.fromRGB(36, 36, 40)
AvatarFrame.BorderSizePixel = 0
AvatarFrame.ZIndex = 21
AvatarFrame.Parent = Welcome

local AvatarCorner = Instance.new("UICorner")
AvatarCorner.CornerRadius = UDim.new(0, 6)
AvatarCorner.Parent = AvatarFrame

local AvatarImage = Instance.new("ImageLabel")
AvatarImage.Name = "Avatar"
AvatarImage.Position = UDim2.fromOffset(2, 2)
AvatarImage.Size = UDim2.fromOffset(64, 64)
AvatarImage.BackgroundTransparency = 1
AvatarImage.Image = ""
AvatarImage.ScaleType = Enum.ScaleType.Crop
AvatarImage.ZIndex = 22
AvatarImage.Parent = AvatarFrame

local AvatarImgCorner = Instance.new("UICorner")
AvatarImgCorner.CornerRadius = UDim.new(0, 5)
AvatarImgCorner.Parent = AvatarImage

local HelloLabel = Instance.new("TextLabel")
HelloLabel.Name = "Hello"
HelloLabel.Position = UDim2.fromOffset(96, 18)
HelloLabel.Size = UDim2.new(1, -110, 0, 28)
HelloLabel.BackgroundTransparency = 1
HelloLabel.Font = Enum.Font.GothamBold
HelloLabel.Text = ("Hello, %s"):format(LocalPlayer.DisplayName)
HelloLabel.TextColor3 = Color3.fromRGB(245, 245, 248)
HelloLabel.TextSize = 18
HelloLabel.TextXAlignment = Enum.TextXAlignment.Left
HelloLabel.TextTruncate = Enum.TextTruncate.AtEnd
HelloLabel.ZIndex = 22
HelloLabel.Parent = Welcome

local SubLabel = Instance.new("TextLabel")
SubLabel.Name = "Sub"
SubLabel.Position = UDim2.fromOffset(96, 48)
SubLabel.Size = UDim2.new(1, -110, 0, 22)
SubLabel.BackgroundTransparency = 1
SubLabel.Font = Enum.Font.Gotham
SubLabel.Text = "Vibesense loaded — press [ to toggle"
SubLabel.TextColor3 = Color3.fromRGB(150, 150, 158)
SubLabel.TextSize = 12
SubLabel.TextXAlignment = Enum.TextXAlignment.Left
SubLabel.ZIndex = 22
SubLabel.Parent = Welcome

-- Fetch avatar headshot thumbnail
task.spawn(function()
    local ok, res = pcall(function()
        return HttpService:GetAsync(
            ("https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=%d&size=150x150&format=Png&isCircular=false")
                :format(LocalPlayer.UserId)
        )
    end)
    if ok and res then
        local data = HttpService:JSONDecode(res)
        local entry = data and data.data and data.data[1]
        if entry and entry.imageUrl then
            AvatarImage.Image = entry.imageUrl
        end
    end
end)

-- Animate welcome in, hold, then animate out
Welcome.BackgroundTransparency = 1
AvatarFrame.BackgroundTransparency = 1
AvatarImage.ImageTransparency = 1
HelloLabel.TextTransparency = 1
SubLabel.TextTransparency = 1
WelcomeStroke.Transparency = 1

local welcomeIn = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
TweenService:Create(Welcome, welcomeIn, { BackgroundTransparency = 0.08 }):Play()
TweenService:Create(AvatarFrame, welcomeIn, { BackgroundTransparency = 0 }):Play()
TweenService:Create(AvatarImage, welcomeIn, { ImageTransparency = 0 }):Play()
TweenService:Create(HelloLabel, welcomeIn, { TextTransparency = 0 }):Play()
TweenService:Create(SubLabel, welcomeIn, { TextTransparency = 0 }):Play()
TweenService:Create(WelcomeStroke, welcomeIn, { Transparency = 0.2 }):Play()

task.delay(3.2, function()
    local welcomeOut = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    TweenService:Create(Welcome, welcomeOut, { BackgroundTransparency = 1 }):Play()
    TweenService:Create(AvatarFrame, welcomeOut, { BackgroundTransparency = 1 }):Play()
    TweenService:Create(AvatarImage, welcomeOut, { ImageTransparency = 1 }):Play()
    TweenService:Create(HelloLabel, welcomeOut, { TextTransparency = 1 }):Play()
    TweenService:Create(SubLabel, welcomeOut, { TextTransparency = 1 }):Play()
    TweenService:Create(WelcomeStroke, welcomeOut, { Transparency = 1 }):Play()
    task.wait(0.55)
    Welcome:Destroy()
end)

--------------------------------------------------------------------------------
-- TABS + PANELS
--------------------------------------------------------------------------------
local ContentArea = Instance.new("Frame")
ContentArea.Name = "Content"
ContentArea.Position = UDim2.fromOffset(16, 54)
ContentArea.Size = UDim2.new(1, -32, 1, -70)
ContentArea.BackgroundTransparency = 1
ContentArea.ZIndex = 3
ContentArea.Parent = Main

local TabBar = Instance.new("Frame")
TabBar.Name = "TabBar"
TabBar.Size = UDim2.new(0, 108, 1, 0)
TabBar.BackgroundTransparency = 1
TabBar.ZIndex = 3
TabBar.Parent = ContentArea

local TabList = Instance.new("UIListLayout")
TabList.Padding = UDim.new(0, 8)
TabList.SortOrder = Enum.SortOrder.LayoutOrder
TabList.Parent = TabBar

local PanelHolder = Instance.new("Frame")
PanelHolder.Name = "Panels"
PanelHolder.Position = UDim2.fromOffset(124, 0)
PanelHolder.Size = UDim2.new(1, -124, 1, 0)
PanelHolder.BackgroundTransparency = 1
PanelHolder.ZIndex = 3
PanelHolder.Parent = ContentArea

local Panels = {}
local TabButtons = {}

local function makeTab(tabName, order)
    -- Tab button
    local btn = Instance.new("TextButton")
    btn.Name = tabName .. "Tab"
    btn.Size = UDim2.new(1, 0, 0, 34)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 44)
    btn.BorderSizePixel = 0
    btn.Text = tabName
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 13
    btn.TextColor3 = Color3.fromRGB(200, 200, 206)
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.LayoutOrder = order
    btn.AutoButtonColor = false
    btn.ZIndex = 4
    btn.Parent = TabBar

    local btnPad = Instance.new("UIPadding")
    btnPad.PaddingLeft = UDim.new(0, 12)
    btnPad.Parent = btn

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 5)
    btnCorner.Parent = btn

    local btnStroke = Instance.new("UIStroke")
    btnStroke.Color = Color3.fromRGB(64, 64, 70)
    btnStroke.Thickness = 1
    btnStroke.Transparency = 0.3
    btnStroke.Parent = btn

    -- Panel
    local panel = Instance.new("Frame")
    panel.Name = tabName .. "Panel"
    panel.Size = UDim2.new(1, 0, 1, 0)
    panel.BackgroundColor3 = Color3.fromRGB(30, 30, 33)
    panel.BorderSizePixel = 0
    panel.BackgroundTransparency = 0.15
    panel.Visible = false
    panel.ZIndex = 3
    panel.Parent = PanelHolder

    local panelCorner = Instance.new("UICorner")
    panelCorner.CornerRadius = UDim.new(0, 6)
    panelCorner.Parent = panel

    local panelStroke = Instance.new("UIStroke")
    panelStroke.Color = Color3.fromRGB(55, 55, 60)
    panelStroke.Thickness = 1
    panelStroke.Transparency = 0.35
    panelStroke.Parent = panel

    local panelPad = Instance.new("UIPadding")
    panelPad.PaddingTop = UDim.new(0, 12)
    panelPad.PaddingLeft = UDim.new(0, 12)
    panelPad.PaddingRight = UDim.new(0, 12)
    panelPad.PaddingBottom = UDim.new(0, 12)
    panelPad.Parent = panel

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 8)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = panel

    Panels[tabName] = panel
    TabButtons[tabName] = { button = btn, stroke = btnStroke }

    btn.MouseButton1Click:Connect(function()
        state.activeTab = tabName
        for name, p in pairs(Panels) do
            local active = (name == tabName)
            p.Visible = active
            local button = TabButtons[name].button
            local stroke = TabButtons[name].stroke
            TweenService:Create(button, TweenInfo.new(0.15), {
                BackgroundColor3 = active and Color3.fromRGB(52, 52, 58) or Color3.fromRGB(40, 40, 44),
                TextColor3 = active and Color3.fromRGB(245, 245, 248) or Color3.fromRGB(190, 190, 198),
            }):Play()
            TweenService:Create(stroke, TweenInfo.new(0.15), {
                Color = active and Color3.fromRGB(120, 120, 132) or Color3.fromRGB(64, 64, 70),
                Transparency = active and 0.1 or 0.3,
            }):Play()
        end
    end)

    return panel
end

local function makeToggle(panel, label, id, order, default)
    local row = Instance.new("Frame")
    row.Name = id .. "Row"
    row.Size = UDim2.new(1, 0, 0, 40)
    row.BackgroundColor3 = Color3.fromRGB(24, 24, 27)
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.ZIndex = 4
    row.Parent = panel

    local rowCorner = Instance.new("UICorner")
    rowCorner.CornerRadius = UDim.new(0, 5)
    rowCorner.Parent = row

    local rowStroke = Instance.new("UIStroke")
    rowStroke.Color = Color3.fromRGB(52, 52, 58)
    rowStroke.Thickness = 1
    rowStroke.Transparency = 0.4
    rowStroke.Parent = row

    local rowLabel = Instance.new("TextLabel")
    rowLabel.BackgroundTransparency = 1
    rowLabel.Position = UDim2.fromOffset(12, 0)
    rowLabel.Size = UDim2.new(1, -70, 1, 0)
    rowLabel.Font = Enum.Font.GothamMedium
    rowLabel.Text = label
    rowLabel.TextSize = 13
    rowLabel.TextColor3 = Color3.fromRGB(235, 235, 240)
    rowLabel.TextXAlignment = Enum.TextXAlignment.Left
    rowLabel.ZIndex = 5
    rowLabel.Parent = row

    local switch = Instance.new("TextButton")
    switch.Name = "Switch"
    switch.AnchorPoint = Vector2.new(1, 0.5)
    switch.Position = UDim2.new(1, -10, 0.5, 0)
    switch.Size = UDim2.fromOffset(40, 20)
    switch.BackgroundColor3 = Color3.fromRGB(58, 58, 64)
    switch.BorderSizePixel = 0
    switch.Text = ""
    switch.AutoButtonColor = false
    switch.ZIndex = 5
    switch.Parent = row

    local switchCorner = Instance.new("UICorner")
    switchCorner.CornerRadius = UDim.new(1, 0)
    switchCorner.Parent = switch

    local knob = Instance.new("Frame")
    knob.Name = "Knob"
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.Position = UDim2.new(0, 2, 0.5, 0)
    knob.Size = UDim2.fromOffset(16, 16)
    knob.BackgroundColor3 = Color3.fromRGB(230, 230, 235)
    knob.BorderSizePixel = 0
    knob.ZIndex = 6
    knob.Parent = switch

    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob

    local enabled = default and true or false
    local function render()
        local tween = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(switch, tween, {
            BackgroundColor3 = enabled and Color3.fromRGB(92, 130, 210) or Color3.fromRGB(58, 58, 64),
        }):Play()
        TweenService:Create(knob, tween, {
            Position = enabled and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
        }):Play()
    end
    render()

    switch.MouseButton1Click:Connect(function()
        enabled = not enabled
        render()
        toggleFeature(id, enabled)
    end)

    state.toggles[id] = enabled
end

local combat = makeTab("Combat", 1)
local visuals = makeTab("Visuals", 2)
local misc = makeTab("Misc", 3)

-- Combat
makeToggle(combat, "Silent aim", "silent_aim", 1, false)
makeToggle(combat, "Aimbot", "aimbot", 2, false)
makeToggle(combat, "Triggerbot", "triggerbot", 3, false)
makeToggle(combat, "No recoil", "no_recoil", 4, true)

-- Visuals
makeToggle(visuals, "Health bars", "health_bars", 1, true)
makeToggle(visuals, "Printer ESP", "printer_esp", 2, false)
makeToggle(visuals, "Player ESP", "player_esp", 3, false)
makeToggle(visuals, "Inventory ESP", "inventory_esp", 4, false)
makeToggle(visuals, "Tracers", "tracers", 5, false)
makeToggle(visuals, "Box ESP", "box_esp", 6, false)

-- Misc
makeToggle(misc, "Auto collect", "auto_collect", 1, false)
makeToggle(misc, "Noclip", "noclip", 2, false)
makeToggle(misc, "Speed boost", "speed_boost", 3, false)
makeToggle(misc, "Anti AFK", "anti_afk", 4, true)

-- Open default tab
TabButtons["Combat"].button:MouseButton1Click()

--------------------------------------------------------------------------------
-- DRAG + ANIMATIONS + KEYBINDS
--------------------------------------------------------------------------------
local dragging = false
local dragStart, startPos

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

local function setOpen(open)
    state.open = open
    local tween = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    if open then
        Main.Visible = true
        Main.Size = UDim2.fromOffset(560, 420)
        TweenService:Create(Main, tween, { BackgroundTransparency = 0 }):Play()
        TweenService:Create(MainStroke, tween, { Transparency = 0.2 }):Play()
        Header.Visible = true
    else
        TweenService:Create(Main, tween, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(MainStroke, tween, { Transparency = 1 }):Play()
        task.delay(0.22, function()
            if not state.open then
                Main.Visible = false
            end
        end)
    end
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.LeftBracket then
        setOpen(not state.open)
    end
end)

CloseBtn.MouseButton1Click:Connect(function()
    setOpen(false)
end)

-- Smooth hover on close button
CloseBtn.MouseEnter:Connect(function()
    TweenService:Create(CloseBtn, TweenInfo.new(0.12), { TextColor3 = Color3.fromRGB(255, 255, 255) }):Play()
end)
CloseBtn.MouseLeave:Connect(function()
    TweenService:Create(CloseBtn, TweenInfo.new(0.12), { TextColor3 = Color3.fromRGB(215, 215, 220) }):Play()
end)

print("[Vibesense] UI loaded — press [ to toggle")
